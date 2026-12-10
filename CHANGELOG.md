# Journal des modifications — DMP (Debian Maintenance Professionnel)

## — 2026-12-10
### Corrigé
- **Sauvegardes (`F2`) :** prise en compte de l'historique local de Pika Backup (Flatpak et natif) lorsque le disque ou la clé USB externe est débranché, synchronisation de la date affichée avec le calcul du nombre de jours et mise à jour du libellé dans les **4 langues** (`FR`, `EN`, `DE`, `ES`).

## — 2026-12-09
### Ajouté
- **Entretien système enrichi (`C3`) :** mesure de l'espace occupé par les journaux `systemd` (`journalctl --disk-usage` avec calcul de l'excédent récupérable au-delà de 100 Mo) et des composants Flatpak inutilisés (`flatpak uninstall --unused`), avec explications claires pour débutants dans les **4 langues** (`FR`, `EN`, `DE`, `ES`).
- **Diagnostics débutants Debian 13 (`A4` & `B4`) :** détection d'une interface réseau bloquée en mode « non géré » par NetworkManager (`/etc/network/interfaces`) dans `A4` et surveillance de l'espace du dossier temporaire `/tmp` en mémoire vive (`tmpfs`) dans `B4`.
- **Tests d'intégration (`test-integration.sh`) :** ajout d'un test automatique aller-retour `POST` + `GET` sur `/api/storage`, ainsi que le contrôle de `D4` et de la langue espagnole (`es`).

### Corrigé
- **Persistance SQLite (`/api/storage`) :** correction des imports `json` et `time` dans `web/server/dmp_simple.py` qui empêchaient l'enregistrement et la relecture des mesures (`dmp-hist`) et points de contrôle (`dmp-ctrl`).
- **Fusion & anti-cache :** fusion côté serveur des mesures `dmp-hist` lors d'un `POST` et ajout de `Cache-Control: no-store` sur `/api/storage`.
- **Ergonomie des commandes (`page-i18n.js` & `C3`) :** prise en charge des commandes contenant `$(...)` dans les boîtes copiables et suppression des doublons `Ctrl+Alt+T`.
- **Historique (`F3-F4` & `F4`) :** sécurisation du bouton d'enregistrement manuel et prise en compte de `apt install` / `apt remove` (en plus de `apt-get`).

## — 2026-12-05
### Corrigé
- **Empaquetage `.deb` :** inclusion complète du serveur web embarqué `dmp_simple.py` et garde-fou anti-fichier-vide dans les tests.

## — 2026-12-05
### Ajouté
- **Nouvelle page D4 Mise à niveau Debian :** assistant en 5 points (espace disque `/` et `/boot`, mises à jour, paquets bloqués, dépôts tiers, sauvegarde récente) traduit en 4 langues.
- **Cohérence matérielle Bluetooth (C8) :** détection physique de la puce Bluetooth (`/sys/class/bluetooth/*`).
