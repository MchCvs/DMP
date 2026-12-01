#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'
. "$(dirname "$0")/../i18n/langues.sh"
export NV=3
j "$(tr_cle e4_1.comp)" "$(tr_cle e4_1.observations)" "$(tr_cle e4_1.res)" "$(tr_cle e4_1.cmd)"
