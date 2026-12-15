#!/bin/bash
export LC_ALL=C
python3 - "${DMP_LANG:-fr}" <<'PY'
import json, re, subprocess, sys
lang = sys.argv[1] if sys.argv[1] in ("fr","en","de","es") else "fr"
def run(c):
    try: return subprocess.check_output(c, stderr=subprocess.DEVNULL, text=True, timeout=4)
    except Exception: return ""
out = (run(["systemd-analyze"]) or "").splitlines()[0] if run(["systemd-analyze"]) else ""
def sec(t):
    return sum(float(v)*(60 if u=="min" else 1e-3 if u=="ms" else 1e-6 if u=="us" else 1) for v,u in re.findall(r'([\d.]+)(min|ms|us|s)',t))
mt = re.search(r'=\s*(.+)$', out); tot = round(sec(mt.group(1)), 1) if mt else 0.0
mu = re.search(r'([\d.]+(?:min|ms|s))\s*\(userspace\)', out); usr = round(sec(mu.group(1)), 1) if mu else 0.0
st = round(max(0.0, tot - usr), 1)
TXT = {
  "fr": (f"Votre ordinateur a mis {tot} s à s'allumer complètement.\n\n1. L'allumage de la machine ({st} s) : l'ordinateur vérifie ses composants (écran, clavier, disque) et démarre Debian. On ne peut pas agir sur cette étape, elle dépend de votre matériel.\n\n2. La préparation de votre bureau ({usr} s) : Debian lance vos outils (Wi-Fi, son, impression...) avant d'afficher votre écran. C'est uniquement sur cette partie que nous pouvons agir ensemble.", "Sans risque", "Selon vos besoins"),
  "en": (f"Your computer took {tot} s to fully turn on.\n\n1. Machine wake-up ({st} s): the computer checks its hardware (screen, keyboard, disk) and starts Debian. We cannot change this step, as it depends on your hardware.\n\n2. Desktop preparation ({usr} s): Debian launches your tools (Wi-Fi, sound, printing...) before showing your screen. This is the only part we can optimize together.", "Safe", "If needed"),
  "de": (f"Ihr Computer benötigte {tot} s zum vollständigen Einschalten.\n\n1. Einschalten der Hardware ({st} s): Der PC prüft seine Bauteile (Bildschirm, Tastatur, Festplatte) und startet Debian. Dieser Teil hängt nur von Ihrer Hardware ab.\n\n2. Vorbereitung Ihres Desktops ({usr} s): Debian lädt Ihre Werkzeuge (WLAN, Ton, Drucken...), bevor Ihr Bildschirm erscheint. Nur diesen Teil können wir gemeinsam optimieren.", "Risikofrei", "Bei Bedarf"),
  "es": (f"Su ordenador tardó {tot} s en encenderse por completo.\n\n1. Encendido del equipo ({st} s): el ordenador comprueba sus componentes (pantalla, teclado, disco) e inicia Debian. No podemos modificar este paso, depende de su hardware.\n\n2. Preparación de su escritorio ({usr} s): Debian inicia sus herramientas (Wi-Fi, sonido, impresión...) antes de mostrar la pantalla. Solo podemos actuar sobre esta segunda parte.", "Sin riesgo", "Según necesidad")
}
CAT = {
  "NetworkManager-wait-online.service": ("sur", {"fr": "Fait attendre l'affichage du bureau pour vérifier la connexion Internet. Désactivable sans risque sur un ordinateur classique.", "en": "Delays desktop display waiting for Internet check. Safe to disable on a standard computer.", "de": "Verzögert den Desktop-Start durch Internetprüfung. Auf normalen PCs risikofrei deaktivierbar.", "es": "Retrasa el escritorio esperando comprobar Internet. Seguro desactivar en un equipo normal."}),
  "bluetooth.service": ("prudence", {"fr": "Gestion du Bluetooth : laissez activé si vous utilisez des appareils sans fil (souris, casque, enceinte). Désactivez uniquement si vous n'avez aucun appareil Bluetooth.", "en": "Bluetooth support: keep enabled if you use wireless devices (mouse, headset, speaker). Disable only if you have no Bluetooth devices.", "de": "Bluetooth-Verwaltung: Aktiv lassen, wenn Sie drahtlose Geräte (Maus, Kopfhörer) nutzen. Nur ohne Bluetooth-Geräte deaktivieren.", "es": "Gestión de Bluetooth: déjelo activo si usa dispositivos inalámbricos (ratón, auriculares). Desactívelo solo si no tiene ninguno."}),
  "cups.service": ("prudence", {"fr": "Gestion de l'impression : laissez activé si vous possédez une imprimante (même si vous n'imprimez pas tout de suite). Désactivez uniquement si vous n'avez aucune imprimante sur cet ordinateur.", "en": "Printing support: keep enabled if you own a printer (even if you are not printing right away). Disable only if you have no printer on this computer.", "de": "Druckverwaltung: Aktiv lassen, wenn Sie einen Drucker besitzen (auch wenn Sie nicht sofort drucken). Nur ohne Drucker deaktivieren.", "es": "Gestión de impresión: déjelo activo si tiene una impresora (aunque no imprima ahora mismo). Desactívelo solo si no tiene ninguna impresora."}),
  "ModemManager.service": ("sur", {"fr": "Recherche une clé ou carte SIM mobile 4G/5G au démarrage. Désactivable sans risque si vous utilisez le Wi-Fi ou un câble réseau.", "en": "Scans for mobile 4G/5G SIM modems at startup. Safe to disable if you use Wi-Fi or an Ethernet cable.", "de": "Sucht beim Start nach mobilen 4G/5G-Modems. Risikofrei deaktivierbar bei WLAN oder Netzwerkkabel.", "es": "Busca módems móviles 4G/5G al iniciar. Seguro desactivar si usa Wi-Fi o cable de red."}),
  "avahi-daemon.service": ("prudence", {"fr": "Détection automatique sur le réseau local : laissez activé si vous partagez des fichiers ou une imprimante Wi-Fi à la maison. Désactivez uniquement si votre PC fonctionne seul.", "en": "Local network discovery: keep enabled if you share files or a Wi-Fi printer at home. Disable only if your PC works standalone.", "de": "Lokale Netzwerkerkennung: Aktiv lassen, wenn Sie Dateien oder WLAN-Drucker teilen. Nur für Einzelplatz-PCs deaktivieren.", "es": "Detección en red local: déjelo activo si comparte archivos o impresora Wi-Fi. Desactívelo solo si su equipo funciona aislado."})
}
temps = dict(reversed(l.strip().split(None, 1)) for l in run(["systemd-analyze", "blame", "--no-pager"]).splitlines() if len(l.strip().split(None, 1)) == 2)
pistes = []
for svc, (r, d) in CAT.items():
    st_out = run(["systemctl", "is-enabled", svc]).strip()
    if (st_out == "enabled" and svc in temps and sec(temps[svc]) > 0) or st_out == "disabled":
        b = TXT[lang][1] if r == "sur" else TXT[lang][2]
        t_str = f" ({temps[svc]})" if svc in temps else ""
        pistes.append({"id": svc, "risque": r, "actif": st_out == "enabled", "titre": f"{svc}{t_str} — {b}", "explication": d[lang]})
print(json.dumps({"resume": TXT[lang][0], "pistes": pistes}, ensure_ascii=False))
PY
