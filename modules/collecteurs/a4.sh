#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'
. "$(dirname "$0")/../i18n/langues.sh"
F=$(ip route | awk '/default/{print $5;exit}')
if [ -z "$F" ]; then
  NM_UNMAN=$(python3 -c '
import subprocess, re
try:
    nm = subprocess.run(["systemctl", "is-active", "NetworkManager"], capture_output=True, text=True).stdout.strip()
    if nm != "active":
        print("")
    else:
        ifaces = []
        with open("/etc/network/interfaces", encoding="utf-8", errors="ignore") as f:
            for line in f:
                s = line.strip()
                if not s or s.startswith("#"): continue
                m = re.match(r"^iface\s+([^\s]+)", s)
                if m and m.group(1) != "lo":
                    ifaces.append(m.group(1))
        print(", ".join(dict.fromkeys(ifaces)))
except Exception:
    print("")
' 2>/dev/null)
  if [ -n "$NM_UNMAN" ]; then
    export NV=2
    j "$(tr_cle a4.comprendre)" "$(tr_cle a4.no_obs)${NL}${NL}$(tr_cle a4.nm_unmanaged ifaces="$NM_UNMAN")" "$(tr_cle a4.nm_unmanaged.verdict)" "ip route, NetworkManager"
    exit
  fi
  export NV=2; j "$(tr_cle a4.comprendre)" "$(tr_cle a4.no_obs)" "$(tr_cle a4.no_verdict)" "ip route"; exit
fi
A=$(ip -4 -o addr show "$F" | awk '{print $4}' | head -1)
WL=""; [ -d /sys/class/net/$F/wireless ] && WL=1
if [ -n "$WL" ]; then K=$(tr_cle a4.type.wifi); XU=$(tr_cle a4.conseil.wifi)
else K=$(tr_cle a4.type.cable); XU=$(tr_cle a4.conseil.cable); fi
X=$(tr_cle a4.suffit xu="$XU")
O=$(tr_cle a4.observations k="$K" f="$F" a="$A")
R=$(tr_cle a4.verdict.ok)
pg(){ o=$(ping -c3 -i0.2 -W1 "$1" 2>/dev/null); L=$(echo "$o" | sed -n 's/.* \([0-9]*\)% packet loss.*/\1/p'); }
pg 1.1.1.1; NI=${L:-100}
if [ "$NI" -ge 100 ]; then NV=2; elif [ "$NI" -gt 0 ]; then NV=1; else NV=0; fi

FW_OUT=$(journalctl -k -b --no-pager -o cat 2>/dev/null | python3 -c '
import sys, re, glob
txt = sys.stdin.read()
pats = [
    (r"(iwlwifi|intel/ibt)[^\s\x27\"]*", "firmware-iwlwifi"),
    (r"(rtw\d+|rtl_nic|rtl_bt|rtlwifi)[^\s\x27\"]*", "firmware-realtek"),
    (r"(ath\d+k|qca|ar3k)[^\s\x27\"]*", "firmware-atheros"),
    (r"(brcm/brcmfmac)[^\s\x27\"]*", "firmware-brcm80211"),
    (r"(mediatek|mt79|mt76)[^\s\x27\"]*", "firmware-mediatek"),
]
missing = []; pkgs = []
for line in txt.splitlines():
    if "firmware: failed to load" not in line and "Direct firmware load for" not in line:
        continue
    for pat, pkg in pats:
        m = re.search(pat, line, re.I)
        if m:
            fw = m.group(0).rstrip(".,:)")
            if fw not in missing: missing.append(fw)
            if pkg not in pkgs: pkgs.append(pkg)
has_nff = False
if os.path.exists("/etc/os-release"):
    osr = open("/etc/os-release", errors="ignore").read().lower()
    if "id=linuxmint" in osr or "ubuntu" in osr: has_nff = True
if not has_nff:
    for sf in glob.glob("/etc/apt/sources.list*") + glob.glob("/etc/apt/sources.list.d/*"):
        try:
            if "non-free-firmware" in open(sf, errors="ignore").read(): has_nff = True; break
        except Exception: pass
if missing:
    print("MISS|" + ", ".join(missing[:4]) + "|" + " ".join(pkgs) + "|" + ("1" if has_nff else "0"))
' 2>/dev/null)

if [ -n "$FW_OUT" ]; then
  IFS='|' read -r _ FW_FILES FW_PKGS FW_NFF <<< "$FW_OUT"
  [ "$NV" -lt 1 ] && NV=1
  R=$(tr_cle a4.fw.verdict)
  NFF_NOTE=""; [ "$FW_NFF" = "0" ] && NFF_NOTE="${NL}$(tr_cle a4.fw.nff_warn)"
  O="$O${NL}${NL}$(tr_cle a4.fw.alerte fichiers="$FW_FILES" paquets="$FW_PKGS" nff="$NFF_NOTE")"
  X="$X${NL}${NL}$(tr_cle a4.fw.xu paquets="$FW_PKGS")"
else
  O="$O${NL}${NL}$(tr_cle a4.fw.ok)"
fi

VPNS=$(ip -o link show up 2>/dev/null | awk -F': ' '{print $2}' | cut -d@ -f1 | grep -E '^(wg|tun|tap|tailscale|nordlynx|proton|mullvad)' | tr '
' ' ' | sed 's/ $//')
BRS=$(ip -o link show up 2>/dev/null | awk -F': ' '{print $2}' | cut -d@ -f1 | grep -E '^(br|virbr|docker|podman|cni)' | tr '
' ' ' | sed 's/ $//')
NFT_OK=0; systemctl is-active --quiet nftables 2>/dev/null && NFT_OK=1
if [ -n "$VPNS" ] || [ -n "$BRS" ] || [ "$NFT_OK" = "1" ]; then
  NET_ADV=""
  [ -n "$VPNS" ] && NET_ADV="$NET_ADV${NL}   • $(tr_cle a4.adv.vpn ifaces="$VPNS")"
  [ -n "$BRS" ] && NET_ADV="$NET_ADV${NL}   • $(tr_cle a4.adv.bridge ifaces="$BRS")"
  [ "$NFT_OK" = "1" ] && NET_ADV="$NET_ADV${NL}   • $(tr_cle a4.adv.nft)"
  O="$O${NL}${NL}$(tr_cle a4.adv.titre)$NET_ADV"
fi

NM_UNMAN=$(python3 -c '
import subprocess, re
try:
    nm = subprocess.run(["systemctl", "is-active", "NetworkManager"], capture_output=True, text=True).stdout.strip()
    if nm != "active":
        print("")
    else:
        ifaces = []
        with open("/etc/network/interfaces", encoding="utf-8", errors="ignore") as f:
            for line in f:
                s = line.strip()
                if not s or s.startswith("#"): continue
                m = re.match(r"^iface\s+([^\s]+)", s)
                if m and m.group(1) != "lo":
                    ifaces.append(m.group(1))
        print(", ".join(dict.fromkeys(ifaces)))
except Exception:
    print("")
' 2>/dev/null)
if [ -n "$NM_UNMAN" ]; then
  [ "$NV" -lt 1 ] && NV=1
  O="$O${NL}${NL}$(tr_cle a4.nm_unmanaged ifaces="$NM_UNMAN")"
fi
export NV X
j "$(tr_cle a4.comprendre)" "$O" "$R" "ip route, ip addr, journalctl -k"
