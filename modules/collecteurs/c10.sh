#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'; export LC_ALL=C
. "$(dirname "$0")/../i18n/langues.sh"

DATA=$(python3 - << 'PY'
import subprocess, os, json

def run(cmd):
    try:
        return subprocess.run(cmd, capture_output=True, text=True, timeout=3).stdout.strip()
    except Exception:
        return ""

td = {}
for l in run(["timedatectl", "show"]).splitlines():
    if "=" in l:
        k, v = l.split("=", 1)
        td[k] = v

tz = td.get("Timezone") or "unknown"
ntp = td.get("NTP") == "yes"
ntp_sync = td.get("NTPSynchronized") == "yes"
local_rtc = td.get("LocalRTC") == "yes"

loc = run(["localectl", "status"])
sys_lang = ""
kb_layout = ""
for l in loc.splitlines():
    s = l.strip()
    if s.startswith("System Locale:"):
        sys_lang = s.split(":", 1)[1].strip()
    elif s.startswith("X11 Layout:"):
        kb_layout = s.split(":", 1)[1].strip()

if not sys_lang:
    sys_lang = os.environ.get("LANG", "unknown")
if not kb_layout:
    kb_layout = "unknown"

utf8_ok = "utf-8" in sys_lang.lower() or "utf8" in sys_lang.lower()

print(json.dumps({
    "tz": tz,
    "ntp": ntp,
    "ntp_sync": ntp_sync,
    "local_rtc": local_rtc,
    "sys_lang": sys_lang,
    "kb_layout": kb_layout,
    "utf8_ok": utf8_ok
}))
PY
)

eval "$(python3 -c 'import json,sys,shlex
for k,v in json.loads(sys.argv[1]).items():
 v = 1 if v is True else (0 if v is False else v)
 print(f"{k.upper()}={shlex.quote(str(v))}")' "$DATA")"

NV=0
{ [ "$NTP" -eq 0 ] || [ "$UTF8_OK" -eq 0 ]; } && NV=1

O="$(tr_cle c10.intro)${NL}${NL}"
if [ "$NTP" -eq 1 ]; then
  O="$O$(tr_cle c10.ntp.ok tz="$TZ")${NL}${NL}"
else
  O="$O$(tr_cle c10.ntp.non tz="$TZ")${NL}${NL}"
fi

if [ "$LOCAL_RTC" -eq 1 ]; then
  O="$O$(tr_cle c10.rtc.local)${NL}${NL}"
else
  O="$O$(tr_cle c10.rtc.utc)${NL}${NL}"
fi

if [ "$UTF8_OK" -eq 1 ]; then
  O="$O$(tr_cle c10.loc.ok lang="$SYS_LANG" kb="$KB_LAYOUT")"
else
  O="$O$(tr_cle c10.loc.warn lang="$SYS_LANG" kb="$KB_LAYOUT")"
fi

case "$NV" in 1) R=$(tr_cle c10.verdict.1); X=$(tr_cle c10.xu.1);; *) R=$(tr_cle c10.verdict.0); X=$(tr_cle c10.xu.0);; esac
export NV X
j "$(tr_cle c10.comp)" "$O" "$R" "$(tr_cle c10.cmd)"
