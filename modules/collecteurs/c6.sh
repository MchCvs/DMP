#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'; export LC_ALL=C
. "$(dirname "$0")/../i18n/langues.sh"

DATA=$(python3 - << 'PY'
import subprocess, re, glob, json

import os
is_derive = False
if os.path.exists("/etc/os-release"):
    osr = open("/etc/os-release", encoding="utf-8", errors="ignore").read().lower()
    is_derive = ("id=linuxmint" in osr or "ubuntu" in osr)
nff = is_derive
if not nff:
    for sf in glob.glob("/etc/apt/sources.list*") + glob.glob("/etc/apt/sources.list.d/*"):
        try:
            if "non-free-firmware" in open(sf, encoding="utf-8", errors="ignore").read():
                nff = True; break
        except Exception: pass

lspci = subprocess.run(["lspci", "-k"], capture_output=True, text=True).stdout
no_drv = []
cur_dev, has_drv, has_mod = "", False, False
ignore_cls = ("Host bridge", "PCI bridge", "ISA bridge", "SMBus", "RAM memory", "System peripheral", "Signal processing controller")
for line in lspci.splitlines():
    if not line.startswith("\t") and not line.startswith(" "):
        if cur_dev and not has_drv and has_mod and not any(c in cur_dev for c in ignore_cls):
            no_drv.append(cur_dev.split(": ", 1)[-1][:55])
        cur_dev, has_drv, has_mod = line.strip(), False, False
    elif "Kernel driver in use:" in line:
        has_drv = True
    elif "Kernel modules:" in line:
        has_mod = True
if cur_dev and not has_drv and has_mod and not any(c in cur_dev for c in ignore_cls):
    no_drv.append(cur_dev.split(": ", 1)[-1][:55])
klog = subprocess.run(["journalctl", "-k", "-b", "--no-pager", "-o", "cat"], capture_output=True, text=True).stdout
pats = [
    (r"(iwlwifi|intel/ibt)[^\s\x27\"]*", "firmware-iwlwifi"),
    (r"(rtw\d+|rtl_nic|rtl_bt|rtlwifi)[^\s\x27\"]*", "firmware-realtek"),
    (r"(ath\d+k|qca|ar3k)[^\s\x27\"]*", "firmware-atheros"),
    (r"(brcm/brcmfmac)[^\s\x27\"]*", "firmware-brcm80211"),
    (r"(mediatek|mt79|mt76)[^\s\x27\"]*", "firmware-mediatek"),
    (r"(amdgpu|radeon)[^\s\x27\"]*", "firmware-amd-graphics"),
    (r"(i915|xe)[^\s\x27\"]*", "firmware-intel-graphics"),
    (r"(nvidia)[^\s\x27\"]*", "firmware-misc-nonfree"),
    (r"(intel/sof|sof-)[^\s\x27\"]*", "firmware-sof-signed"),
]
fw_miss, fw_pkgs = [], []
for l in klog.splitlines():
    if "firmware: failed to load" not in l and "Direct firmware load for" not in l: continue
    for pat, pkg in pats:
        m = re.search(pat, l, re.I)
        if m:
            f = m.group(0).rstrip(".,:)")
            if f not in fw_miss: fw_miss.append(f)
            if pkg not in fw_pkgs: fw_pkgs.append(pkg)
dkms_bad = []
try:
    dk = subprocess.run(["dkms", "status"], capture_output=True, text=True).stdout
    for l in dk.splitlines():
        if l.strip() and "installed" not in l.lower(): dkms_bad.append(l.strip()[:50])
except FileNotFoundError: pass
print(json.dumps({"nff":nff,"is_derive":is_derive,"no_drv":no_drv[:5],"fw_miss":fw_miss[:5],"fw_pkgs":fw_pkgs,"dkms_bad":dkms_bad[:4]}))
PY
)
eval "$(python3 -c 'import json,sys,shlex
for k,v in json.loads(sys.argv[1]).items():
 v = ", ".join(v) if isinstance(v,list) else (1 if v is True else (0 if v is False else v))
 print(f"{k.upper()}={shlex.quote(str(v))}")' "$DATA")"
NV=0; { [ "$NFF" -eq 0 ] || [ -n "$NO_DRV" ]; } && NV=1
{ [ -n "$FW_MISS" ] || [ -n "$DKMS_BAD" ]; } && NV=2
O="$(tr_cle c6.intro)${NL}${NL}"
[ -n "$NO_DRV" ] && O="$O$(tr_cle c6.drv.alerte list="$NO_DRV")${NL}${NL}" || O="$O$(tr_cle c6.drv.ok)${NL}${NL}"
[ -n "$FW_MISS" ] && O="$O$(tr_cle c6.fw.alerte files="$FW_MISS" pkgs="${FW_PKGS:-firmware-misc-nonfree}")${NL}${NL}" || O="$O$(tr_cle c6.fw.ok)${NL}${NL}"
if [ "$IS_DERIVE" -eq 1 ]; then
  O="$O$(tr_cle c6.nff.derive)${NL}${NL}"
elif [ "$NFF" -eq 1 ]; then
  O="$O$(tr_cle c6.nff.ok)${NL}${NL}"
else
  O="$O$(tr_cle c6.nff.non)${NL}${NL}"
fi
[ -n "$DKMS_BAD" ] && O="$O$(tr_cle c6.dkms.alerte list="$DKMS_BAD")" || O="$O$(tr_cle c6.dkms.ok)"
case "$NV" in 2) R=$(tr_cle c6.verdict.2); X=$(tr_cle c6.xu.2);; 1) R=$(tr_cle c6.verdict.1); X=$(tr_cle c6.xu.1);; *) R=$(tr_cle c6.verdict.0); X=$(tr_cle c6.xu.0);; esac
export NV X
j "$(tr_cle c6.comp)" "$O" "$R" "$(tr_cle c6.cmd)"
