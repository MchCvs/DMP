#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'; export LC_ALL=C
. "$(dirname "$0")/../i18n/langues.sh"

DATA=$(python3 - << 'PY'
import os, pwd, grp, shutil, json

uid = os.getuid()
user = os.environ.get("USER") or pwd.getpwuid(uid).pw_name
user_groups = set()
try:
    pw = pwd.getpwnam(user)
    user_groups.add(grp.getgrgid(pw.pw_gid).gr_name)
except Exception:
    pass
for g in grp.getgrall():
    if user in g.gr_mem:
        user_groups.add(g.gr_name)

all_sys_groups = {g.gr_name for g in grp.getgrall()}
has_sudo_bin = shutil.which("sudo") is not None
in_sudo = (uid == 0) or ("sudo" in user_groups)
in_dialout = "dialout" in user_groups
in_plugdev = "plugdev" in user_groups
in_lpadmin = "lpadmin" in user_groups
in_scanner = "scanner" in user_groups

virt_missing = []
for vg in ("docker", "libvirt", "vboxusers"):
    if vg in all_sys_groups and vg not in user_groups:
        virt_missing.append(vg)

print(json.dumps({
    "user": user,
    "has_sudo_bin": has_sudo_bin,
    "in_sudo": in_sudo,
    "in_dialout": in_dialout,
    "in_plugdev": in_plugdev,
    "in_lpadmin": in_lpadmin,
    "in_scanner": in_scanner,
    "virt_missing": virt_missing
}))
PY
)

eval "$(python3 -c 'import json,sys,shlex
for k,v in json.loads(sys.argv[1]).items():
 v = ", ".join(v) if isinstance(v,list) else (1 if v is True else (0 if v is False else v))
 print(f"{k.upper()}={shlex.quote(str(v))}")' "$DATA")"

NV=0
{ [ -n "$VIRT_MISSING" ] || [ "$IN_DIALOUT" -eq 0 ] || [ "$IN_LPADMIN" -eq 0 ]; } && NV=1
{ [ "$HAS_SUDO_BIN" -eq 0 ] || [ "$IN_SUDO" -eq 0 ]; } && NV=2

O="$(tr_cle c7.intro user="$USER")${NL}${NL}"
if [ "$HAS_SUDO_BIN" -eq 0 ]; then
  O="$O$(tr_cle c7.sudo.absent user="$USER")${NL}${NL}"
elif [ "$IN_SUDO" -eq 1 ]; then
  O="$O$(tr_cle c7.sudo.ok user="$USER")${NL}${NL}"
else
  O="$O$(tr_cle c7.sudo.non user="$USER")${NL}${NL}"
fi

O="$O$(tr_cle c7.usb.titre dialout="$IN_DIALOUT" plugdev="$IN_PLUGDEV")${NL}"
if [ "$IN_DIALOUT" -eq 1 ] && [ "$IN_PLUGDEV" -eq 1 ]; then
  O="$O$(tr_cle c7.usb.ok)${NL}${NL}"
else
  O="$O$(tr_cle c7.usb.manque user="$USER")${NL}${NL}"
fi

if [ "$IN_LPADMIN" -eq 1 ] && [ "$IN_SCANNER" -eq 1 ]; then
  O="$O$(tr_cle c7.print.ok)${NL}${NL}"
else
  O="$O$(tr_cle c7.print.manque user="$USER")${NL}${NL}"
fi

if [ -n "$VIRT_MISSING" ]; then
  O="$O$(tr_cle c7.virt.manque list="$VIRT_MISSING" user="$USER")"
else
  O="$O$(tr_cle c7.virt.ok)"
fi

MISS_GRP=""
[ "$IN_DIALOUT" -eq 0 ] && MISS_GRP="${MISS_GRP:+$MISS_GRP, }dialout"
[ "$IN_PLUGDEV" -eq 0 ] && MISS_GRP="${MISS_GRP:+$MISS_GRP, }plugdev"
[ "$IN_LPADMIN" -eq 0 ] && MISS_GRP="${MISS_GRP:+$MISS_GRP, }lpadmin"
[ "$IN_SCANNER" -eq 0 ] && MISS_GRP="${MISS_GRP:+$MISS_GRP, }scanner"
[ -n "$VIRT_MISSING" ] && MISS_GRP="${MISS_GRP:+$MISS_GRP, }$VIRT_MISSING"
case "$NV" in 2) R=$(tr_cle c7.verdict.2); X=$(tr_cle c7.xu.2);; 1) R=$(tr_cle c7.verdict.1 miss="$MISS_GRP"); X=$(tr_cle c7.xu.1 miss="$MISS_GRP");; *) R=$(tr_cle c7.verdict.0); X=$(tr_cle c7.xu.0);; esac
export NV X
j "$(tr_cle c7.comp)" "$O" "$R" "$(tr_cle c7.cmd)"
