#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'; export LC_ALL=C
. "$(dirname "$0")/../i18n/langues.sh"
. "$(dirname "$0")/../i18n/verdict.sh"
L=$(systemd-analyze 2>/dev/null | head -1)
[ -z "$L" ] && { j "$(tr_cle b8.comp_no)" "$(tr_cle b8.no_o)" "$(tr_cle b8.no_r)" "$(tr_cle b8.no_cmd)"; exit; }
eval "$(python3 - "$L" <<'P'
import re,sys
l=sys.argv[1]
def sec(t):
    s=0
    for v,u in re.findall(r'([\d.]+)(min|ms|us|s)',t):
        v=float(v); s+=v*60 if u=="min" else v/1000 if u=="ms" else v/1e6 if u=="us" else v
    return s
body=l.split(" in ",1)[-1]; parts=body.split("=")[0].split("+"); d={"firmware":0,"loader":0,"kernel":0,"initrd":0,"userspace":0}
for p in parts:
    m=re.search(r'(.*)\((\w+)\)',p)
    if m and m.group(2) in d: d[m.group(2)]=sec(m.group(1))
m=re.search(r'=\s*(.+)$',l); d["total"]=sec(m.group(1)) if m else sum(d.values())
for k,v in d.items(): print(f'{k}={v:.1f}')
P
)"
BL=$(systemd-analyze blame --no-pager 2>/dev/null | head -8)
desc(){ case "$1" in
 NetworkManager-wait-online*) tr_cle b8.desc.networkmanager_wait_online;;
 plymouth*) tr_cle b8.desc.plymouth;;
 apt-daily*|apt*) tr_cle b8.desc.apt;;
 udisks2*) tr_cle b8.desc.udisks2;;
 fwupd*) tr_cle b8.desc.fwupd;;
 ModemManager*) tr_cle b8.desc.modemmanager;;
 cups*) tr_cle b8.desc.cups;;
 bluetooth*) tr_cle b8.desc.bluetooth;;
 accounts-daemon*) tr_cle b8.desc.accounts_daemon;;
 gdm*|lightdm*|sddm*) tr_cle b8.desc.gdm;;
 dev-*.device) tr_cle b8.desc.dev_device;;
 systemd-journal-flush*) tr_cle b8.desc.journal_flush;;
 systemd-udev-settle*) tr_cle b8.desc.udev_settle;;
 e2scrub*|fstrim*) tr_cle b8.desc.entretien_disque;;
 *) tr_cle b8.desc.autre;;
esac; }

BLT=""; i=0
while read -r t n; do [ -z "$n" ] && continue; i=$((i+1))
 tf=$(format_nombre "$(echo "$t" | sed -E 's/([0-9])(ms|s)$/\1 \2/')")
 BLT="$BLT${NL}$(tr_cle b8.blitem i="$i" n="$n" t="$tf" role="$(desc "$n")")${NL}"
done <<< "$BL"
dev=$(lsblk -no PKNAME "$(findmnt -no SOURCE /)" 2>/dev/null | head -1); DKC=none
if [ -n "$dev" ] && [ -r /sys/block/$dev/queue/rotational ]; then if [ "$(cat /sys/block/$dev/queue/rotational)" = 0 ]; then DKC=ssd; else DKC=hdd; fi; fi
FWZ=0; [ "$firmware" = 0.0 ] && FWZ=1
KP=$(format_nombre "$(awk -v k=$kernel -v i=$initrd 'BEGIN{printf "%.1f",k+i}')"); TT=${total%.*}
BIGC=$(awk -v a=$firmware -v b=$loader -v c=$KP -v d=$userspace 'BEGIN{m=a;n="fw";if(b>m){m=b;n="loader"};if(c>m){m=c;n="kernel"};if(d>m){m=d;n="svc"};print n}')
DB=$(uptime -s); if [ "${DMP_LANG:-fr}" = "fr" ] || [ "${DMP_LANG:-fr}" = "de" ] || [ "${DMP_LANG:-fr}" = "es" ]; then DB=$(echo "$DB" | sed -E "s|^([0-9]{4})-([0-9]{2})-([0-9]{2})|\3/\2/\1|"); fi
case "$DKC" in
 ssd) DK=$(tr_cle b8.dk.ssd);;
 hdd) DK=$(tr_cle b8.dk.hdd);;
 *) DK="";;
