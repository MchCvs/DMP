#!/usr/bin/env python3
# Copyright (C) 2026 Thierry CHEVASSUS — GPL-3.0-or-later — voir LICENSE
# Serveur HTTP simple pour DMP : pages, API et dictionnaires de langue.

import os
import json, json as _json, sqlite3
import subprocess
import time, time as _time
_CACHE={}
def _cache_run(cmd, api_key, lang, script):
    key=(api_key, lang); now=_time.time()
    if api_key!='b7' and key in _CACHE and now-_CACHE[key][0] < 60:
        return _CACHE[key][1]
    res=subprocess.run(cmd, capture_output=True, text=True, timeout=90, env=dict(__import__('os').environ, DMP_LANG=lang))
    _CACHE[key]=(now,res)
    return res
from http.server import HTTPServer, ThreadingHTTPServer, SimpleHTTPRequestHandler
from pathlib import Path
from urllib.parse import urlparse, parse_qs

DMP_ROOT = Path(__file__).resolve().parents[2]
LANGUES_OK = [l['code'] for l in _json.loads((DMP_ROOT / 'modules/i18n/langues.json').read_text(encoding='utf-8'))['langues']] if (DMP_ROOT / 'modules/i18n/langues.json').exists() else ['fr']



DB_PATH = Path.home() / '.local' / 'share' / 'dmp' / 'dmp-history.db'
def _db_get(k):
    DB_PATH.parent.mkdir(parents=True, exist_ok=True)
    with sqlite3.connect(DB_PATH) as c:
        c.execute('CREATE TABLE IF NOT EXISTS kv (k TEXT PRIMARY KEY, v TEXT, updated INTEGER)')
        r = c.execute('SELECT v FROM kv WHERE k=?', (k,)).fetchone()
        return r[0] if r else None

def _db_set(k, v):
    DB_PATH.parent.mkdir(parents=True, exist_ok=True)
    with sqlite3.connect(DB_PATH) as c:
        c.execute('CREATE TABLE IF NOT EXISTS kv (k TEXT PRIMARY KEY, v TEXT, updated INTEGER)')
        c.execute('REPLACE INTO kv (k, v, updated) VALUES (?, ?, ?)', (k, v, int(time.time())))

