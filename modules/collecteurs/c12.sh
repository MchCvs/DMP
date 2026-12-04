#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'; export LC_ALL=C
. "$(dirname "$0")/../i18n/langues.sh"

DATA=$(python3 - << 'PY'
import subprocess, glob, re, json

def run(cmd):
    try:
        return subprocess.run(cmd, capture_output=True, text=True, timeout=3).stdout.strip()
    except Exception:
        return ""

screens = []
hz_low = False
xr = run(["xrandr", "--query"])
cur_name = ""
for l in xr.splitlines():
    if " connected" in l:
        cur_name = l.split()[0]
        m = re.search(r"(\d+x\d+)\+\d+\+\d+", l)
        res = m.group(1) if m else ""
        screens.append({"name": cur_name, "res": res, "cur_hz": 0.0, "max_hz": 0.0})
    elif cur_name and l.startswith("   ") and screens:
        parts = l.split()
        if len(parts) >= 2 and "x" in parts[0]:
            for tok in parts[1:]:
                hz_m = re.match(r"^(\d+\.\d+)", tok)
                if hz_m:
                    hz = float(hz_m.group(1))
                    if hz > screens[-1]["max_hz"]:
                        screens[-1]["max_hz"] = hz
                    if "*" in tok:
                        screens[-1]["cur_hz"] = hz

if not screens:
    for st in sorted(glob.glob("/sys/class/drm/card*-*/status")):
        try:
            if open(st).read().strip() == "connected":
                name = st.split("/")[-2].split("-", 1)[-1]
                mp = st.replace("/status", "/modes")
                res = open(mp).readline().strip() if glob.glob(mp) else ""
                screens.append({"name": name, "res": res, "cur_hz": 0.0, "max_hz": 0.0})
        except Exception:
            pass

desc = []
for s in screens:
    txt = s["name"]
    if s["res"]: txt += f" ({s['res']}"
    if s["cur_hz"] > 0:
        txt += f" @ {round(s['cur_hz'])} Hz)"
        if s["max_hz"] >= s["cur_hz"] + 25 and s["cur_hz"] <= 61:
            hz_low = True
    elif s["res"]:
        txt += ")"
    desc.append(txt)

zoom = run(["gsettings", "get", "org.gnome.desktop.interface", "text-scaling-factor"]) or "1.0"
night = run(["gsettings", "get", "org.gnome.settings-daemon.plugins.color", "night-light-enabled"])

print(json.dumps({
    "scr_cnt": len(screens),
    "scr_list": desc[:4],
    "hz_low": hz_low,
    "zoom": zoom,
    "night": night == "true"
}))
PY
)

eval "$(python3 -c 'import json,sys,shlex
for k,v in json.loads(sys.argv[1]).items():
 v = ", ".join(v) if isinstance(v,list) else (1 if v is True else (0 if v is False else v))
 print(f"{k.upper()}={shlex.quote(str(v))}")' "$DATA")"

NV=0
{ [ "$SCR_CNT" -eq 0 ] || [ "$HZ_LOW" -eq 1 ]; } && NV=1

O="$(tr_cle c12.intro)${NL}${NL}"
if [ "$SCR_CNT" -gt 0 ]; then
  O="$O$(tr_cle c12.scr.ok n="$SCR_CNT" list="$SCR_LIST")${NL}${NL}"
else
  O="$O$(tr_cle c12.scr.none)${NL}${NL}"
fi

if [ "$HZ_LOW" -eq 1 ]; then
  O="$O$(tr_cle c12.hz.low)${NL}${NL}"
else
  O="$O$(tr_cle c12.hz.ok)${NL}${NL}"
fi

O="$O$(tr_cle c12.zoom zoom="$ZOOM")"

case "$NV" in 1) R=$(tr_cle c12.verdict.1); X=$(tr_cle c12.xu.1);; *) R=$(tr_cle c12.verdict.0); X=$(tr_cle c12.xu.0);; esac
export NV X
j "$(tr_cle c12.comp)" "$O" "$R" "$(tr_cle c12.cmd)"
