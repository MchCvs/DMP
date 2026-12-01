#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'
. "$(dirname "$0")/../i18n/langues.sh"
export NV=3
j "$(tr_cle f1_2.comp)" "$(tr_cle f1_2.observations)" "$(tr_cle f1_2.res)" "$(tr_cle f1_2.cmd)"
