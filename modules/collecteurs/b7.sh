#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'; export LC_ALL=C
. "$(dirname "$0")/../i18n/langues.sh"
ME=$(id -un); MT=$(awk '/MemTotal/{print $2}' /proc/meminfo)
ALL=$(ps -e --no-headers | wc -l)
KT=$(ps -eo pid,ppid --no-headers | awk '$1==2||$2==2' | wc -l)
MINE=$(ps -u "$ME" --no-headers | wc -l); SYS=$((ALL-KT-MINE))
ZO=$(ps -eo stat --no-headers | grep -c '^Z')
SKIP=$(grep -l 'dmp\.service' /proc/[0-9]*/cgroup 2>/dev/null | cut -d/ -f3 | tr '\n' ' ')
DMPPID=$(grep -l 'dmp_simple\.py' /proc/[0-9]*/cmdline 2>/dev/null | cut -d/ -f3 | tr '\n' ' ')
OWPID=$(grep -l 'open_webui' /proc/[0-9]*/cmdline 2>/dev/null | cut -d/ -f3 | tr '\n' ' ')
UUPID=$(grep -l 'unattended-upgrade' /proc/[0-9]*/cmdline 2>/dev/null | cut -d/ -f3 | tr '\n' ' ')
AGG=$(ps -eo user:20,pid,ppid,pcpu,rss,stat,comm --no-headers | python3 -c '
import os, sys

skip = set(os.environ.get("SKIP", "").split())
dmp = set(os.environ.get("DMPPID", "").split())
ow = set(os.environ.get("OWPID", "").split())
uu = set(os.environ.get("UUPID", "").split())

def full_name(pid, comm):
    if pid in dmp: return "DMP (serveur)"
    if pid in ow: return "Open WebUI"
    if pid in uu: return "Mises à jour automatiques"
    if len(comm) < 15: return comm
    known = {
        "Isolated Web Co": "Isolated Web Content",
        "Privileged Cont": "Privileged Content",
    }
    if comm in known: return known[comm]
    try:
        with open(f"/proc/{pid}/cmdline", "rb") as f:
            args = [a.decode("utf-8", "ignore") for a in f.read().split(b"\0") if a]
        if args:
            exe = os.path.basename(args[0])
            if exe in ("python3", "python", "node", "bash", "sh", "gjs", "gjs-console") and len(args) > 1 and not args[1].startswith("-"):
                script = os.path.basename(args[1])
                if len(script) > len(comm): return script
            if len(exe) >= len(comm) and not exe.startswith("-"):
                return exe
    except Exception:
        pass
    return comm

agg = {}
for line in sys.stdin:
    parts = line.split(None, 6)
    if len(parts) < 7: continue
    u, pid, pp, cpu, rss, stat, comm = parts
    comm = comm.strip()
    if pid == "2" or pp == "2" or comm in ("ps", "python3") and pid == str(os.getpid()): continue
    if pid in skip: continue
    c = full_name(pid, comm)
    if c not in agg:
        agg[c] = [0, 0.0, 0, u]
    agg[c][0] += 1
    agg[c][1] += float(cpu)
    agg[c][2] += int(rss)
    agg[c][3] = u

for c, (cnt, cp, mem, u) in agg.items():
    print(f"{c}|{cnt}|{cp:.1f}|{mem}|{u}")
' SKIP="$SKIP" DMPPID="$DMPPID" OWPID="$OWPID" UUPID="$UUPID")
NP=$(echo "$AGG" | grep -c .)
hz=$(getconf CLK_TCK)
snap(){ awk '{print $1, $14+$15, $2}' /proc/[0-9]*/stat 2>/dev/null; }
snap > /tmp/b7_t1
sleep 1
snap > /tmp/b7_t2
TOT=$(awk '/^cpu /{s=0;for(i=2;i<=8;i++)s+=$i;print s}' /proc/stat)
join <(sort /tmp/b7_t1) <(sort /tmp/b7_t2) | awk -v hz=$hz '{d=$4-$2; if(d>0) printf "%.1f %s\n", d*100/hz/4, $5}' | sort -nr | head -5 | tr -d '()' > /tmp/b7_cpunow
TOP=$(echo "$AGG" | sort -t'|' -k4 -nr | head -20)
desc(){ case "$1" in
 systemd) tr_cle b7.desc.systemd;;
 systemd-*|dbus-daemon|dbus-broker*) tr_cle b7.desc.systemd_interne;;
 NetworkManager|wpa_supplicant) tr_cle b7.desc.reseau;;
 sshd|ssh) tr_cle b7.desc.ssh;;
 cron|cron.service) tr_cle b7.desc.cron;;
 Xorg|Xwayland|gnome-shell|plasmashell|kwin*|xfwm4|xfdesktop|mutter) tr_cle b7.desc.bureau;;
 gdm*|lightdm|sddm) tr_cle b7.desc.connexion;;
 firefox*|chrome*|chromium*|brave*) tr_cle b7.desc.navigateur;;
 "Web Content"|WebExtensions|"Isolated Web Co"*|"Privileged Cont"*|RDD*|"Socket Process") tr_cle b7.desc.onglets;;
 thunderbird*) tr_cle b7.desc.messagerie;;
 soffice*|libreoffice*) tr_cle b7.desc.bureautique;;
 vlc|mpv|totem) tr_cle b7.desc.video;;
 pipewire*|wireplumber|pulseaudio) tr_cle b7.desc.son;;
 open_webui*|Open\ WebUI) tr_cle b7.desc.ia_web;;
 python*|node|java) tr_cle b7.desc.script;;
 bash|sh|zsh|dash|fish) tr_cle b7.desc.terminal;;
 cupsd|cups-browsed) tr_cle b7.desc.impression;;
 bluetoothd) tr_cle b7.desc.bluetooth;;
 avahi-daemon) tr_cle b7.desc.decouverte;;
 rsyslogd) tr_cle b7.desc.journal;;
 polkitd|udisksd|upowerd|accounts-daemon|colord) tr_cle b7.desc.systeme_divers;;
 gvfs*|tracker*|localsearch*) tr_cle b7.desc.fichiers;;
 code|codium) tr_cle b7.desc.editeur;;
 claude*) tr_cle b7.desc.claude;;
 gnome-software*) tr_cle b7.desc.boutique;;
 mutter*) tr_cle b7.desc.fenetres;;
 xdg-desktop-por*) tr_cle b7.desc.portail;;
 evolution-alarm*) tr_cle b7.desc.rappels;;
 evolution-sourc*) tr_cle b7.desc.comptes;;
 gjs*) tr_cle b7.desc.moteur_gnome;;
 gnome-terminal*) tr_cle b7.desc.terminal_gnome;;
 gsd-*) tr_cle b7.desc.reglages_gnome;;
 *) if [ "$2" = root ]; then tr_cle b7.desc.root_autre; else tr_cle b7.desc.utilisateur_autre; fi;;
