# Verdicts ⛔ / 🟠 (B8 services lents, C2 paquets lourds) : tous les textes viennent des JSON (clés verdict.*)
V_STOP="$(tr_cle verdict.stop)"
V_JUDGE="$(tr_cle verdict.judge)"
V_LEG="$(tr_cle verdict.leg)"
V_FW="$(tr_cle verdict.fw)"
vsvc() { case "$1" in
  NetworkManager-wait-online*|plymouth*|apt*|udisks2*|fwupd*|ModemManager*|cups*|bluetooth*|systemd-udev-settle*) echo judge;;
  *) echo stop;; esac; }
V_PKG_JUDGE="$(tr_cle verdict.pkg_judge)"
vpkg() { case "$1" in
  linux-image*|linux-base*|libc6*|libc-bin|systemd*|libsystemd*|udev|dpkg|apt|apt-*|bash|coreutils|util-linux|grub*|initramfs-tools*|libssl*|openssl|libgl*|libegl*|libllvm*|mesa-*|libdrm*|xserver-xorg*|xorg*|libx11*|libgtk*|libqt*|libpython3*|python3|python3.*|perl|perl-base|perl-modules*|libstdc++*|libgcc*|network-manager|networkmanager*|gnome-shell*|plasma-desktop*|kde-plasma*) echo stop;;
  code|code-*|claude-desktop|balena-etcher|firefox|firefox-*|chromium|chromium-*|brave-browser*|thunderbird|thunderbird-*|locales-all|gimp|gimp-*|vlc|gh|fonts-*|libreoffice-writer|libreoffice-calc|libreoffice-impress|libreoffice-help-*) echo user;;
  *) echo judge;; esac; }
vline() { local k; if [ "$1" = svc ]; then k=$(vsvc "$2"); else k=$(vpkg "$2"); fi
  if [ "$k" = stop ]; then echo "$V_STOP"; elif [ "$k" = user ]; then echo ""; elif [ "$1" = pkg ]; then echo "$V_PKG_JUDGE"; else echo "$V_JUDGE"; fi; }
# Rôle d'un paquet : la description Debian est en anglais ; la traduction vient de verdict.role.<nom> (clé unique par paquet)
vrole() {
  local p="$1" s="$2" r=""
  case "$p" in
    gnome-software) r=verdict.role.gnome_software;;
    mutter*) r=verdict.role.mutter;;
    xdg-desktop-portal*) r=verdict.role.xdg_desktop_portal;;
    evolution-alarm*) r=verdict.role.evolution_alarm;;
    evolution-source*) r=verdict.role.evolution_source;;
    *Utility*|*utility*) r=verdict.role.utility_utility;;
    containerd|containerd.io|runc) r=verdict.role.containerd_containerd_io_runc;;
    code|code-*) r=verdict.role.code;;
    linux-image*) r=verdict.role.linux_image;;
    linux-headers*|linux-kbuild*|linux-compiler*) r=verdict.role.linux_headers_linux_kbuild_linux_compiler;;
    libreoffice*) r=verdict.role.libreoffice;;
    firefox*|chromium*) r=verdict.role.firefox_chromium;;
    thunderbird*) r=verdict.role.thunderbird;;
    firmware-*) r=verdict.role.firmware;;
    libllvm*) r=verdict.role.libllvm;;
    gimp*) r=verdict.role.gimp;;
    libc6*|libc-bin) r=verdict.role.libc6_libc_bin;;
    python3*|libpython3*) r=verdict.role.python3_libpython3;;
    mesa*|libgl*|libegl*|libdrm*) r=verdict.role.mesa_libgl_libegl_libdrm;;
    fonts-*) r=verdict.role.fonts;;
    locales*) r=verdict.role.locales;;
    libgtk*|libqt*) r=verdict.role.libgtk_libqt;;
    systemd*|libsystemd*) r=verdict.role.systemd_libsystemd;;
    gnome*|kde*|plasma*) r=verdict.role.bureau;;
    nvidia*) r=verdict.role.nvidia;;
    qemu*|virtualbox*) r=verdict.role.vm;;
  esac
  if [ -n "$r" ]; then tr_cle "$r"; else tr_cle verdict.anglais s="$s"; fi
}
# Conclusion de B8 : texte selon la durée totale (TT) et l'étape la plus longue (BIGC), tout dans les JSON
vx() {
  local N
  case "$BIGC" in fw) N=$(tr_cle verdict.vx.n_fw);; loader) N=$(tr_cle verdict.vx.n_loader);; kernel) N=$(tr_cle verdict.vx.n_kernel);; *) N=$(tr_cle verdict.vx.n_svc);; esac
  if [ "$TT" -lt 30 ]; then X=$(tr_cle verdict.vx.rapide n="$N"); return; fi
  if [ "$TT" -lt 60 ]; then X=$(tr_cle verdict.vx.correct n="$N"); else X=$(tr_cle verdict.vx.lent n="$N"); fi
  case "$BIGC" in
    fw) X="$X $(tr_cle verdict.vx.add_fw)";;
    loader) X="$X $(tr_cle verdict.vx.add_loader)";;
    svc) X="$X $(tr_cle verdict.vx.add_svc)";;
  esac
}
