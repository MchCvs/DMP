#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'; export LC_ALL=C
. "$(dirname "$0")/../i18n/langues.sh"
. "$(dirname "$0")/../i18n/verdict.sh"
TBL=$(dpkg-query -Wf '${db:Status-Abbrev}\t${Installed-Size}\t${Package}\t${binary:Summary}\n' 2>/dev/null | awk -F'\t' '$1~/^ii/')
NI=$(echo "$TBL" | grep -c .); TOT=$(format_nombre "$(echo "$TBL" | awk -F'\t' '{s+=$2}END{printf "%.1f",s/1048576}')")
MAN=$(apt-mark showmanual | wc -l); HOLD=$(apt-mark showhold | wc -l); BRK=$(dpkg --audit 2>/dev/null | grep -c .); RC=$(dpkg -l | grep -c '^rc')
AUTO=$((NI-MAN))
BIG=$(echo "$TBL" | sort -t$'\t' -k2 -nr | head -10 | awk -F'\t' '{printf "%d\t%s\t%.0f\t%s\n",NR,$3,$2/1024,$4}')
AUD_LIST=$(dpkg --audit 2>/dev/null); MAN_LIST=$(apt-mark showmanual 2>/dev/null); AUTO_LIST=$(apt-mark showauto 2>/dev/null)
BIG2=""
while IFS=$'\t' read -r i nom mo sum; do
  [ -z "$nom" ] && continue
  role=$(vrole "$nom" "$sum")
  U=$(tr_cle "c2.pkg.$nom"); [ "$U" = "c2.pkg.$nom" ] && U=$(tr_cle c2.conduite.inconnu) && K=c2.conduite.inconnu || K=""
  if echo "$AUD_LIST" | grep -q "$nom"; then K=c2.conduite.casse; elif echo "$MAN_LIST" | grep -qx "$nom"; then K=c2.conduite.volontaire; elif echo "$AUTO_LIST" | grep -qx "$nom"; then K=c2.conduite.auto; else K=c2.conduite.mal_installe; fi
  [ "$U" = "$(tr_cle c2.conduite.inconnu)" ] && U=$(tr_cle c2.conduite.inconnu)
  VL=$(vline pkg "$nom"); [ -n "$VL" ] && VL="${NL}   $VL" || VL=""
  BIG2="$BIG2${NL}$(tr_cle c2.big.ligne i="$i" nom="$nom" mo="$mo" role="$role")${NL}   $U${NL}   $(tr_cle $K | sed "s/NOM/$nom/g")${VL}${NL}"
done <<< "$BIG"
BIG2="${NL}$(tr_cle c2.lourds.pourquoi)${NL}   $V_LEG${NL}${BIG2%$NL}"
O=$(tr_cle c2.observations ni="$NI" tot="$TOT" man="$MAN" auto="$AUTO" hold="$HOLD" brk="$BRK" rc="$RC" big="$BIG2")
ORIG_OUT=$(python3 -c '
import glob, os, subprocess, sys
is_derive = False
if os.path.exists("/etc/os-release"):
    osr = open("/etc/os-release", encoding="utf-8", errors="ignore").read().lower()
    is_derive = ("id=linuxmint" in osr or "ubuntu" in osr)
deb_pkgs = set(); ext_pkgs = {}
for p in glob.glob("/var/lib/apt/lists/*_Packages"):
    bn = os.path.basename(p).lower()
    is_deb = ("debian.org" in bn or "debian-security" in bn or "deb.debian" in bn or (is_derive and ("ubuntu.com" in bn or "linuxmint.com" in bn)))
    src = bn.split("_")[0]
    try:
        with open(p, encoding="utf-8", errors="replace") as f:
            for line in f:
                if line.startswith("Package: "):
                    pkg = line[9:].strip()
                    if is_deb: deb_pkgs.add(pkg)
                    elif pkg not in ext_pkgs: ext_pkgs[pkg] = src
    except Exception: pass
if not deb_pkgs: sys.exit(0)
out = subprocess.check_output(["dpkg-query", "-Wf", "${db:Status-Abbrev}\t${Package}\n"], text=True)
ext_found = []; loc_found = []
for line in out.splitlines():
    if not line.startswith("ii"): continue
    pkg = line.split("\t", 1)[1].strip()
    if pkg in deb_pkgs: continue
    if pkg in ext_pkgs: ext_found.append(f"{pkg} ({ext_pkgs[pkg]})")
    else: loc_found.append(pkg)
sep = ";;"
print(f"EXT|{len(ext_found)}|{sep.join(sorted(ext_found)[:8])}")
print(f"LOC|{len(loc_found)}|{sep.join(sorted(loc_found)[:8])}")
' 2>/dev/null)
EXT_CNT=0; EXT_LST=""; LOC_CNT=0; LOC_LST=""
while IFS='|' read -r tag cnt lst; do
  [ "$tag" = "EXT" ] && EXT_CNT="$cnt" && EXT_LST="${lst//;;/${NL}      • }"
  [ "$tag" = "LOC" ] && LOC_CNT="$cnt" && LOC_LST="${lst//;;/${NL}      • }"
done <<< "$ORIG_OUT"

if [ -n "$ORIG_OUT" ]; then
  if [ "$EXT_CNT" -eq 0 ] && [ "$LOC_CNT" -eq 0 ]; then
    O="$O${NL}${NL}$(tr_cle c2.orig.ok)"
  else
    ORIG_BLOC=$(tr_cle c2.orig.intro)
    [ "$EXT_CNT" -gt 0 ] && ORIG_BLOC="$ORIG_BLOC${NL}$(tr_cle c2.orig.ext n="$EXT_CNT" liste="$EXT_LST")"
    [ "$LOC_CNT" -gt 0 ] && ORIG_BLOC="$ORIG_BLOC${NL}$(tr_cle c2.orig.loc n="$LOC_CNT" liste="$LOC_LST")"
    ORIG_BLOC="$ORIG_BLOC${NL}$(tr_cle c2.orig.conseil)"
    O="$O${NL}${NL}$ORIG_BLOC"
  fi
fi

if [ $BRK -gt 0 ]; then HL=brk; elif [ $HOLD -gt 0 ]; then HL=hold; else HL=ok; fi
case $HL in
 brk) R=$(tr_cle c2.verdict.brk); X=$(tr_cle c2.xu.brk);;
 hold) R=$(tr_cle c2.verdict.hold); X=$(tr_cle c2.xu.hold hold="$HOLD");;
 *) R=$(tr_cle c2.verdict.ok); X=$(tr_cle c2.xu.ok);;
esac
case $HL in brk) NV=2;; hold) NV=1;; *) NV=0;; esac
if [ "$HL" = "ok" ] && [ $((EXT_CNT + LOC_CNT)) -gt 0 ]; then
  X="$X${NL}${NL}$(tr_cle c2.xu.orig n=$((EXT_CNT + LOC_CNT)))"
fi
export NV X
j "$(tr_cle c2.comp)" "$O" "$R" "$(tr_cle c2.cmd)"
