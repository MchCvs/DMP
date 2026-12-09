// DMP : traduction de tous les éléments [data-i18n] + boîtes Copier sur les commandes.
// Copyright (C) 2026 Thierry CHEVASSUS — GPL-3.0-or-later — voir LICENSE
(function () {
  var LABELS = {
    fr: ['📋 Copier', '✅ Copié !'],
    en: ['📋 Copy', '✅ Copied!'],
    de: ['📋 Kopieren', '✅ Kopiert!'],
    es: ['📋 Copiar', '✅ ¡Copiado!']
  };

  function traduire() {
    var dict = window.DMP_I18N || {};
    var elements = document.querySelectorAll('[data-i18n]');
    for (var i = 0; i < elements.length; i++) {
      var el = elements[i];
      var cle = el.getAttribute('data-i18n');
      if (!cle) continue;
      var valeur = dict[cle];
      if (valeur === undefined) continue;
      if (el.hasAttribute('data-i18n-html')) el.innerHTML = valeur;
      else el.textContent = valeur;
    }
  }

  function creerBoiteCmd(cmd) {
    var lang = (window.DMP_LANG || 'fr').slice(0, 2);
    var lbl = LABELS[lang] || LABELS.fr;
    var box = document.createElement('span');
    box.className = 'dmp-cmd-box';
    box.style.cssText = 'display:flex;align-items:center;justify-content:space-between;gap:10px;background:#1e293b;color:#38bdf8;font-family:monospace;font-size:13.5px;padding:8px 12px;border-radius:6px;margin:6px 0;white-space:pre-wrap;word-break:break-all';
    box.style.flexWrap = 'wrap';
    var hint = document.createElement('span');
    hint.textContent = lbl[2] || '💻 À coller dans un terminal (Ctrl+Alt+T) :';
    hint.style.cssText = 'width:100%;font-family:sans-serif;font-size:11.5px;color:#94a3b8;margin-bottom:2px';
    box.appendChild(hint);
    var code = document.createElement('code');
    code.textContent = cmd.trim();
    var btn = document.createElement('button');
    btn.type = 'button';
    btn.textContent = lbl[0];
    btn.style.cssText = 'background:#0284c7;color:#fff;border:none;border-radius:4px;padding:5px 10px;cursor:pointer;font-family:sans-serif;font-size:12px;flex-shrink:0';
    btn.onclick = function (e) {
      e.stopPropagation();
      navigator.clipboard.writeText(cmd.trim()).then(function () {
        btn.textContent = lbl[1];
        btn.style.background = '#16a34a';
        setTimeout(function () { btn.textContent = lbl[0]; btn.style.background = '#0284c7'; }, 2000);
      });
    };
    box.appendChild(code);
    box.appendChild(btn);
    return box;
  }

  function embellirCommandes(root) {
    var walker = document.createTreeWalker(root || document.body, NodeFilter.SHOW_TEXT, null, false);
    var nodes = [], n;
    var re = /((?:sudo[ \t]+(?!actif\b|active\b|aktiv\b|activo\b)|systemctl[ \t]+|flatpak[ \t]+|\/sbin\/usermod[ \t]+|apt[ \t]+(?:update|install|upgrade|full-upgrade|autoremove|purge|remove|modernize-sources|search|show|list)[ \t]*)(?:(?:\$\([^)]+\)|[^\s:.;()«»“”„]+)(?:[ \t]+(?!-\s|—|–|:)(?:\$\([^)]+\)|[^\s:.;()«»“”„]+))*))/g;
    while ((n = walker.nextNode())) {
      var p = n.parentElement;
      if (!p || p.closest('.dmp-cmd-box,script,style,textarea,input,code,pre,button,a')) continue;
      if (re.test(n.nodeValue)) nodes.push(n);
      re.lastIndex = 0;
    }
    nodes.forEach(function (tn) {
      var txt = tn.nodeValue, frag = document.createDocumentFragment(), last = 0, m;
      re.lastIndex = 0;
      while ((m = re.exec(txt)) !== null) {
        var cmd = m[1].replace(/[.,;:]+$/, '');
        if (m.index > last) frag.appendChild(document.createTextNode(txt.slice(last, m.index)));
        frag.appendChild(creerBoiteCmd(cmd));
        last = m.index + cmd.length;
      }
      if (last < txt.length) frag.appendChild(document.createTextNode(txt.slice(last)));
      if (tn.parentNode) tn.parentNode.replaceChild(frag, tn);
    });
  }

  function demarrer() {
    traduire();
    embellirCommandes(document.body);
    var timer = null;
    var obs = new MutationObserver(function () {
      clearTimeout(timer);
      timer = setTimeout(function () { embellirCommandes(document.body); }, 30);
    });
    obs.observe(document.body, { childList: true, subtree: true, characterData: true });
  }

  document.addEventListener('dmp-i18n-prete', function () { traduire(); embellirCommandes(document.body); });
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', demarrer);
  else demarrer();
})();
