#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'; export LC_ALL=C
. "$(dirname "$0")/../i18n/langues.sh"

DATA=$(python3 - << 'PY'
import subprocess, shutil, json

def run(cmd):
    try:
        return subprocess.run(cmd, capture_output=True, text=True, timeout=3).stdout.strip()
    except Exception:
        return ""

fp_inst = shutil.which("flatpak") is not None
flathub = False
fp_apps = 0
if fp_inst:
    rem = run(["flatpak", "remotes"])
    flathub = "flathub" in rem.lower()
    apps = run(["flatpak", "list", "--app", "--columns=application"])
    fp_apps = len([l for l in apps.splitlines() if l.strip()])

dpkg_l = run(["dpkg", "-l", "libfuse2", "libfuse2t64", "gnome-software-plugin-flatpak", "plasma-discover-backend-flatpak"])
inst = {l.split()[1].split(":")[0] for l in dpkg_l.splitlines() if l.startswith("ii ") and len(l.split()) > 1}

fuse_ok = ("libfuse2" in inst) or ("libfuse2t64" in inst)
gui_ok = ("gnome-software-plugin-flatpak" in inst) or ("plasma-discover-backend-flatpak" in inst)

print(json.dumps({
    "fp_inst": fp_inst,
    "flathub": flathub,
    "fp_apps": fp_apps,
    "fuse_ok": fuse_ok,
    "gui_ok": gui_ok
}))
PY
)

eval "$(python3 -c 'import json,sys,shlex
for k,v in json.loads(sys.argv[1]).items():
 v = 1 if v is True else (0 if v is False else v)
 print(f"{k.upper()}={shlex.quote(str(v))}")' "$DATA")"

NV=0
{ [ "$FP_INST" -eq 0 ] || [ "$FLATHUB" -eq 0 ] || [ "$FUSE_OK" -eq 0 ]; } && NV=1

O="$(tr_cle c9.intro)${NL}${NL}"
if [ "$FP_INST" -eq 1 ]; then
  O="$O$(tr_cle c9.fp.ok n="$FP_APPS")${NL}${NL}"
  [ "$FLATHUB" -eq 1 ] && O="$O$(tr_cle c9.hub.ok)${NL}${NL}" || O="$O$(tr_cle c9.hub.non)${NL}${NL}"
else
  O="$O$(tr_cle c9.fp.non)${NL}${NL}"
fi

[ "$FUSE_OK" -eq 1 ] && O="$O$(tr_cle c9.fuse.ok)" || O="$O$(tr_cle c9.fuse.non)"

case "$NV" in 1) R=$(tr_cle c9.verdict.1); X=$(tr_cle c9.xu.1);; *) R=$(tr_cle c9.verdict.0); X=$(tr_cle c9.xu.0);; esac
export NV X
j "$(tr_cle c9.comp)" "$O" "$R" "$(tr_cle c9.cmd)"
