#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'
. "$(dirname "$0")/../i18n/langues.sh"
UPTIME=$(uptime -p 2>/dev/null | sed 's/up //')
LOAD=$(cat /proc/loadavg | awk '{print $1}')
export NV=3
j "$(tr_cle e5.comp)" "$(tr_cle e5.observations uptime="$UPTIME" load="$LOAD")" "$(tr_cle e5.res)" "$(tr_cle e5.cmd)"
