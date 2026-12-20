#!/bin/bash
source "$(dirname "$0")/lib.sh"
. "$(dirname "$0")/../i18n/langues.sh"
. /etc/os-release
if [ "$ID" = linuxmint ] || [[ " $ID_LIKE " == *" ubuntu "* ]]; then VC=derive; else
case "$VERSION_ID" in 13) VC=13;; 12) VC=12;; "") VC=none;; *) VC=old;; esac; fi
case "$VC" in
13) XU=$(tr_cle a7.xu.13);;
12) XU=$(tr_cle a7.xu.12);;
none) XU=$(tr_cle a7.xu.none);;
derive) XU=$(tr_cle a7.xu.derive);;
*) XU=$(tr_cle a7.xu.old);;
esac
if [ "$VC" = derive ]; then
  X="$XU"
else
  US=$(tr_cle a7.usage)
  X=$(tr_cle a7.suffit xu="$XU" usage="$US")
fi
O=$(tr_cle a7.observations p="$PRETTY_NAME" k="$(uname -r)" m="$(uname -m)")
R=$(tr_cle a7.verdict.$VC)
case "$VC" in 13|derive) NV=0;; 12) NV=1;; none) NV=3;; *) NV=2;; esac
export NV X
j "$(tr_cle a7.comp)" "$O" "$R" "/etc/os-release, uname"
