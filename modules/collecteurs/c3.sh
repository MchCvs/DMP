#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'; export LC_ALL=C
. "$(dirname "$0")/../i18n/langues.sh"
mb(){ [ -d "$1" ] && du -sm "$1" 2>/dev/null | cut -f1 || echo 0; }
AR=$(apt-get -s autoremove 2>/dev/null | grep -c '^Remv'); CA=$(mb /var/cache/apt/archives); UC=$(mb ~/.cache); TR=$(mb ~/.local/share/Trash)
KE=$(dpkg -l 'linux-image-[0-9]*' 2>/dev/null | grep -c '^ii'); RC=$(dpkg -l | grep -c '^rc')
REC=$((CA+TR))
if [ $REC -ge 2000 ] || [ $AR -gt 5 ] || [ $KE -gt 3 ]; then CL=big; elif [ $REC -ge 500 ] || [ $AR -gt 0 ]; then CL=some; else CL=ok; fi
rub(){ # $1 = clé de rubrique, $2 = nombre ou taille, $3 = clé du rien (si nombre nul)
  if [ "$2" -gt 0 ] 2>/dev/null; then tr_cle "$1" n="$2" mo="$2"; else tr_cle c3.rien; fi
}
O="$(tr_cle c3.intro)${NL}${NL}"
O="$O$(tr_cle c3.paquets.titre n="$AR")${NL}$(tr_cle c3.paquets.role)${NL}$(tr_cle c3.paquets.que_faire)${NL}${NL}"
O="$O$(tr_cle c3.cache_apt.titre mo="$CA")${NL}$(tr_cle c3.cache_apt.role)${NL}$(tr_cle c3.cache_apt.que_faire)${NL}${NL}"
O="$O$(tr_cle c3.cache_app.titre mo="$UC")${NL}$(tr_cle c3.cache_app.role)${NL}$(tr_cle c3.cache_app.que_faire mo="$UC")${NL}${NL}"
O="$O$(tr_cle c3.corbeille.titre mo="$TR")${NL}$(tr_cle c3.corbeille.que_faire mo="$TR")${NL}${NL}"
O="$O$(tr_cle c3.noyaux.titre n="$KE")${NL}$(tr_cle c3.noyaux.pourquoi n="$KE")${NL}${NL}"
O="$O$(tr_cle c3.restes.titre n="$RC")${NL}"; [ "${RC:-0}" -gt 0 ] && O="$O$(tr_cle c3.restes.que_faire n="$RC")${NL}"; O="$O${NL}"
O="$O$(tr_cle c3.recuperable mo="$REC")"
case $CL in
 big) R=$(tr_cle c3.verdict.big); X=$(tr_cle c3.xu.big);;
 some) R=$(tr_cle c3.verdict.some); X=$(tr_cle c3.xu.some);;
 *) R=$(tr_cle c3.verdict.ok); X=$(tr_cle c3.xu.ok);;
esac
UP=$(apt-get -s upgrade 2>/dev/null | grep -c '^Inst')
POSS=$(python3 -c 'import json,sys
ar,up,ca,mu=int(sys.argv[1] or 0),int(sys.argv[2] or 0),int(sys.argv[3] or 0),sys.argv[4]
print(json.dumps({"updates":{"detected":up>0,"count":up},"autoremove":{"detected":ar>0,"count":ar},"cleanup":{"detected":ca>0,"apt_cache_mb":ca,"apt_cache_human":"%d %s"%(ca,mu)}}))' "$AR" "$UP" "$CA" "$(tr_cle c3.unite)")
case "$CL" in big) NV=2;; some) NV=1;; *) NV=0;; esac
export POSS NV X
j "$(tr_cle c3.comp)" "$O" "$R" "$(tr_cle c3.cmd)"
