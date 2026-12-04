# Changelog DMP

Toutes les évolutions importantes de Debian Maintenance Professional.

---

## Version 1.12.0 - 4 décembre 2026

- **8 nouveaux diagnostics pédagogiques (Section C — C5 à C12) en 4 langues (FR / EN / DE / ES) :**
  - **C5 Catalogues logiciels (APT)** : cohérence des branches Debian, modernisation `.list` → `.sources`, clés GPG et espace `/boot`.
  - **C6 Pilotes & Micro-logiciels** : matériel sans pilote (`lspci -k`), firmwares manquants (GPU, Wi-Fi, Bluetooth, audio), `non-free-firmware` et `dkms`.
  - **C7 Droits & Accès matériel** : privilèges `sudo`, groupes USB/série (`dialout`, `plugdev`), imprimantes/scanners et virtualisation.
  - **C8 Son & Multimédia** : moteur audio PipeWire/PulseAudio, sorties son, Bluetooth audio et codecs FFmpeg/GStreamer.
  - **C9 Applications Universelles** : Flatpak, catalogue Flathub et bibliothèque FUSE (`libfuse2t64`) pour AppImage.
  - **C10 Heure, Langue & Clavier** : synchronisation NTP, compatibilité horloge dual-boot Windows (UTC/locale), locale UTF-8 et disposition clavier.
  - **C11 Énergie & Température** : capteurs thermiques CPU, profils d'énergie (`power-profiles-daemon` / `tlp`) et gouverneur de fréquence.
  - **C12 Affichage & Écrans** : résolutions actives, détection fréquence bridée à 60 Hz et zoom du bureau.

## Version 1.11.0 - 4 décembre 2026

- Internationalisation : ajout complet de l'espagnol (ES) comme 4e langue officielle dans l'interface web, les collecteurs et le sélecteur de langue (FR / EN / DE / ES)

## Version 1.10.0 - 3 décembre 2026

- Diagnostic système et sécurité : détection en lecture seule des dépôts tiers à risque (FrankenDebian) dans C1, carnet de santé du démarrage dans B8 (`journalctl -p 3 -b`) et analyse de l'origine des paquets hors catalogue dans C2
- Aide matérielle anti-galère : détection des firmwares réseau et graphiques manquants (A4, A5), mode d'affichage Wayland/X11 et accélération matérielle (`llvmpipe`), vérification des droits `sudo` (C4) et conseil ZRAM sur les machines ayant ≤ 8 Go de mémoire (A2)
- Confidentialité et ergonomie : mode anonymisation dans E4 Rapport (copie presse-papiers et export PDF), bouton manuel de vérification des mises à jour dans Aide et accélération globale des collecteurs (cache mémoire i18n et listes APT/dpkg)

## Version 1.9.0 - 2 décembre 2026

- Sécurité (B9) : détection dynamique du Secure Boot et d'IOMMU, dédoublonnage des ports en écoute
- Diagnostic et lisibilité : noms complets des processus (B7), description de `gh` (D2), suppression du doublon constructeur (C4), filtrage des avertissements sur les applications utilisateur (C2)
- Cohérence et typographie française : alignement des 22 sujets, titres, fils d'Ariane, virgules décimales, dates au format français et espaces avant les unités

## Version 1.8.4 - 25 octobre 2026

- Paquet Debian : le service n'est plus activé pour tous les utilisateurs (il démarrait aussi à l'écran de connexion et occupait le port 8765) ; chacun l'active avec `systemctl --user enable --now dmp.service`
- Paquet Debian : délai de 3 s entre deux tentatives de démarrage

## Version 1.8.3 - 24 octobre 2026

- Paquet Debian `dmp` (lanceur, service utilisateur, icône et entrée de menu)
- Score fondé sur des niveaux explicites déclarés par chaque collecteur
- Sécurité : validation des noms de collecteurs et des chemins web, échappement du rapport HTML, plus de `eval` sur `lsblk`
- Données utilisateur dans les dossiers XDG, benchmark disque réduit à 64 Mo
- Confirmations avant les actions de maintenance, tests des collecteurs

## Version 1.8.2 - 17 octobre 2026

- Passage à la licence GPL-3.0-or-later

## Version 1.8.1 - 17 octobre 2026

- Délai des collecteurs porté à 90 s (machines lentes)

## Version 1.7.0 - 15 juillet 2026

### Ajouts
- Installateur système
- Désinstallateur propre
- Gestionnaire de plugins
- Contrôle qualité automatique
- Support multilingue
- Sélection de langue au démarrage

### Corrections
- Correction des fichiers manquants dans l'installation
- Validation complète du paquet

---

## Version 1.5.0 - 15 juillet 2026

### Internationalisation
- Ajout d'un système de langues séparées
- Ajout des fichiers de traduction fr.lang et en.lang
- Chargement dynamique des textes d'interface

### Assistant de langue
- Ajout du choix de langue au premier lancement
- Enregistrement automatique de la préférence utilisateur
- Chargement automatique de la langue configurée

### Interface
- Nouveau menu aligné
- Amélioration de la lisibilité générale
- Séparation complète entre code et traductions

### Préparation communauté
- Architecture prête pour l'ajout de nouvelles langues
- Traductions pouvant être proposées par les utilisateurs

### Maintenance
- Séparation du code et des traductions
- Gestion centralisée des textes d'interface
- Structure préparée pour les futures extensions
# Version 1.4.0 - 2026-07-14

## Nouvelles fonctionnalités

- Ajout de l'identité du projet
- Ajout des informations auteur et origine
- Ajout de la commande :
  - `dmp --version`
  - `dmp -v`
- Installation possible comme commande système Linux
- Amélioration du menu principal
- Ajout des rapports HTML
- Ajout de l'historique machine
- Ajout des graphiques d'évolution

## Améliorations

- Organisation modulaire des scripts
- Centralisation de la configuration
- Amélioration de la présentation utilisateur

---

# Version 1.3.0

- Ajout du tableau de bord HTML
- Ajout du suivi historique
- Ajout des fonctions d'optimisation

---

# Versions précédentes

Développement initial de DMP :
- diagnostics système ;
- maintenance Debian ;
- contrôle SSD SMART ;
- nettoyage système.
