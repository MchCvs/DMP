#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'; export LC_ALL=C
. "$(dirname "$0")/../i18n/langues.sh"

DATA=$(python3 - << 'PY'
import glob, subprocess, shutil, os, json

def run(cmd):
    try:
        return subprocess.run(cmd, capture_output=True, text=True, timeout=3).stdout.strip()
    except Exception:
        return ""

cpu_temps, all_temps = [], []
for p in glob.glob("/sys/class/hwmon/hwmon*/temp*_input") + glob.glob("/sys/class/thermal/thermal_zone*/temp"):
    try:
        v = int(open(p).read().strip()) / 1000.0
        if not (15.0 <= v <= 125.0): continue
        d = os.path.dirname(p)
        base = os.path.basename(p).replace("_input", "")
        nm = open(f"{d}/type").read().strip() if os.path.isfile(f"{d}/type") else (open(f"{d}/name").read().strip() if os.path.isfile(f"{d}/name") else "")
        lb = open(f"{d}/{base}_label").read().strip() if os.path.isfile(f"{d}/{base}_label") else ""
        raw_tag = f"{nm} {lb}".strip() or "CPU"
        tag = "core" if "core " in raw_tag.lower() else ("pkg" if any(x in raw_tag.lower() for x in ("package", "pkg", "tctl", "tdie")) else "cpu")
        item = (round(v), tag)
        all_temps.append(item)
        if any(k in nm.lower() for k in ("coretemp", "k10temp", "zenpower", "x86_pkg_temp", "cpu")):
            cpu_temps.append(item)
    except Exception:
        pass
pool = cpu_temps or all_temps
max_temp, sensor = max(pool, key=lambda x: x[0]) if pool else (0, "")

gov = "unknown"
gp = "/sys/devices/system/cpu/cpu0/cpufreq/scaling_governor"
if os.path.isfile(gp):
    try:
        gov = open(gp).read().strip()
    except Exception:
        pass

mgr = "none"
profile = ""
if shutil.which("powerprofilesctl"):
    out = run(["powerprofilesctl", "get"])
    if out in ("power-saver", "balanced", "performance"):
        mgr = "ppd"
        profile = out
if mgr == "none" and run(["systemctl", "is-active", "tlp.service"]) == "active":
    mgr = "tlp"

print(json.dumps({
    "max_temp": max_temp,
    "sensor": sensor,
    "gov": gov,
    "mgr": mgr,
    "profile": profile
}))
PY
)

eval "$(python3 -c 'import json,sys,shlex
for k,v in json.loads(sys.argv[1]).items():
 print(f"{k.upper()}={shlex.quote(str(v))}")' "$DATA")"

NV=0
{ [ "$MGR" = "none" ] || [ "$MAX_TEMP" -ge 68 ]; } && NV=1
[ "$MAX_TEMP" -ge 85 ] && NV=2

O="$(tr_cle c11.intro)${NL}${NL}"
if [ "$MAX_TEMP" -eq 0 ]; then
  O="$O$(tr_cle c11.temp.nd)${NL}${NL}"
elif [ "$MAX_TEMP" -ge 85 ]; then
  O="$O$(tr_cle c11.temp.chaud t="$MAX_TEMP" s="$SENSOR")${NL}${NL}"
elif [ "$MAX_TEMP" -ge 68 ]; then
  O="$O$(tr_cle c11.temp.tiede t="$MAX_TEMP" s="$SENSOR")${NL}${NL}"
else
  O="$O$(tr_cle c11.temp.ok t="$MAX_TEMP" s="$SENSOR")${NL}${NL}"
fi

case "$MGR" in
  ppd) O="$O$(tr_cle c11.mgr.ppd prof="$PROFILE")${NL}${NL}";;
  tlp) O="$O$(tr_cle c11.mgr.tlp)${NL}${NL}";;
  *) O="$O$(tr_cle c11.mgr.none)${NL}${NL}";;
esac

O="$O$(tr_cle c11.gov gov="$GOV")"

case "$NV" in 2) R=$(tr_cle c11.verdict.2); X=$(tr_cle c11.xu.2);; 1) R=$(tr_cle c11.verdict.1); X=$(tr_cle c11.xu.1);; *) R=$(tr_cle c11.verdict.0); X=$(tr_cle c11.xu.0);; esac
export NV X
j "$(tr_cle c11.comp)" "$O" "$R" "$(tr_cle c11.cmd)"
