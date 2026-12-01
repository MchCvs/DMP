#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'
. "$(dirname "$0")/../i18n/langues.sh"
CORES=$(nproc)
RAM=$(free -h | grep "^Mem:" | awk '{print $2}')
DISK=$(df -h / | tail -1 | awk '{print $2}'); DISK=${DISK:-$(tr_cle e1.nd)}
HOST=$(hostname)
export NV=3
j "$(tr_cle e1.comp)" "$(tr_cle e1.observations h="$HOST" c="$CORES" r="$RAM" d="$DISK")" "$(tr_cle e1.res)" "nproc, free -h, df -h, hostname"