esac; }
LIST=""; i=0
while IFS='|' read -r c n cp m u; do [ -z "$c" ] && continue; i=$((i+1))
 MEM=$(format_nombre "$(awk -v k=$m -v g="$(tr_cle b7.unite.go)" -v mb="$(tr_cle b7.unite.mo)" 'BEGIN{if(k>=1048576)printf "%.1f %s",k/1048576,g;else printf "%d %s",k/1024,mb}')")
 PC=$(format_nombre "$(awk -v k=$m -v t=$MT 'BEGIN{printf "%.1f",k*100/t}')")
 PL=""; [ "$n" -gt 1 ] && PL=$(tr_cle b7.item.pluriel n="$n")
 LIST="$LIST${NL}$(tr_cle b7.item i="$i" nom="$c" mem="$MEM" pc="$PC" cpu="$cp" n="$n" u="$u" role="$(desc "$c" "$u")" pourquoi_pluriel="$PL")${NL}"
done <<< "$TOP"
if ! echo "$TOP" | grep -q "^Mises à jour automatiques|" && echo "$AGG" | grep -q "^Mises à jour automatiques|"; then LIST="$LIST${NL}   • $(tr_cle b7.updates)"; fi
if ! echo "$TOP" | grep -q "^DMP (serveur)|" && echo "$AGG" | grep -q "^DMP (serveur)|"; then LIST="$LIST${NL}   • $(tr_cle b7.dmp_lui_meme)"; fi
TC=$(awk '{printf "   • %s : %s %%\n",$2,$1}' /tmp/b7_cpunow)
[ -z "$TC" ] && TC=$(tr_cle b7.tc.aucun)
TM=$(echo "$TOP" | head -1 | cut -d'|' -f4); TMP=$(awk -v k=${TM:-0} -v t=$MT 'BEGIN{printf "%d",k*100/t}'); TCP=$(echo "$AGG" | sort -t'|' -k3 -nr | head -1 | cut -d'|' -f3); TCP=${TCP%.*}
NCORES=$(nproc 2>/dev/null || echo 2); LOAD1=$(awk '{printf "%d", $1*100/'$NCORES'}' /proc/loadavg 2>/dev/null || echo 0)
if [ "$TMP" -ge 40 ]; then RL=mem
elif [ "${TCP:-0}" -ge 80 ] && [ "${LOAD1:-0}" -ge 70 ]; then RL=cpu
elif [ "$ZO" -gt 5 ]; then RL=zomb
else RL=ok; fi
O=$(tr_cle b7.intro all="$ALL" kt="$KT" mine="$MINE" me="$ME" sys="$SYS" np="$NP" zo="$ZO" tc="$TC" liste="$LIST")
case $RL in
 mem) R=$(tr_cle b7.verdict.mem); X=$(tr_cle b7.xu.mem);;
 cpu) R=$(tr_cle b7.verdict.cpu); X=$(tr_cle b7.xu.cpu);;
 zomb) R=$(tr_cle b7.verdict.zomb); X=$(tr_cle b7.xu.zomb);;
 *) R=$(tr_cle b7.verdict.ok); X=$(tr_cle b7.xu.ok);;
esac
case "$RL" in mem) NV=2;; cpu|zomb) NV=1;; *) NV=0;; esac
export NV X
j "$(tr_cle b7.comp)" "$O" "$R" "$(tr_cle b7.cmd)"
