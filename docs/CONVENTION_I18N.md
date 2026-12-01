# Convention i18n de DMP

## Principe

Tout le texte de l'interface est dans `modules/i18n/langues/<langue>.json`, sous forme de **clés**.
Aucun texte n'est écrit en dur dans le HTML.
Chaque page HTML a la même structure : `<élément data-i18n="clé">`.

## Convention de nommage

`<page>.<élément>`

| Élément | Clé | Exemple |
|---|---|---|
| Titre de page | `<page>.titre` | `a1.titre` |
| Libellé « Comprendre » | `<page>.comprendre` | `a1.comprendre` |
| Contenu « Comprendre » | `<page>.comp` | `a1.comp` |
| Libellé « Ce qu'on voit » | `<page>.voit` | `a1.voit` |
| Contenu « Ce qu'on voit » | `<page>.obs` | `a1.obs` |
| Libellé « Ce que ça veut dire » | `<page>.veut` | `a1.veut` |
| Contenu « Ce que ça veut dire » | `<page>.res` | `a1.res` |
| Libellé « Infos techniques » | `<page>.infos` | `a1.infos` |
| Contenu « Infos techniques » | `<page>.tech` | `a1.tech` |
| Textes conditionnels | `<page>.<condition>.<champ>` | `a1.surcharge.titre` |
| Menu | `menu.<élément>` | `menu.demarrage` |
| Navigation | `nav.<élément>` | `nav.menu` |
| Boutons | `bouton.<élément>` | `bouton.imprimer` |
| Verdicts transverses | `verdict.<élément>` | `verdict.stop` |
| Structure de page | `page.<élément>` | `page.accueil`, `page.sec_a`, `page.nom.a1` |

## Structure HTML (identique pour toutes les pages)

```html
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="utf-8">
  <title data-i18n="a1.titre"></title>
  <script src="i18n.js"></script>
</head>
<body>
  <header><h1 data-i18n="page.titre.menu"></h1></header>
  <nav>
    <a href="menu.html" data-i18n="nav.menu"></a> |
    <a href="aide.html" data-i18n="nav.aide"></a>
  </nav>
  <div class="breadcrumb">
    <a href="menu.html" data-i18n="page.accueil"></a> ›
    <strong data-i18n="page.sec_a"></strong> ›
    <strong data-i18n="page.nom.a1"></strong>
  </div>
  <h1 data-i18n="a1.titre"></h1>

  <h2 data-i18n="a1.comprendre"></h2>
  <p data-i18n="a1.comp"></p>

  <h2 data-i18n="a1.voit"></h2>
  <p data-i18n="a1.obs"></p>

  <h2 data-i18n="a1.veut"></h2>
  <p data-i18n="a1.res"></p>

  <h2 data-i18n="a1.infos"></h2>
  <pre data-i18n="a1.tech"></pre>

  <div class="nav-section">
    <a href="menu.html" class="btn" data-i18n="page.retour"></a>
    <a href="a2.html" class="btn" data-i18n="page.suivant_a2"></a>
  </div>
  <script src="page-i18n.js"></script>
</body>
</html>

