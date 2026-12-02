# Contribuer à DMP

Merci de vouloir améliorer **Debian Maintenance Professionnel** !

## Philosophie du projet

Toute contribution doit respecter les principes fondamentaux de DMP :

1. **Clarté pédagogique :** chaque page suit le cycle **Observation → Compréhension → Explication → Décision de l'utilisateur**, avec un vocabulaire accessible aux débutants.
2. **Sécurité et lecture seule :** l'interface web (`http://127.0.0`) ne modifie jamais le système. Toute action système en mode terminal doit demander une confirmation explicite (`N` par défaut).
3. **Zéro dépendance externe lourde :** les collecteurs reposent sur Bash et les outils standards Debian, le serveur sur Python 3 standard.

## Comment commencer

1. **Fork** le dépôt sur GitHub (`MchCvs/DMP`).
2. **Clone** ta copie :
   ```bash
   git clone https://github.com/<ton-compte>/DMP.git
   cd DMP
   ```
3. **Branche** : `git checkout -b fix/nom-du-correctif` ou `git checkout -b feat/nouvelle-fonction`
4. **Commits** : messages clairs et concis.
5. **Push** et **Pull Request** vers `main`.

## Avant de soumettre une Pull Request

Lance les contrôles automatiques depuis la racine du dépôt :

```bash
# 1. Vérifier la parité des traductions (fr, en, de)
(cd modules/i18n/langues && python3 ../../../check_i18n.py)

# 2. Lancer les tests d'intégration (serveur DMP démarré)
bash test-integration.sh
```

- Teste sur Debian 12 ou 13.
- Vérifie `lintian` si tu touches au paquet Debian : `lintian ../dmp_*.changes`.
- Ne committe pas de fichiers générés (`*.pyc`, `debian/dmp/`, archives temporaires).

## Pistes de contribution

- **Traduction (`modules/i18n/langues/`) :** ajouter une nouvelle langue (espagnol, italien, portugais…) en copiant `en.json` puis en validant avec `check_i18n.py`.
- **Collecteurs (`modules/collecteurs/`) :** enrichir la détection matérielle, réseau ou sécurité.
- **Interface web (`web/html/`) :** améliorer l'accessibilité, le contraste ou la lisibilité.
- **Tests (`tests/`) :** ajouter des scénarios de non-régression.

## Questions et idées

Ouvre une **Issue** ou participe aux **Discussions** sur GitHub. Merci pour ton aide !
