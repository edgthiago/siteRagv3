/* RagnaVerse — completa a tradução em português do painel FluxCP (só age se o painel já estiver em português) */
(function () {
  'use strict';
  var side = document.getElementById('sidebar');
  if (!side || !/Registrar|Novidades|Informações do servidor/.test(side.textContent)) return;
  var MAP = {
    'Main Menu': 'Menu principal', 'Account': 'Conta', 'Information': 'Informações', 'Database': 'Banco de dados',
    'Home': 'Início', 'Rules': 'Regras', 'Item Database': 'Banco de itens', 'Mob Database': 'Banco de monstros',
    'View Status': 'Ver status', 'View Status as XML': 'Ver status em XML',
    'Theme:': 'Tema:', 'Language:': 'Idioma:'
  };
  function walk(root) {
    var w = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, null), n, list = [];
    while ((n = w.nextNode())) list.push(n);
    list.forEach(function (t) {
      var raw = t.nodeValue, key = raw.trim();
      if (MAP[key]) t.nodeValue = raw.replace(key, MAP[key]);
      else if (/^Server Status for /.test(key)) t.nodeValue = raw.replace('Server Status for ', 'Status de ');
    });
  }
  walk(side);
  var c = document.getElementById('content'); if (c) walk(c);
  document.querySelectorAll('td[align=right]').forEach(walk);
})();