esac
if [ $FWZ = 1 ]; then FW=$(tr_cle b8.fw.nonmesure); else FW="$(format_nombre "$firmware") s"; fi
case $BIGC in fw) BIG=$(tr_cle b8.big.fw);; loader) BIG=$(tr_cle b8.big.loader);; kernel) BIG=$(tr_cle b8.big.kernel);; *) BIG=$(tr_cle b8.big.svc);; esac
O=$(tr_cle b8.intro db="$DB" total="$(format_nombre "$total")" fw="$FW" loader="$(format_nombre "$loader")" kp="$KP" kernel="$(format_nombre "$kernel")" initrd="$(format_nombre "$initrd")" userspace="$(format_nombre "$userspace")" blt="$BLT" dk="$DK")

# Analyse pedagogique des erreurs critiques au demarrage (journalctl -p 3 -b)
ERR_RAW=$(journalctl -p 3 -b --no-pager -o cat 2>/dev/null | grep -v '^-- ' | grep . | head -30)
ERR_OUT=$(python3 -c '
import sys, re
lines = [l.strip() for l in sys.stdin.read().splitlines() if l.strip()]
if not lines: sys.exit(0)
rules = [
    ("disk",  r"(i/o error|blk_update_request|ext4-fs error|btrfs.*error|nvme.*error|ata\d+\.\d+:.*(failed|error)|medium error)"),
    ("acpi",  r"(acpi bios error|acpi error|ae_not_found|ae_already_exists|_osc|firmware bug)"),
    ("gnome", r"(app-gnome-.*\.scope|gnome-session-binary|xdg-desktop-portal)"),
    ("wifi",  r"(iwlwifi|bluetooth|btusb|rtw|ath\d+k|brcmfmac|mt79|wlan)"),
    ("gpu",   r"(nouveau|amdgpu|i915|radeon|nvidia|drm:.*error|ring.*timeout)"),
    ("usb",   r"(usb \d+-|xhci_hcd|device descriptor read|unable to enumerate usb)"),
    ("tpm",   r"(tpm|ima:|apparmor)")
]
seen = set(); items = []
for line in lines:
    low = line.lower(); sig = re.sub(r"\b\d+\b", "N", low)[:70]
    if sig in seen: continue
    seen.add(sig); cat = "other"
    for cname, pat in rules:
        if re.search(pat, low): cat = cname; break
    clean = line.replace("\\x2d", "-")
    items.append((cat, clean if len(clean) <= 110 else clean[:107] + "..."))
    if len(items) >= 6: break
print(f"TOTAL|{len(lines)}")
for cat, msg in items: print(f"ITEM|{cat}|{msg}")
' <<< "$ERR_RAW" 2>/dev/null)
ERR_CNT=0; ERR_DISK=0; ERR_NON_BENIGN=0
if [ -n "$ERR_OUT" ]; then
  ERR_LST=""
  while IFS='|' read -r tag c1 c2; do
    if [ "$tag" = "TOTAL" ]; then ERR_CNT="$c1"
    elif [ "$tag" = "ITEM" ]; then
      [ "$c1" = "disk" ] && ERR_DISK=1
      [ "$c1" != "acpi" ] && [ "$c1" != "tpm" ] && [ "$c1" != "gnome" ] && ERR_NON_BENIGN=1
      ERR_LST="${ERR_LST}${NL}$(tr_cle b8.err.item cat="$(tr_cle "b8.err.cat.$c1")" msg="$c2" exp="$(tr_cle "b8.err.exp.$c1")")${NL}"
    fi
  done <<< "$ERR_OUT"
  O="$O${NL}${NL}$(tr_cle b8.err.alerte n="$ERR_CNT" liste="$ERR_LST")"
else
  O="$O${NL}${NL}$(tr_cle b8.err.ok)"
fi

if [ "$TT" -lt 30 ]; then R=$(tr_cle b8.verdict.rapide); elif [ "$TT" -lt 60 ]; then R=$(tr_cle b8.verdict.correct); else R=$(tr_cle b8.verdict.lent); fi
vx
if [ "$TT" -le 60 ]; then NV=0; elif [ "$TT" -le 120 ]; then NV=1; else NV=2; fi
if [ "$ERR_DISK" -eq 1 ]; then
  [ "$NV" -lt 2 ] && NV=2
  R=$(tr_cle b8.verdict.err_disk); X="$X${NL}${NL}$(tr_cle b8.err.xu_disk)"
elif [ "$ERR_NON_BENIGN" -eq 1 ]; then
  X="$X${NL}${NL}$(tr_cle b8.err.xu_warn n="$ERR_CNT")"
elif [ "$ERR_CNT" -gt 0 ]; then
  X="$X${NL}${NL}$(tr_cle b8.err.xu_benign n="$ERR_CNT")"
fi
export NV X
j "$(tr_cle b8.comp)" "$O" "$R" "$(tr_cle b8.cmd)"
