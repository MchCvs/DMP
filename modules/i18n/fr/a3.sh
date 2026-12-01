# Textes français du collecteur a3. Ne modifier que le texte.
T_COMP="$(tr_cle a3.comprendre)"
T_CMD="lsblk, df -h"
T_K() {
case $KT in
usb) K="$(tr_cle a3.type.usb)";;
ssd) K="$(tr_cle a3.type.ssd)";;
*) K="$(tr_cle a3.type.mecanique)";;
esac
}
T_PART() { PT="$PT${NL}   • $(tr_cle a3.partition pn="$pn" ps="$ps" pf="$pf" pm="$pm" u="$u")"; }
T_DISK() { D="$D${NL}${NL}$(tr_cle a3.disque n="$N" nom="$n" modele="${m:-modèle inconnu}")${NL}   • $(tr_cle a3.capacite g="$G")${NL}   • $(tr_cle a3.type_disque k="$K")$PT"; }
T_O() {
case $SL in
3) SU="$(tr_cle a3.capacite.3)";;
2) SU="$(tr_cle a3.capacite.2)";;
*) SU="$(tr_cle a3.capacite.0)";;
esac
O="$(tr_cle a3.observations n="$N" d="$D" s="$(fmt_taille "$S")" p="$P" u="$(fmt_taille "$U")" a="$(fmt_taille "$A")")"
R="$(tr_cle a3.verdict.0)"; [ $NP -ge 75 ] && R="$(tr_cle a3.verdict.1)"; [ $NP -ge 90 ] && R="$(tr_cle a3.verdict.2)"
}
