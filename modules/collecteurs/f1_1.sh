#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'
. "$(dirname "$0")/../i18n/langues.sh"
ERRORS=$(dmesg 2>/dev/null | grep -i error | wc -l)
if [ "$ERRORS" -eq 0 ]; then RES=$(tr_cle f1_1.ok); else RES=$(tr_cle f1_1.err); fi
export NV=3
j "$(tr_cle f1_1.comp)" "$(tr_cle f1_1.observations errors="$ERRORS")" "$RES" "$(tr_cle f1_1.cmd)"
