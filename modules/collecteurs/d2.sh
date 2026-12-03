#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'; export LC_ALL=C
. "$(dirname "$0")/../i18n/langues.sh"
pk(){ case "$1" in
 linux-image*) echo linux_image;;
 linux-headers*|linux-kbuild*|linux-compiler*) echo linux_headers;;
 firefox*) echo firefox;;
 chromium*|google-chrome*|brave*) echo navigateur;;
 thunderbird*) echo thunderbird;;
 libreoffice*) echo libreoffice;;
 gimp*) echo gimp;;
 inkscape*) echo inkscape;;
 vlc*|mpv*) echo video;;
 audacity*) echo audacity;;
 kdenlive*|openshot*|shotcut*) echo montage;;
 blender*) echo blender;;
 steam*) echo steam;;
 wine*) echo wine;;
 code|codium) echo editeur_code;;
 nodejs|npm) echo nodejs;;
 openjdk*|default-jre*|default-jdk*) echo java;;
 docker*|podman*) echo conteneurs;;
 virtualbox*|qemu*) echo machines_virtuelles;;
 texlive*) echo texlive;;
 nvidia*|xserver-xorg-video*) echo pilote_graphique;;
 firmware-*|amd64-microcode|intel-microcode) echo firmware;;
 task-*) echo lot_logiciels;;
 gnome-*|gnome|kde-*|plasma-*|xfce4*) echo bureau;;
 grub*) echo grub;;
 libc6*|systemd|systemd-*) echo base_systeme;;
 python3*) echo python;;
 gcc*|g++*|build-essential|make|cmake) echo outils_compilation;;
 git|git-*) echo git;;
 mariadb*|mysql*|postgresql*) echo base_donnees;;
 apache2*|nginx*) echo serveur_web;;
 cups*) echo impression;;
 ufw) echo pare_feu;;
 smartmontools) echo smartmontools;;
 locales*|keyboard-configuration|console-setup*) echo langue_clavier;;
 *) echo "";;
esac; }
secteur(){ case "$1" in
 libs|libdevel|oldlibs) echo libs;; python|perl|interpreters) echo langage;; kernel) echo kernel;;
 fonts) echo polices;; doc) echo doc;; devel|vcs) echo devel;; games) echo jeu;;
 graphics|photo) echo image;; video|sound|libs/multimedia) echo multimedia;;
 web|net|mail|httpd) echo reseau;; admin|utils|shells|misc) echo utilitaire;;
 x11|gnome|kde|xfce) echo bureau;; editors|text) echo texte;; science|math) echo science;;
 database) echo base_donnees;; *) echo inconnue;;
esac; }
su_cle(){ case "$1" in
 firefox*) echo firefox;; docker*) echo docker;; gnome-user-docs*) echo aide_gnome;;
 gnome-backgrounds*) echo fonds_ecran;; libreoffice-writer*) echo libreoffice_writer;;
 libreoffice-help*) echo aide_libreoffice;; linux-image*) echo linux_image;;
 grub*) echo grub;; intel-microcode|amd64-microcode) echo microcode;;
 firmware-*) echo firmware;; locales-all) echo locales_all;;
 gh) echo gh;;
 locales*) echo locales;;
 systemd*|libc6*|apt|dpkg|bash|coreutils|sudo|initramfs-tools*|xserver*|network-manager*|tzdata|ca-certificates|keyboard-configuration|console-setup*|ufw) echo essentiel;;
 *) case "$2" in required|important) echo essentiel;; *) echo inconnu;; esac;;
esac; }
AUD_LIST=$(dpkg --audit 2>/dev/null); MAN_LIST=$(apt-mark showmanual 2>/dev/null); AUTO_LIST=$(apt-mark showauto 2>/dev/null)
TOP=""; i=0
while IFS=$'\t' read -r sz p sec pri; do [ -z "$p" ] && continue; i=$((i+1)); sec=${sec##*/}
 c=$(pk "$p"); [ -z "$c" ] && c=$(secteur "$sec")
 if [ "$(tr_cle "c2.pkg.$p")" != "c2.pkg.$p" ]; then R=$(tr_cle "c2.pkg.$p"); elif [ -n "$(pk "$p")" ]; then R=$(tr_cle "d2.pkg.$c"); else R=$(tr_cle "d2.sec.$c" cat="$sec"); fi
 S=$(su_cle "$p" "$pri")
 if echo "$AUD_LIST" | grep -q "$p"; then K=c2.conduite.casse; elif echo "$MAN_LIST" | grep -qx "$p"; then K=c2.conduite.volontaire; elif echo "$AUTO_LIST" | grep -qx "$p"; then K=c2.conduite.auto; elif dpkg -s "$p" >/dev/null 2>&1; then K=c2.conduite.mal_installe; else K=c2.conduite.inconnu; fi
  CD=$(tr_cle $K | sed "s/NOM/$p/g")
  TOP="$TOP${NL}$(tr_cle d2.top.ligne i="$i" nom="$p" mo="$((sz/1024))" role="$R" peut="$(tr_cle "d2.su.$S")")${NL}   $CD${NL}"
done < <(dpkg-query -Wf '${Installed-Size}\t${Package}\t${Section}\t${Priority}\n' $MAN_LIST 2>/dev/null | sort -nr | head -12)
O=$(tr_cle d2.observations top="$TOP")
export X=$(tr_cle d2.x)
export NV=3
j "$(tr_cle d2.comp)" "$O" "$(tr_cle d2.r)" "$(tr_cle d2.cmd)"
