#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'; export LC_ALL=C
. "$(dirname "$0")/../i18n/langues.sh"

DATA=$(python3 - << 'PY'
import subprocess, json, glob

def run(cmd):
    try:
        return subprocess.run(cmd, capture_output=True, text=True, timeout=3).stdout.strip()
    except Exception:
        return ""

pw = run(["systemctl", "--user", "is-active", "pipewire.service"]) == "active"
pa = run(["systemctl", "--user", "is-active", "pulseaudio.service"]) == "active"
if not pw and not pa:
    info = run(["pactl", "info"])
    if "PipeWire" in info: pw = True
    elif "Server Name:" in info: pa = True

engine = "pipewire" if pw else ("pulseaudio" if pa else "none")

aplay = run(["aplay", "-l"])
cards = []
for l in aplay.splitlines():
    if l.startswith("card "):
        name = l.split(":", 1)[-1].strip()
        if name not in cards:
            cards.append(name[:45])

dpkg_l = run(["dpkg", "-l", "libspa-0.2-bluetooth", "pulseaudio-module-bluetooth", "ffmpeg", "gstreamer1.0-libav", "gstreamer1.0-plugins-ugly"])
inst = {l.split()[1].split(":")[0] for l in dpkg_l.splitlines() if l.startswith("ii ") and len(l.split()) > 1}

bt_hw = bool(glob.glob("/sys/class/bluetooth/*"))
bt_pkg = ("libspa-0.2-bluetooth" in inst) if engine == "pipewire" else ("pulseaudio-module-bluetooth" in inst)
bt_ok = 2 if not bt_hw else (1 if bt_pkg else 0)
codecs_ok = ("ffmpeg" in inst) or ("gstreamer1.0-libav" in inst)

print(json.dumps({
    "engine": engine,
    "cards": cards[:4],
    "card_cnt": len(cards),
    "bt_ok": bt_ok,
    "codecs_ok": codecs_ok
}))
PY
)

eval "$(python3 -c 'import json,sys,shlex
for k,v in json.loads(sys.argv[1]).items():
 v = ", ".join(v) if isinstance(v,list) else (1 if v is True else (0 if v is False else v))
 print(f"{k.upper()}={shlex.quote(str(v))}")' "$DATA")"

NV=0
{ [ "$BT_OK" -eq 0 ] || [ "$CODECS_OK" -eq 0 ]; } && NV=1
{ [ "$ENGINE" = "none" ] || [ "$CARD_CNT" -eq 0 ]; } && NV=2

O="$(tr_cle c8.intro)${NL}${NL}"
case "$ENGINE" in
  pipewire) O="$O$(tr_cle c8.eng.pw)${NL}${NL}";;
  pulseaudio) O="$O$(tr_cle c8.eng.pa)${NL}${NL}";;
  *) O="$O$(tr_cle c8.eng.none)${NL}${NL}";;
esac

if [ "$CARD_CNT" -gt 0 ]; then
  O="$O$(tr_cle c8.cards.ok n="$CARD_CNT" list="$CARDS")${NL}${NL}"
else
  O="$O$(tr_cle c8.cards.none)${NL}${NL}"
fi

if [ "$BT_OK" -eq 2 ]; then O="$O$(tr_cle c8.bt.absent)${NL}${NL}"; elif [ "$BT_OK" -eq 1 ]; then O="$O$(tr_cle c8.bt.ok)${NL}${NL}"; else O="$O$(tr_cle c8.bt.manque)${NL}${NL}"; fi
[ "$CODECS_OK" -eq 1 ] && O="$O$(tr_cle c8.codecs.ok)" || O="$O$(tr_cle c8.codecs.manque)"

case "$NV" in 2) R=$(tr_cle c8.verdict.2); X=$(tr_cle c8.xu.2);; 1) R=$(tr_cle c8.verdict.1); X=$(tr_cle c8.xu.1);; *) R=$(tr_cle c8.verdict.0); X=$(tr_cle c8.xu.0);; esac
export NV X
j "$(tr_cle c8.comp)" "$O" "$R" "$(tr_cle c8.cmd)"
