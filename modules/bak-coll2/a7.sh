#!/bin/bash
source "$(dirname "$0")/lib.sh"
. /etc/os-release
j "Debian est le système d'exploitation : le grand chef d'orchestre qui fait fonctionner ensemble tout le matériel et tous vos programmes." "Vous utilisez $PRETTY_NAME. Son noyau (le cœur du système, qui parle directement au matériel) est en version $(uname -r), pour une architecture $(uname -m). Pourquoi c'est important : connaître sa version permet de savoir si elle est encore suivie et mise à jour. Debian est réputé pour sa stabilité." "Système reconnu" "/etc/os-release, uname"
