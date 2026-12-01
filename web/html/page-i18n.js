// DMP : traduction de tous les éléments [data-i18n].
// Copyright (C) 2026 Thierry CHEVASSUS — GPL-3.0-or-later — voir LICENSE
// Ce fichier parcourt le DOM et remplit chaque [data-i18n] avec la valeur de la clé.
(function () {
  function traduire() {
    var dict = window.DMP_I18N || {};
    var elements = document.querySelectorAll('[data-i18n]');
    for (var i = 0; i < elements.length; i++) {
      var el = elements[i];
      var cle = el.getAttribute('data-i18n');
      if (!cle) continue;
      var valeur = dict[cle];
      if (valeur === undefined) continue; // fallback : on laisse le texte existant
      if (el.hasAttribute('data-i18n-html')) {
        el.innerHTML = valeur;
      } else {
        el.textContent = valeur;
      }
    }
  }

  function demarrer() {
    if (document.readyState === 'loading') {
      document.addEventListener('DOMContentLoaded', traduire);
    } else {
      traduire();
    }
  }

  document.addEventListener('dmp-i18n-prete', traduire);
  demarrer();
})();
