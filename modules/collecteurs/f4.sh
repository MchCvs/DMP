#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'
. "$(dirname "$0")/../i18n/langues.sh"
LAST_BOOT=$(stat /var/log/apt/history.log 2>/dev/null | grep Modify | cut -d' ' -f2-3); LAST_BOOT=${LAST_BOOT:-$(tr_cle f4.inconnu)}
CHANGES=$(grep -E "apt(-get)? (install|remove|purge)" /var/log/apt/history.log 2>/dev/null | wc -l)
export NV=3
j "$(tr_cle f4.comp)" "$(tr_cle f4.observations last="$LAST_BOOT" changes="$CHANGES")" "$(tr_cle f4.res)" "$(tr_cle f4.cmd)"
