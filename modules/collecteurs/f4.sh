#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'; export LC_ALL=C
. "$(dirname "$0")/../i18n/langues.sh"

DATA=$(DMP_LANG="${DMP_LANG:-fr}" python3 - <<'PY'
import os, re, gzip, json

lang = os.environ.get("DMP_LANG", "fr")
paths = ["/var/log/apt/history.log", "/var/log/apt/history.log.1.gz"]
blocks = []

for p in paths:
    if not os.path.isfile(p):
        continue
    try:
        if p.endswith(".gz"):
            with gzip.open(p, "rt", encoding="utf-8", errors="replace") as f:
                txt = f.read()
        else:
            with open(p, "r", encoding="utf-8", errors="replace") as f:
                txt = f.read()
    except Exception:
        continue
    for raw in txt.strip().split("\n\n"):
        if "Start-Date:" not in raw:
            continue
        info = {"date": "", "cmd": "", "Install": [], "Upgrade": [], "Remove": [], "Purge": []}
        for line in raw.splitlines():
            if line.startswith("Start-Date:"):
                info["date"] = line.split(":", 1)[1].strip()
            elif line.startswith("Commandline:"):
                info["cmd"] = line.split(":", 1)[1].strip()
            else:
                for act in ("Install", "Upgrade", "Remove", "Purge"):
                    if line.startswith(act + ":"):
                        items = re.sub(r"\([^)]*\)", "", line.split(":", 1)[1])
                        pkgs = []
                        for it in items.split(","):
                            name = it.strip().split(":")[0].strip()
                            if name and name not in pkgs:
                                pkgs.append(name)
                        info[act].extend(pkgs)
        if any(info[a] for a in ("Install", "Upgrade", "Remove", "Purge")):
            blocks.append(info)
    if len(blocks) >= 30:
        break

RENAME = [
    (r"^linux-image-", "noyau"),
    (r"^linux-headers-", "noyau"),
    (r"^(libc6|libc-bin|locales|systemd|udev|base-files)", "base"),
    (r"^dbus", "dbus"),
    (r"^(wpasupplicant|network-manager|iwlwifi|firmware-)", "reseau"),
    (r"^(pipewire|pulseaudio|alsa-|wireplumber)", "son"),
    (r"^(mesa-|xserver-xorg|wayland|nvidia-|libdrm)", "affichage"),
    (r"^(gnome-|plasma-|xfce4-|mate-|cinnamon-|gdm3|lightdm|sddm)", "bureau"),
    (r"^(firefox|chromium|thunderbird)", "internet"),
    (r"^libreoffice", "bureautique"),
    (r"^(cups|printer-driver|sane)", "imprimante"),
    (r"^(openssl|ca-certificates|gnupg|openssh|ufw|sudo)", "securite"),
    (r"^(apt|dpkg|synaptic|flatpak)", "gestion"),
]

def role_pkg(name):
    low = name.lower()
    for pat, tag in RENAME:
        if re.search(pat, low):
            return tag
    return ""

def fmt_date(d):
    m = re.match(r"(\d{4})-(\d{2})-(\d{2})\s+(\d{2}:\d{2})", d)
    if not m:
        return d
    y, mo, da, hm = m.groups()
    if lang == "en":
        return f"{y}-{mo}-{da} {hm}"
    sep = " à " if lang == "fr" else (" um " if lang == "de" else " a las ")
    return f"{da}/{mo}/{y}{sep}{hm}"

blocks.sort(key=lambda b: b["date"], reverse=True)

n_inst = sum(len(b["Install"]) for b in blocks)
n_rem = sum(len(b["Remove"]) + len(b["Purge"]) for b in blocks)
n_upg = sum(len(b["Upgrade"]) for b in blocks)
last_dt = fmt_date(blocks[0]["date"]) if blocks else ""

events = []
for b in blocks[:10]:
    dt = fmt_date(b["date"])
    auto = "unattended-upgrade" in b["cmd"]
    for act in ("Install", "Remove", "Purge", "Upgrade"):
        pkgs = b[act]
        if not pkgs:
            continue
        shown = [{"name": p, "role": role_pkg(p)} for p in pkgs[:4]]
        extra = len(pkgs) - 4
        events.append({"dt": dt, "act": act.lower(), "auto": auto, "shown": shown, "extra": extra})
        if len(events) >= 10:
            break
    if len(events) >= 10:
        break

print(json.dumps({
    "last": last_dt,
    "n_inst": n_inst,
    "n_rem": n_rem,
    "n_upg": n_upg,
    "events": events[:10]
}))
PY
)

LAST_DT=$(echo "$DATA" | jq -r '.last')
[ -z "$LAST_DT" ] && LAST_DT=$(tr_cle f4.inconnu)
N_INST=$(echo "$DATA" | jq -r '.n_inst')
N_REM=$(echo "$DATA" | jq -r '.n_rem')
N_UPG=$(echo "$DATA" | jq -r '.n_upg')

O="$(tr_cle f4.intro)${NL}${NL}"
O="$O$(tr_cle f4.observations last="$LAST_DT" inst="$N_INST" rem="$N_REM" upg="$N_UPG")${NL}${NL}"
O="$O$(tr_cle f4.aide_nouveau)"

CNT=$(echo "$DATA" | jq '.events | length')
if [ "${CNT:-0}" -gt 0 ]; then
  O="$O${NL}${NL}$(tr_cle f4.liste.titre)"
  i=0
  while [ "$i" -lt "$CNT" ]; do
    DT=$(echo "$DATA" | jq -r ".events[$i].dt")
    ACT=$(echo "$DATA" | jq -r ".events[$i].act")
    AUTO=$(echo "$DATA" | jq -r ".events[$i].auto")
    EXTRA=$(echo "$DATA" | jq -r ".events[$i].extra")
    SCNT=$(echo "$DATA" | jq ".events[$i].shown | length")
    SHOWN=""
    j=0
    while [ "$j" -lt "$SCNT" ]; do
      PN=$(echo "$DATA" | jq -r ".events[$i].shown[$j].name")
      PR=$(echo "$DATA" | jq -r ".events[$i].shown[$j].role")
      if [ -n "$PR" ]; then
        ITEM="$PN ($(tr_cle "f4.role.$PR"))"
      else
        ITEM="$PN"
      fi
      SHOWN="${SHOWN:+$SHOWN, }$ITEM"
      j=$((j + 1))
    done
    LBL=$(tr_cle "f4.act.$ACT")
    [ "$AUTO" = "true" ] && LBL="$LBL $(tr_cle f4.act.auto)"
    if [ "$EXTRA" -gt 0 ]; then
      PKG_TXT=$(tr_cle f4.pkgs.plus liste="$SHOWN" n="$EXTRA")
    else
      PKG_TXT="$SHOWN"
    fi
    O="$O${NL}   • $(tr_cle f4.ligne dt="$DT" act="$LBL" pkgs="$PKG_TXT")"
    i=$((i + 1))
  done
else
  O="$O${NL}${NL}$(tr_cle f4.vide)"
fi

export NV=3
export X=$(tr_cle f4.xu)
j "$(tr_cle f4.comp)" "$O" "$(tr_cle f4.res)" "$(tr_cle f4.cmd)"
