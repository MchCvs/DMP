#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'
. "$(dirname "$0")/../i18n/langues.sh"
DATE=$(date '+%Y-%m-%d %H:%M:%S')
export NV=3
j "$(tr_cle e3_1.comp)" "$(tr_cle e3_1.observations date="$DATE")" "$(tr_cle e3_1.res)" "$(tr_cle e3_1.cmd)"
