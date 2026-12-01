// DMP : sélection de langue et chargement du dictionnaire.
// Copyright (C) 2026 Thierry CHEVASSUS — GPL-3.0-or-later — voir LICENSE
// Ce fichier ne traduit plus : il charge le JSON et laisse page-i18n.js faire le travail.
(function () {
  function pick() {
    var p = new URLSearchParams(location.search).get('lang');
    var s = null;
    try { s = localStorage.getItem('dmp_lang'); } catch (e) {}
    return p || s || (navigator.language || 'fr').slice(0, 2);
  }
  var LANG = pick();
  try { localStorage.setItem('dmp_lang', LANG); } catch (e) {}
  window.DMP_LANG = LANG;
  document.documentElement.lang = LANG;

  var langues = [];
  var dict = {};
  function charger() {
    return Promise.all([
      fetch('/langues.json').then(function (r) { return r.json(); }).then(function (j) { langues = j.langues.map(function (l) { return l.code; }); }).catch(function () {}),
      fetch('/i18n/' + LANG + '.json').then(function (r) { return r.json(); }).then(function (d) { dict = d; }).catch(function () {})
    ]).then(function () {
      if (langues.length && langues.indexOf(LANG) < 0) {
        LANG = 'fr';
        window.DMP_LANG = 'fr';
        document.documentElement.lang = 'fr';
        return fetch('/i18n/fr.json').then(function (r) { return r.json(); }).then(function (d) { dict = d; });
      }
    });
  }

  window.DMP_I18N = dict;
  window.DMP_LANGUES = langues;

  window.DMP_PRET = charger().then(function () {
    window.DMP_I18N = dict;
    window.DMP_LANGUES = langues;
    document.dispatchEvent(new Event('dmp-i18n-prete'));
  });
})();
