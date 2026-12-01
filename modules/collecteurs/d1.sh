#!/bin/bash
source "$(dirname "$0")/lib.sh"
. "$(dirname "$0")/../i18n/langues.sh"
export X="$(tr_cle d1.x)"
export NV=3
j "$(tr_cle d1.comp)" "$(tr_cle d1.o)" "$(tr_cle d1.res.start)" "$(tr_cle d1.cmd)"
