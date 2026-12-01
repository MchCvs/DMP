#!/bin/bash
C=$(nproc)
. "$(dirname "$0")/../i18n/langues.sh"
M=$(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | tr -d '"\\' | xargs)
L=$(cut -d' ' -f1 /proc/loadavg)
if [ "$C" -ge 8 ]; then LV=3; elif [ "$C" -ge 4 ]; then LV=2; else LV=1; fi
case "$M" in
*Core*i3*) GM=3;;
*Core*i5*) GM=5;;
*Core*i7*) GM=7;;
*Core*i9*) GM=9;;
esac
case "$M" in
*Core*i[3579]*) FA=intel;;
*Ryzen*) FA=amd;;
*) FA=other;;
esac
OV=""; awk "BEGIN{exit !($L>$C)}" && OV=1
Y=""
if [[ "$M" =~ i[3579]-([0-9]{4,5}) ]]; then n=${BASH_REMATCH[1]}
 if [ ${#n} -eq 5 ] || [ "${n:0:1}" = 1 ]; then g=${n:0:2}; else g=${n:0:1}; fi; Y=$((2009+g))
elif [[ "$M" =~ Ryzen\ [3579]\ ([0-9]{4}) ]]; then
 case ${BASH_REMATCH[1]:0:1} in 1) Y=2017;; 2) Y=2018;; 3) Y=2019;; 4) Y=2021;; 5) Y=2020;; 6|7) Y=2022;; *) Y=2024;; esac
fi
AC=""
if [ -n "$Y" ]; then A=$(( $(date +%Y) - Y ))
 if [ $A -le 3 ]; then AC=new; elif [ $A -le 6 ]; then AC=mid; else AC=ancien; fi
fi

T_COMP=$(tr_cle "a1.comp")
T_CMD=$(tr_cle "a1.cmd")
Q=$(tr_cle "a1.coeurs.$LV")
O=$(tr_cle "a1.observations" m="$M" c="$C" q="$Q" l="$L")
R=$(tr_cle "a1.verdict.ok")
[ "$OV" = "1" ] && R=$(tr_cle "a1.verdict.surcharge")
case "$GM" in
  3) GAMME=entree_de_gamme ;;
  5) GAMME=milieu_de_gamme ;;
  7) GAMME=haut_de_gamme ;;
  *) GAMME=tres_haut_de_gamme ;;
esac
GX=$(tr_cle "a1.gamme.$GAMME.texte")
GN=$(tr_cle "a1.gamme.$GAMME.nom")
CPU_TXT=""
if [ "$FA" = "intel" ]; then CPU_TXT=$(tr_cle "a1.cpu.intel" gn="$GN" gx="$GX")
elif [ "$FA" = "amd" ]; then CPU_TXT=$(tr_cle "a1.cpu.amd" gn="$GN" gx="$GX")
else CPU_TXT=$(tr_cle "a1.age.inconnu")
fi

AGE_TXT=""
if [ -n "$Y" ]; then
  AD=$(tr_cle "a1.age.$AC")
  AGE_TXT=$(tr_cle "a1.age" d="$AD" y="$Y")
fi

USAGE_TXT=$(tr_cle "a1.usage.$LV")
NV=0
[ "$OV" = "1" ] && NV=2
O="$O

$CPU_TXT

$AGE_TXT

$USAGE_TXT"


T_COMP=$(printf '%s' "$T_COMP" | python3 -c "import json,sys; print(json.dumps(sys.stdin.read()))")
O=$(printf '%s' "$O" | python3 -c "import json,sys; print(json.dumps(sys.stdin.read()))")
R=$(printf '%s' "$R" | python3 -c "import json,sys; print(json.dumps(sys.stdin.read()))")
T_CMD=$(printf '%s' "$T_CMD" | python3 -c "import json,sys; print(json.dumps(sys.stdin.read()))")

printf '{"comprendre":%s,"observations":%s,"resultat":%s,"informations_techniques":{"cores":%s,"load":%s,"model":"%s","cmd":%s},"niveau":%s}
' "$T_COMP" "$O" "$R" "$C" "$L" "$M" "$T_CMD" "$NV"