class DMPHandler(SimpleHTTPRequestHandler):
    def do_POST(self):
        if self.path.startswith('/api/storage'):
            ln = int(self.headers.get('Content-Length', 0))
            body = json.loads(self.rfile.read(ln).decode() or '{}') if ln > 0 else {}
            k, v = body.get('key', ''), body.get('value', '')
            if k in ('dmp-ctrl', 'dmp-hist') and isinstance(v, str) and len(v) < 200000:
                if k == 'dmp-hist':
                    try:
                        prev_raw = _db_get('dmp-hist')
                        prev = json.loads(prev_raw) if prev_raw else []
                        inc = json.loads(v)
                        if isinstance(prev, list) and isinstance(inc, list):
                            merged = {x['t']: x for x in prev if isinstance(x, dict) and 't' in x}
                            for x in inc:
                                if isinstance(x, dict) and 't' in x:
                                    merged[x['t']] = x
                            v = json.dumps(sorted(merged.values(), key=lambda x: x['t'])[-40:])
                    except Exception:
                        pass
                _db_set(k, v)
            self.send_response(200)
            self.send_header('Content-Type', 'application/json')
            self.end_headers()
            self.wfile.write(b'{"ok":true}')
            return
        if self.path == '/api/boot-action':
            ln = int(self.headers.get('Content-Length', 0))
            b = json.loads(self.rfile.read(ln).decode() or '{}') if ln > 0 else {}
            svc, act = b.get('service', ''), b.get('action', '')
            OK = {'NetworkManager-wait-online.service','bluetooth.service','cups.service','ModemManager.service','avahi-daemon.service'}
            if svc not in OK or act not in ('disable', 'enable'):
                self.send_error(400); return
            r = subprocess.run(['pkexec', 'systemctl', act, svc], capture_output=True, text=True)
            if r.returncode == 0:
                h = json.loads(_db_get('dmp-boot-hist') or '[]')
                h = [x for x in h if x != svc] + ([svc] if act == 'disable' else [])
                _db_set('dmp-boot-hist', json.dumps(h))
            self.send_response(200 if r.returncode == 0 else 500)
            self.send_header('Content-Type', 'application/json'); self.end_headers()
            self.wfile.write(json.dumps({'ok': r.returncode == 0, 'err': r.stderr.strip()}).encode())
            return
        self.send_error(404)

    def do_GET(self):
        # 1. Dictionnaires de langue
        if self.path.split('?')[0] == '/i18n/langues.json':
            data = (DMP_ROOT / 'modules' / 'i18n' / 'langues.json').read_bytes()
            self.send_response(200)
            self.send_header('Content-Type', 'application/json')
            self.end_headers()
            self.wfile.write(data)
            return

        # 2. Fichiers de langue /i18n/<lang>.json
        if self.path.startswith('/i18n/') and self.path.endswith('.json'):
            lang = urlparse(self.path).path.split('/')[-1].replace('.json', '')
            if lang in LANGUES_OK:
                chemin = DMP_ROOT / 'modules' / 'i18n' / 'langues' / (lang + '.json')
                if chemin.exists():
                    data = chemin.read_bytes()
                    self.send_response(200)
                    self.send_header('Content-Type', 'application/json')
                    self.end_headers()
                    self.wfile.write(data)
                    return
            self.send_error(404)
            return

        # 2b. Vérification manuelle de mise à jour DMP (uniquement sur clic)
        if self.path.startswith('/api/check-update'):
            import re, urllib.request, urllib.error
            local_v = "1.14.2"
            try:
                p = subprocess.run(["dpkg-query", "-Wf", "${Version}", "dmp"], capture_output=True, text=True, timeout=2)
                if p.returncode == 0 and p.stdout.strip():
                    local_v = p.stdout.strip().split("-")[0]
            except Exception:
                pass
            try:
                cl = (DMP_ROOT / "debian" / "changelog").read_text(encoding="utf-8", errors="ignore")
                m = re.search(r"\(([0-9]+\.[0-9]+\.[0-9]+)", cl)
                if m: local_v = m.group(1)
            except Exception:
                pass
            def tup(v): return tuple(int(x) for x in re.findall(r"\d+", v)[:3])
            try:
                base_api = "https://api.github.com/repos/MchCvs/DMP"
                rel_page = "https://github.com/MchCvs/DMP/releases"
                tag, html_url, deb_url = "", rel_page, ""
                try:
                    req = urllib.request.Request(base_api + "/releases/latest", headers={"User-Agent": "DMP-UpdateCheck"})
                    data = json.loads(urllib.request.urlopen(req, timeout=5).read().decode())
                    tag = data.get("tag_name", "").lstrip("v").split("-")[0]
                    html_url = data.get("html_url", rel_page)
                    for a in data.get("assets", []):
                        if a.get("name", "").endswith(".deb"):
                            deb_url = a.get("browser_download_url", ""); break
                except urllib.error.HTTPError as he:
                    if he.code == 404:
                        req2 = urllib.request.Request(base_api + "/tags", headers={"User-Agent": "DMP-UpdateCheck"})
                        tags = json.loads(urllib.request.urlopen(req2, timeout=5).read().decode())
                        if tags:
                            tag = tags[0].get("name", "").lstrip("v").split("-")[0]
                    else:
                        raise
                avail = bool(tag) and tup(tag) > tup(local_v)
                out = json.dumps({"ok": True, "local": local_v, "remote": tag or local_v, "update": avail, "url": html_url, "deb_url": deb_url})
            except Exception as e:
                out = json.dumps({"ok": False, "local": local_v, "error": str(e)})
            self.send_response(200)
            self.send_header('Content-Type', 'application/json')
            self.end_headers()
            self.wfile.write(out.encode())
            return

        if self.path.startswith('/api/storage'):
            k = parse_qs(urlparse(self.path).query).get('key', [''])[0]
            val = _db_get(k) if k in ('dmp-ctrl', 'dmp-hist') else None
            self.send_response(200)
            self.send_header('Content-Type', 'application/json')
            self.send_header('Cache-Control', 'no-store, no-cache, must-revalidate')
            self.end_headers()
            self.wfile.write(json.dumps({'ok': True, 'value': val}).encode())
            return

        # 3. API : /api/<collecteur>?lang=xx
        if self.path.startswith('/api/'):
            u = urlparse(self.path)
            api_key = u.path.split('/')[-1]
            lang = parse_qs(u.query).get('lang', ['fr'])[0]
            if lang not in LANGUES_OK:
                lang = 'fr'
            print(f"DEBUG: lang={lang}, LANGUES_OK={LANGUES_OK}", flush=True)
            script = f'{DMP_ROOT}/modules/collecteurs/{api_key}.sh'

            if Path(script).exists():
                try:
                    result = _cache_run(['bash', script], api_key, lang, script)
                    _unused = subprocess.run(['true'], capture_output=True, text=True, timeout=1,
                                            env=dict(os.environ, DMP_LANG=lang))
                    self.send_response(200)
                    self.send_header('Content-Type', 'application/json')
                    self.end_headers()
                    self.wfile.write(result.stdout.encode())
                except Exception as e:
                    self.send_error(500, str(e))
            else:
                self.send_error(404, f"Collecteur inconnu : {api_key}")
            return

        # 4. Redirection racine
        if self.path == '/':
            self.path = '/menu.html'

        # 5. Servir depuis web/html/
        try:
            base_html = (DMP_ROOT / 'web' / 'html').resolve()
            file_path = (base_html / urlparse(self.path).path.lstrip('/')).resolve()
            if not file_path.is_relative_to(base_html): self.send_error(403); return
            if file_path.is_file():
                content = file_path.read_bytes()
                self.send_response(200)
                if str(file_path).endswith('.html'):
                    self.send_header('Content-Type', 'text/html')
                elif str(file_path).endswith('.js'):
                    self.send_header('Content-Type', 'application/javascript')
                elif str(file_path).endswith('.css'):
                    self.send_header('Content-Type', 'text/css')
                elif str(file_path).endswith('.json'):
                    self.send_header('Content-Type', 'application/json')
                self.end_headers()
                self.wfile.write(content)
                return
        except Exception:
            pass
        self.send_error(404)


os.chdir(DMP_ROOT / 'web' / 'html')
server = ThreadingHTTPServer(('127.0.0.1', 8765), DMPHandler)
print("✅ DMP Server: http://127.0.0.1:8765/")
server.serve_forever()