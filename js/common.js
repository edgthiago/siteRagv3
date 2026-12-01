/* RagnaVerse — utilitários comuns: mede a navbar fixa para o hero nunca ficar coberto */
(function () {
  'use strict';
  var nav = document.querySelector('.navbar');
  if (!nav) return;
  function set() { document.documentElement.style.setProperty('--nav-h', nav.offsetHeight + 'px'); }
  set();
  window.addEventListener('resize', set);
  window.addEventListener('load', set);
  if (document.fonts && document.fonts.ready) document.fonts.ready.then(set);
})();
