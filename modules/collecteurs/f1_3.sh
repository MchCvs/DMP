#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'
. "$(dirname "$0")/../i18n/langues.sh"
export NV=3
j "$(tr_cle f1_3.comp)" "$(tr_cle f1_3.observations)" "$(tr_cle f1_3.res)" "$(tr_cle f1_3.cmd)"
