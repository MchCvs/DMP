#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'; export LC_ALL=C
. "$(dirname "$0")/../i18n/langues.sh"

DATA=$(python3 - << 'PY'
import os, glob, json
code, is_derive = "unknown", False
if os.path.exists("/etc/os-release"):
    for l in open("/etc/os-release", encoding="utf-8", errors="ignore"):
        if l.startswith("VERSION_CODENAME="):
            code = l.split("=", 1)[1].strip().strip('"\'')
        elif l.startswith("ID=") and "linuxmint" in l.lower():
            is_derive = True
        elif l.startswith("ID_LIKE=") and "ubuntu" in l.lower():
            is_derive = True
known = {"buster","bullseye","bookworm","trixie","forky","sid","unstable","testing","stable","oldstable"}
suites, lst, src, tiers = set(), [], [], 0
def reg(u, s):
    global tiers
    u_l = (u or "").lower()
    is_off = ("debian.org" in u_l or "debian-security" in u_l or (is_derive and ("ubuntu.com" in u_l or "linuxmint.com" in u_l)))
    if u and not is_off: tiers += 1
    b = s.split("-")[0].split("/")[0].lower()
    if b in known: suites.add(b)
files = (["/etc/apt/sources.list"] if os.path.isfile("/etc/apt/sources.list") else []) + sorted(glob.glob("/etc/apt/sources.list.d/*.list")) + sorted(glob.glob("/etc/apt/sources.list.d/*.sources"))
for p in files:
    if p.endswith(".sources"):
        src.append(p); u, s, en = [], [], True
        for r in open(p, encoding="utf-8", errors="ignore"):
            l = r.strip()
            if not l:
                if en and u: [reg(u[0], x) for x in s]
                u, s, en = [], [], True
            elif l.startswith("Enabled:"): en = l.split(":",1)[1].strip().lower() != "no"
            elif l.startswith("URIs:"): u = l.split(":",1)[1].split()
            elif l.startswith("Suites:"): s = l.split(":",1)[1].split()
        if en and u: [reg(u[0], x) for x in s]
    else:
        act = False
        for r in open(p, encoding="utf-8", errors="ignore"):
            w = r.strip().split()
            if w and w[0] in ("deb","deb-src") and len(w) >= 3:
                act = True; i = 2 if w[1].startswith("[") else 1
                if len(w) > i+1: reg(w[i], w[i+1])
        if act: lst.append(p)
mixed = sorted([x for x in suites if code != "unknown" and x != code and x not in ("stable","oldstable","testing")])
lgpg = os.path.exists("/etc/apt/trusted.gpg") and os.path.getsize("/etc/apt/trusted.gpg") > 0
td = len(glob.glob("/etc/apt/trusted.gpg.d/*.gpg")) + len(glob.glob("/etc/apt/trusted.gpg.d/*.asc"))
kr = len(glob.glob("/etc/apt/keyrings/*")) + len(glob.glob("/usr/share/keyrings/*"))
bsep = os.path.ismount("/boot")
st = os.statvfs("/boot" if bsep else "/")
bfree = int((st.f_bavail * st.f_frsize) / 1048576)
import subprocess, re
apt_ok = False
try:
    v = subprocess.check_output(["apt-get", "--version"], text=True).splitlines()[0]
    m = re.search(r"(\d+)\.(\d+)", v)
    if m and (int(m.group(1)), int(m.group(2))) >= (2, 9): apt_ok = True
except Exception: pass
can_mod = (not is_derive) and apt_ok
print(json.dumps({"codename":code,"is_derive":is_derive,"can_modernize":can_mod,"suites":sorted(suites),"mixed":mixed,"list_cnt":len(lst),"sources_cnt":len(src),"third_party":tiers,"legacy_gpg":lgpg,"trusted_d":td,"keyrings":kr,"boot_sep":bsep,"boot_free_mb":bfree}))
PY
)
eval "$(python3 -c 'import json,sys,shlex
for k,v in json.loads(sys.argv[1]).items():
 v = ", ".join(v) if isinstance(v,list) else (1 if v is True else (0 if v is False else v))
 print(f"{k.upper()}={shlex.quote(str(v))}")' "$DATA")"
NV=0; { [ "$LEGACY_GPG" -eq 1 ] || { [ "$LIST_CNT" -gt 0 ] && [ "$CAN_MODERNIZE" -eq 1 ]; }; } && NV=1
{ [ -n "$MIXED" ] || { [ "$BOOT_SEP" -eq 1 ] && [ "$BOOT_FREE_MB" -lt 150 ]; }; } && NV=2
O="$(tr_cle c5.intro code="$CODENAME")${NL}${NL}"
[ -n "$MIXED" ] && O="$O$(tr_cle c5.suites.mixte code="$CODENAME" mixed="$MIXED")${NL}${NL}" || O="$O$(tr_cle c5.suites.ok code="$CODENAME" suites="${SUITES:-$CODENAME}")${NL}${NL}"
O="$O$(tr_cle c5.format.titre list="$LIST_CNT" sources="$SOURCES_CNT" tiers="$THIRD_PARTY")${NL}"
if [ "$LIST_CNT" -gt 0 ]; then
  if [ "$CAN_MODERNIZE" -eq 1 ]; then
    O="$O$(tr_cle c5.format.legacy)${NL}${NL}"
  else
    O="$O$(tr_cle c5.format.legacy_old_apt)${NL}${NL}"
  fi
else
  O="$O$(tr_cle c5.format.deb822)${NL}${NL}"
fi
[ "$LEGACY_GPG" -eq 1 ] && O="$O$(tr_cle c5.gpg.legacy td="$TRUSTED_D" kr="$KEYRINGS")${NL}${NL}" || O="$O$(tr_cle c5.gpg.ok td="$TRUSTED_D" kr="$KEYRINGS")${NL}${NL}"
[ "$BOOT_SEP" -eq 1 ] && O="$O$(tr_cle c5.boot.separe mo="$BOOT_FREE_MB")" || O="$O$(tr_cle c5.boot.racine mo="$BOOT_FREE_MB")"
case "$NV" in 2) R=$(tr_cle c5.verdict.2); X=$(tr_cle c5.xu.2);; 1) R=$(tr_cle c5.verdict.1); X=$(tr_cle c5.xu.1);; *) R=$(tr_cle c5.verdict.0); X=$(tr_cle c5.xu.0);; esac
export NV X
j "$(tr_cle c5.comp)" "$O" "$R" "$(tr_cle c5.cmd)"
