#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'; export LC_ALL=C
. "$(dirname "$0")/../i18n/langues.sh"

L=$(apt list --upgradable 2>/dev/null | tail -n +2); UP=$(echo "$L" | grep -c .); SU=$(echo "$L" | grep -ci security)
ST=/var/lib/apt/periodic/update-success-stamp; [ -f $ST ] && AG=$(( ($(date +%s)-$(stat -c %Y $ST))/86400 )) || AG=-1
SECL=$(tr_cle c1.type.secu); ORDL=$(tr_cle c1.type.ord)
LST=$( (echo "$L" | grep -i security; echo "$L" | grep -vi security) | grep . | head -15 | awk -v sec="$SECL" -v ord="$ORDL" -v f="$(tr_cle c1.ligne nom=%s ancien=%s nouveau=%s type=%s)" '{split($1,a,"/");o=$NF;sub(/\]/,"",o);s=($0~/[Ss]ecurity/)?sec:ord;printf f"\n",a[1],o,$2,s}')

if [ "$UP" -eq 0 ]; then
  O=$(tr_cle c1.ok)
else
  O=$(tr_cle c1.liste n="$UP" secu="$SU" liste="$LST")
fi

# Analyse des depots APT (detection FrankenDebian en lecture seule)
CODENAME=$(. /etc/os-release 2>/dev/null && echo "$VERSION_CODENAME")
IS_DERIVE=0
(. /etc/os-release 2>/dev/null && { [ "$ID" = linuxmint ] || [[ " $ID_LIKE " == *" ubuntu "* ]]; }) && IS_DERIVE=1
PINNING=0
ls /etc/apt/preferences /etc/apt/preferences.d/* >/dev/null 2>&1 && PINNING=1

FRANKEN_OUT=$(CODENAME="$CODENAME" PINNING="$PINNING" IS_DERIVE="$IS_DERIVE" python3 -c '
import os, glob, re

codename = os.environ.get("CODENAME", "").strip().lower()
has_pinning = os.environ.get("PINNING", "0") == "1"
is_derive = os.environ.get("IS_DERIVE", "0") == "1"

files = []
if os.path.isfile("/etc/apt/sources.list"):
    files.append("/etc/apt/sources.list")
files.extend(sorted(glob.glob("/etc/apt/sources.list.d/*.list")))
files.extend(sorted(glob.glob("/etc/apt/sources.list.d/*.sources")))

risks = []
seen = set()

def add_risk(key, detail):
    tag = (key, detail)
    if tag not in seen:
        seen.add(tag)
        risks.append(tag)

for path in files:
    fname = os.path.basename(path)
    try:
        with open(path, encoding="utf-8", errors="replace") as f:
            lines = f.readlines()
    except Exception:
        continue

    if path.endswith(".sources"):
        enabled = True
        uris = []
        suites = []
        for raw in lines:
            line = raw.strip()
            if not line or line.startswith("#"):
                continue
            if ":" in line:
                k, v = line.split(":", 1)
                k = k.strip().lower()
                v = v.strip()
                if k == "enabled" and v.lower() in ("no", "false", "0"):
                    enabled = False
                elif k == "uris":
                    uris.extend(v.split())
                elif k == "suites":
                    suites.extend(v.split())
        if not enabled:
            continue
        entries = [(u, s) for u in uris for s in (suites or [""])]
    else:
        entries = []
        for raw in lines:
            line = raw.strip()
            if not line or line.startswith("#") or not line.startswith("deb"):
                continue
            line = re.sub(r"\[[^\]]*\]", "", line)
            parts = line.split()
            if len(parts) >= 3:
                entries.append((parts[1], parts[2]))

    for uri, suite in entries:
        u_low = uri.lower()
        s_low = suite.lower()
        if "ppa.launchpad" in u_low or "launchpad.net" in u_low or "ubuntu.com" in u_low:
            if not is_derive:
                add_risk("ubuntu", f"{fname} ({uri})")
        elif "kali.org" in u_low:
            add_risk("kali", f"{fname} ({uri})")
        elif "linuxmint.com" in u_low:
            if not is_derive:
                add_risk("mint", f"{fname} ({uri})")
        elif "debian.org" in u_low or "deb.debian.org" in u_low:
            base_suite = s_low.split("-")[0].split("/")[0]
            if base_suite in ("sid", "unstable", "testing", "experimental") and codename not in ("sid", "unstable", "testing"):
                if not has_pinning:
                    add_risk("branch", f"{fname} ({suite})")

for k, d in risks:
    print(f"{k}|{d}")
' 2>/dev/null)

FRANKEN_CNT=0
FRANKEN_FILES=""
FRANKEN_CMD=""
if [ -n "$FRANKEN_OUT" ]; then
  FRANKEN_LST=""
  while IFS='|' read -r rtype rdetail; do
    [ -z "$rtype" ] && continue
    FRANKEN_CNT=$((FRANKEN_CNT + 1))
    RLABEL=$(tr_cle "c1.franken.type.$rtype")
    FRANKEN_LST="${FRANKEN_LST}${NL}$(tr_cle c1.franken.ligne type="$RLABEL" detail="$rdetail")"
    FNAME="${rdetail%% (*}"
    case ",$FRANKEN_FILES," in *",$FNAME,"*) ;; *) FRANKEN_FILES="${FRANKEN_FILES:+$FRANKEN_FILES, }$FNAME" ;; esac
    if [ "$FNAME" != "sources.list" ] && [[ "$FRANKEN_CMD" != *"$FNAME.disabled"* ]]; then
      FRANKEN_CMD="${FRANKEN_CMD:+$FRANKEN_CMD && }sudo mv /etc/apt/sources.list.d/$FNAME /etc/apt/sources.list.d/$FNAME.disabled"
    fi
  done <<< "$FRANKEN_OUT"
  [ -z "$FRANKEN_CMD" ] && FRANKEN_CMD="sudo nano /etc/apt/sources.list"
  O="$O${NL}${NL}$(tr_cle c1.franken.alerte n="$FRANKEN_CNT" liste="$FRANKEN_LST")"
elif [ "$IS_DERIVE" -eq 1 ]; then
  O="$O${NL}${NL}$(tr_cle c1.franken.ok.derive)"
else
  O="$O${NL}${NL}$(tr_cle c1.franken.ok)"
fi

[ $AG -ge 0 ] && O="$O${NL}${NL}$(tr_cle c1.verif jours="$AG")"
[ $AG -ge 7 ] && O="$O $(tr_cle c1.verif.alerte)"
O="$O${NL}${NL}$(tr_cle c1.mode_emploi)"

if [ "$FRANKEN_CNT" -gt 0 ]; then
  NV=2
  R=$(tr_cle c1.verdict.franken)
  if [ "$SU" -gt 0 ]; then
    X="$(tr_cle c1.xu.franken n="$FRANKEN_CNT" fichiers="$FRANKEN_FILES" cmd="$FRANKEN_CMD")${NL}${NL}$(tr_cle c1.xu.secu u="$SU")"
  else
    X=$(tr_cle c1.xu.franken n="$FRANKEN_CNT" fichiers="$FRANKEN_FILES" cmd="$FRANKEN_CMD")
  fi
elif [ "$SU" -gt 0 ]; then
  NV=2; R=$(tr_cle c1.verdict.secu); X=$(tr_cle c1.xu.secu u="$SU")
elif [ "$UP" -gt 0 ]; then
  NV=1; R=$(tr_cle c1.verdict.ord); X=$(tr_cle c1.xu.ord)
else
  NV=0; R=$(tr_cle c1.verdict.ok); X=$(tr_cle c1.xu.ok)
fi

export NV X
j "$(tr_cle c1.comp)" "$O" "$R" "$(tr_cle c1.cmd)"
