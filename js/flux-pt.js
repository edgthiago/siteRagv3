/* RagnaVerse — completa a tradução em português do painel FluxCP (só age se o painel já estiver em português) */
(function () {
  'use strict';
  var side = document.getElementById('sidebar');
  if (!side || !/Registrar|Novidades|Informações do servidor/.test(side.textContent)) return;
  var MAP = {
    'Main Menu': 'Menu principal', 'Account': 'Conta', 'Information': 'Informações', 'Database': 'Banco de dados',
    'Home': 'Início', 'Rules': 'Regras', 'Item Database': 'Banco de itens', 'Mob Database': 'Banco de monstros',
    'View Status': 'Ver status', 'View Status as XML': 'Ver status em XML',
    'Theme:': 'Tema:', 'Language:': 'Idioma:',
    'Welcome to RagnaVerse!': 'Bem-vindo ao RagnaVerse!', 'Character Ranking': 'Ranking de personagens',
    'Characters': 'Personagens', 'Deaths': 'Mortes', 'Alchemists': 'Alquimistas', 'Blacksmiths': 'Ferreiros',
    'Homunculus': 'Homúnculos', 'Register': 'Registrar', 'Reset Password': 'Redefinir senha',
    'Resend E-mail Confirmation': 'Reenviar confirmação por e-mail', 'Confirm E-mail Address': 'Confirmar e-mail', 'Log In': 'Entrar', 'Guilds': 'Guildas', 'Go back': 'Voltar', 'There are no characters.': 'Ainda não há personagens.'
  };
  function walk(root) {
    var w = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, null), n, list = [];
    while ((n = w.nextNode())) list.push(n);
    list.forEach(function (t) {
      var raw = t.nodeValue, key = raw.trim();
      if (MAP[key]) t.nodeValue = raw.replace(key, MAP[key]);
      else if (/^Server Status for /.test(key)) t.nodeValue = raw.replace(key, 'Status do servidor');
      else if (/^Top \d+ Characters on /.test(key)) t.nodeValue = raw.replace(key, key.replace(/^Top (\d+) Characters on .*/, 'Top $1 personagens'));
      else if (/No news articles have been found/.test(key)) t.nodeValue = raw.replace(key, 'Aqui você cria sua conta, vê seus personagens e acompanha o status do servidor.');
    });
  }
  walk(side);
  // Regras de senha: cinco linhas viram uma
  var notes = [].filter.call(document.querySelectorAll('#content p'), function (p) {
    var f = p.firstElementChild; return f && f.tagName === 'STRONG' && /^(Note|Nota):?$/.test(f.textContent.trim());
  });
  if (notes.length >= 3) {
    var all = notes.map(function (p) { return p.textContent; }).join(' ');
    var nums = (notes[0].textContent.match(/\d+/g) || []);
    var parts = [];
    if (/uppercase|maiúscula/i.test(all)) parts.push('maiúscula');
    if (/lowercase|minúscula/i.test(all)) parts.push('minúscula');
    if (/number|número/i.test(all)) parts.push('número');
    if (nums.length >= 2) {
      var txt = 'de ' + nums[0] + ' a ' + nums[1] + ' caracteres, com letra ' + parts.slice(0, 2).join(' e ') + (parts[2] ? ' e ' + parts[2] : '') + (/username|usuário/i.test(all) ? ', sem o nome de usuário.' : '.');
      var np = document.createElement('p'); var st = document.createElement('strong');
      st.textContent = 'Senha:'; np.appendChild(st); np.appendChild(document.createTextNode(' ' + txt));
      notes[0].parentNode.insertBefore(np, notes[0]);
      notes.forEach(function (p) { p.remove(); });
    }
  }
  var c = document.getElementById('content'); if (c) walk(c);
  document.querySelectorAll('td[align=right]').forEach(walk);
})();
