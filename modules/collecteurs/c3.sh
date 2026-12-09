#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'; export LC_ALL=C
. "$(dirname "$0")/../i18n/langues.sh"
mb(){ [ -d "$1" ] && du -sm "$1" 2>/dev/null | cut -f1 || echo 0; }
AR=$(apt-get -s autoremove 2>/dev/null | grep -c '^Remv'); CA=$(mb /var/cache/apt/archives); UC=$(mb ~/.cache); TR=$(mb ~/.local/share/Trash)
JL=$(python3 -c '
import subprocess, re
try:
    out = subprocess.check_output(["journalctl", "--disk-usage"], stderr=subprocess.DEVNULL, text=True)
    m = re.search(r"([0-9]+(?:[.,][0-9]+)?)\s*([BKMG])", out)
    if m:
        val = float(m.group(1).replace(",", "."))
        unit = m.group(2)
        mult = {"B": 1/(1024*1024), "K": 1/1024, "M": 1, "G": 1024}[unit]
        print(int(round(val * mult)))
    else:
        print(0)
except Exception:
    print(0)
')
JM=$((JL > 100 ? JL - 100 : 0))
FP_INFO=$(python3 -c '
import shutil, subprocess, re
if not shutil.which("flatpak"):
    print("0 0")
else:
    try:
        p = subprocess.run(["flatpak", "uninstall", "--unused"], input="n\n", capture_output=True, text=True, timeout=8)
        txt = (p.stdout or "") + "\n" + (p.stderr or "")
        lines = [l for l in txt.splitlines() if re.match(r"^\s*\d+\.\s+", l)]
        cnt = len(lines)
        mb_tot = 0.0
        for m in re.finditer(r"([0-9]+(?:[.,][0-9]+)?)\s*(kB|KB|MB|GB|Mio|Gio|kio)", txt):
            v = float(m.group(1).replace(",", "."))
            u = m.group(2).lower()
            if "g" in u: mb_tot += v * 1024
            elif "m" in u: mb_tot += v
            elif "k" in u: mb_tot += v / 1024
        print(f"{cnt} {int(round(mb_tot))}")
    except Exception:
        print("0 0")
')
FP=$(echo "$FP_INFO" | awk '{print $1}')
FM=$(echo "$FP_INFO" | awk '{print $2}')
KE=$(dpkg -l 'linux-image-[0-9]*' 2>/dev/null | grep -c '^ii'); RC=$(dpkg -l | grep -c '^rc')
REC=$((CA+TR+JM+FM))
if [ $REC -ge 2000 ] || [ $AR -gt 5 ] || [ $KE -gt 3 ]; then CL=big; elif [ $REC -ge 500 ] || [ $AR -gt 0 ] || [ ${FP:-0} -gt 0 ]; then CL=some; else CL=ok; fi
O="$(tr_cle c3.intro)${NL}${NL}"
O="$O$(tr_cle c3.paquets.titre n="$AR")${NL}$(tr_cle c3.paquets.role)${NL}$(tr_cle c3.paquets.que_faire)${NL}${NL}"
O="$O$(tr_cle c3.cache_apt.titre mo="$CA")${NL}$(tr_cle c3.cache_apt.role)${NL}$(tr_cle c3.cache_apt.que_faire)${NL}${NL}"
O="$O$(tr_cle c3.cache_app.titre mo="$UC")${NL}$(tr_cle c3.cache_app.role)${NL}$(tr_cle c3.cache_app.que_faire mo="$UC")${NL}${NL}"
O="$O$(tr_cle c3.corbeille.titre mo="$TR")${NL}$(tr_cle c3.corbeille.que_faire mo="$TR")${NL}${NL}"
O="$O$(tr_cle c3.noyaux.titre n="$KE")${NL}$(tr_cle c3.noyaux.pourquoi n="$KE")${NL}${NL}"
O="$O$(tr_cle c3.restes.titre n="$RC")${NL}"; [ "${RC:-0}" -gt 0 ] && O="$O$(tr_cle c3.restes.que_faire n="$RC")${NL}"; O="$O${NL}"
O="$O$(tr_cle c3.journaux.titre mo="$JL")${NL}$(tr_cle c3.journaux.role)${NL}$(tr_cle c3.journaux.que_faire mo="$JM")${NL}${NL}"
O="$O$(tr_cle c3.flatpak.titre n="$FP" mo="$FM")${NL}$(tr_cle c3.flatpak.role)${NL}$(tr_cle c3.flatpak.que_faire)${NL}${NL}"
O="$O$(tr_cle c3.recuperable mo="$REC")"
case $CL in
 big) R=$(tr_cle c3.verdict.big); X=$(tr_cle c3.xu.big);;
 some) R=$(tr_cle c3.verdict.some); X=$(tr_cle c3.xu.some);;
 *) R=$(tr_cle c3.verdict.ok); X=$(tr_cle c3.xu.ok);;
esac
UP=$(apt-get -s upgrade 2>/dev/null | grep -c '^Inst')
POSS=$(python3 -c 'import json,sys
ar,up,ca,rec,mu=int(sys.argv[1] or 0),int(sys.argv[2] or 0),int(sys.argv[3] or 0),int(sys.argv[4] or 0),sys.argv[5]
print(json.dumps({"updates":{"detected":up>0,"count":up},"autoremove":{"detected":ar>0,"count":ar},"cleanup":{"detected":rec>0,"apt_cache_mb":ca,"recoverable_mb":rec,"apt_cache_human":"%d %s"%(ca,mu)}}))' "$AR" "$UP" "$CA" "$REC" "$(tr_cle c3.unite)")
case "$CL" in big) NV=2;; some) NV=1;; *) NV=0;; esac
export POSS NV X
j "$(tr_cle c3.comp)" "$O" "$R" "$(tr_cle c3.cmd)"
