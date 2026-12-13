/* RagnaVerse — acabamento do painel FluxCP: redireciona páginas-modelo para o site e completa a tradução em português */
(function () {
  'use strict';
  // Celular: o header.php padrão do FluxCP não tem a tag viewport, então o celular mostrava a versão de
  // computador encolhida. Sem ela as regras de celular do css/flux-theme.css nunca valiam.
  if (!document.querySelector('meta[name=viewport]')) {
    var mv = document.createElement('meta'); mv.name = 'viewport'; mv.content = 'width=device-width, initial-scale=1';
    document.head.appendChild(mv);
  }
  var q = location.search, SITE_REDIRECTS = [
    [/module=service&action=tos/, '/termos.html'],
    [/module=pages&action=content&path=rules/, '/termos.html'],
    [/module=pages&action=content&path=downloads/, '/download.html'],
    [/^\?module=news\/?$|^\?module=news&(?!action)/, '/noticias.html']
  ];
  for (var i = 0; i < SITE_REDIRECTS.length; i++) {
    if (SITE_REDIRECTS[i][0].test(q)) { location.replace(SITE_REDIRECTS[i][1]); return; }
  }
  // Links para os Termos de Serviço do painel levam aos Termos do site
  document.querySelectorAll('a[href*="module=service&action=tos"]').forEach(function (a) { a.href = '/termos.html'; a.target = '_blank'; a.rel = 'noopener'; });

  var side = document.getElementById('sidebar');
  organizarMenu(side);
  numerosEmPortugues();
  if (!side || !/Registrar|Novidades|Informações do servidor/.test(side.textContent)) return;

  var MAP = {
    'Main Menu': 'Menu principal', 'Account': 'Conta', 'Information': 'Informações', 'Database': 'Banco de dados',
    'Home': 'Início', 'Rules': 'Regras', 'Item Database': 'Banco de itens', 'Mob Database': 'Banco de monstros',
    'View Status': 'Ver status', 'View Status as XML': 'Ver status em XML',
    'Theme:': 'Tema:', 'Language:': 'Idioma:',
    'Welcome to RagnaVerse!': 'Bem-vindo ao RagnaVerse!', 'Character Ranking': 'Ranking de personagens',
    'Characters': 'Personagens', 'Deaths': 'Mortes', 'Alchemists': 'Alquimistas', 'Blacksmiths': 'Ferreiros',
    'Homunculus': 'Homúnculos', 'Register': 'Registrar', 'Reset Password': 'Redefinir senha',
    'Resend E-mail Confirmation': 'Reenviar confirmação por e-mail', 'Confirm E-mail Address': 'Confirmar e-mail', 'Log In': 'Entrar',
    'Guilds': 'Guildas', 'Go back': 'Voltar', 'There are no characters.': 'Ainda não há personagens.',
    // Banco de itens
    'List Items': 'Listar itens', 'Viewing Item': 'Item', 'Items': 'Itens', 'Item ID': 'ID do item', 'Item ID:': 'ID do item:',
    'For Sale': 'À venda', 'For Sale:': 'À venda:', 'Identifier': 'Identificador', 'Credit Price': 'Preço em créditos',
    'Name': 'Nome', 'Name:': 'Nome:', 'Type': 'Tipo', 'Type:': 'Tipo:', 'SubType': 'Subtipo',
    'NPC Buy': 'Compra (NPC)', 'NPC Buy:': 'Compra (NPC):', 'NPC Sell': 'Venda (NPC)', 'NPC Sell:': 'Venda (NPC):',
    'Weight': 'Peso', 'Weight:': 'Peso:', 'Weapon Level': 'Nível da arma', 'Range': 'Alcance', 'Range:': 'Alcance:',
    'Defense': 'Defesa', 'Defense:': 'Defesa:', 'Slots:': 'Slots:', 'Refineable': 'Refinável', 'Refineable:': 'Refinável:',
    'Attack': 'Ataque', 'Attack:': 'Ataque:', 'Min Equip Level': 'Nível mínimo', 'Max Equip Level': 'Nível máximo',
    'Equip Locations': 'Local de equipar', 'Equip Locations:': 'Local de equipar:', 'Equip Upper': 'Classe superior',
    'Equippable Jobs': 'Classes que equipam', 'Equip Gender': 'Gênero', 'Trade restriction': 'Restrição de troca',
    'Item Use Script': 'Script de uso', 'Equip Script': 'Script ao equipar', 'Unequip Script': 'Script ao desequipar',
    'Custom': 'Personalizado', 'Custom:': 'Personalizado:',
    'is equal to': 'é igual a', 'is greater than': 'é maior que', 'is less than': 'é menor que',
    // Banco de monstros
    'Monsters': 'Monstros', 'Viewing Monster': 'Monstro', 'Monster ID': 'ID do monstro', 'Monster ID:': 'ID do monstro:',
    'kRO Name': 'Nome (kRO)', 'iRO Name': 'Nome (iRO)', 'Level': 'Nível', 'Size': 'Tamanho', 'Size:': 'Tamanho:',
    'Race': 'Raça', 'Race:': 'Raça:', 'Element': 'Elemento', 'Element:': 'Elemento:', 'Base EXP': 'EXP de base', 'Job EXP': 'EXP de classe',
    'Speed': 'Velocidade', 'Experience': 'Experiência', 'Job Experience': 'EXP de classe', 'MVP Experience': 'EXP de MVP',
    'Magic Defense': 'Defesa mágica', 'Attack Delay': 'Atraso de ataque', 'Attack Range': 'Alcance de ataque',
    'Attack Motion': 'Movimento de ataque', 'Spell Range': 'Alcance de magia', 'Delay Motion': 'Atraso de movimento',
    'Vision Range': 'Alcance de visão', 'Monster Mode': 'Modo do monstro', 'Monster Stats': 'Atributos',
    'Item Name': 'Item', 'Drop Chance': 'Chance de drop', 'Can be stealed': 'Pode ser roubado',
    // Busca, paginação e outras telas
    'Search...': 'Pesquisar...', 'Search': 'Pesquisar', 'Reset': 'Limpar', 'Page Jump:': 'Ir para a página:',
    'Next': 'Próxima', 'Previous': 'Anterior', 'Filter': 'Filtrar', 'Filter by monster:': 'Filtrar por monstro:',
    'Guild Ranking': 'Ranking de guildas', 'Zeny Ranking': 'Ranking de zeny', 'MVP Ranking': 'Ranking de MVPs',
    "Who's Online?": 'Quem está online?', 'Character Name:': 'Nome do personagem:', 'Job Class:': 'Classe:', 'Guild:': 'Guilda:',
    'Latest News': 'Últimas notícias', 'Announcements': 'Avisos',
    // Rankings
    'Death Ranking': 'Ranking de mortes', 'Alchemist Ranking': 'Ranking de alquimistas', 'Blacksmith Ranking': 'Ranking de ferreiros',
    'Homunculus Ranking': 'Ranking de homúnculos', 'Rank': 'Pos.', 'Character Name': 'Personagem', 'Job Class': 'Classe',
    'Guild Name': 'Guilda', 'Base Level': 'Nível de base', 'Job Level': 'Nível de classe', 'Base Experience': 'EXP de base',
    'Guild Level': 'Nível da guilda', 'Castles Owned': 'Castelos', 'Members': 'Membros', 'Average Level': 'Nível médio',
    'Fame Points': 'Pontos de fama', 'Owner Name': 'Dono', 'Intimacy': 'Intimidade', 'Kills': 'Abates', 'All': 'Todas',
    'Filter by job class:': 'Filtrar por classe:', 'Filter by class:': 'Filtrar por classe:',
    'No guilds found.': 'Nenhuma guilda encontrada.', 'There are no homunculi.': 'Ainda não há homúnculos.',
    // Lojas (vendedores/compradores), Mapas e Mercado
    'Vendors': 'Lojas abertas', 'Vendor ID': 'ID da loja', 'Vendor Name': 'Vendedor', 'Buyers': 'Compradores', 'Buyer ID': 'ID do comprador',
    'Buyer Name': 'Comprador', 'Title': 'Título', 'Gender': 'Sexo', 'Map': 'Mapa', 'Amount': 'Quantidade', 'Price': 'Preço', 'Refine': 'Refino',
    'Technical Support': 'Suporte técnico', 'General Support': 'Suporte geral', 'Report an Abuse': 'Denunciar abuso',
    'Slots': 'Slots', 'None': 'Nenhum', 'ID': 'ID', 'Guild': 'Guilda', 'Hidden': 'Oculto',
    'English': 'Inglês', 'Spanish': 'Espanhol', 'Indonesian': 'Indonésio', 'Portuguese': 'Português', 'No Vendors found.': 'Nenhuma loja aberta no momento.', 'No Buyers found.': 'Nenhum comprador no momento.'
  };
  // Classes (nomes do config\jobs.php do FluxCP): so as da pre-renovacao. Vale em celulas e opcoes, fora dos bancos de itens/monstros.
  var JOBS = {
    'Novice': 'Aprendiz', 'Swordsman': 'Espadachim', 'Swordman': 'Espadachim', 'Mage': 'Mago', 'Archer': 'Arqueiro', 'Acolyte': 'Noviço',
    'Merchant': 'Mercador', 'Thief': 'Gatuno', 'Knight': 'Cavaleiro', 'Priest': 'Sacerdote', 'Wizard': 'Bruxo', 'Blacksmith': 'Ferreiro',
    'Hunter': 'Caçador', 'Assassin': 'Assassino', 'Crusader': 'Templário', 'Monk': 'Monge', 'Sage': 'Sábio', 'Rogue': 'Arruaceiro',
    'Alchemist': 'Alquimista', 'Bard': 'Bardo', 'Dancer': 'Odalisca', 'Super Novice': 'Super Aprendiz', 'Gunslinger': 'Artilheiro', 'Ninja': 'Ninja',
    'High Novice': 'Aprendiz Transcendental', 'High Swordsman': 'Espadachim Transcendental', 'High Mage': 'Mago Transcendental', 'High Archer': 'Arqueiro Transcendental', 'High Acolyte': 'Noviço Transcendental',
    'High Merchant': 'Mercador Transcendental', 'High Thief': 'Gatuno Transcendental', 'Lord Knight': 'Lorde', 'High Priest': 'Sumo Sacerdote', 'High Wizard': 'Arquimago',
    'Whitesmith': 'Mestre-Ferreiro', 'Sniper': 'Atirador de Elite', 'Assassin Cross': 'Algoz', 'Paladin': 'Paladino', 'Champion': 'Mestre',
    'Professor': 'Professor', 'Stalker': 'Desordeiro', 'Creator': 'Criador', 'Clown': 'Menestrel', 'Gypsy': 'Cigana',
    'Baby': 'Bebê', 'Baby Swordsman': 'Bebê Espadachim', 'Baby Mage': 'Bebê Mago', 'Baby Archer': 'Bebê Arqueiro', 'Baby Acolyte': 'Bebê Noviço',
    'Baby Merchant': 'Bebê Mercador', 'Baby Thief': 'Bebê Gatuno', 'Baby Knight': 'Bebê Cavaleiro', 'Baby Priest': 'Bebê Sacerdote',
    'Baby Wizard': 'Bebê Bruxo', 'Baby Blacksmith': 'Bebê Ferreiro', 'Baby Hunter': 'Bebê Caçador', 'Baby Assassin': 'Bebê Assassino',
    'Baby Crusader': 'Bebê Templário', 'Baby Monk': 'Bebê Monge', 'Baby Sage': 'Bebê Sábio', 'Baby Rogue': 'Bebê Arruaceiro',
    'Baby Alchemist': 'Bebê Alquimista', 'Baby Bard': 'Bebê Bardo', 'Baby Dancer': 'Bebê Odalisca', 'Super Baby': 'Super Bebê',
    'Taekwon': 'Taekwon', 'Star Gladiator': 'Gladiador Estelar', 'Soul Linker': 'Ligador de Almas'
  };
  // Filtro de classe: esconde as classes que nao existem na pre-renovacao (3as, 4as, expandidas) e as roupas de evento
  document.querySelectorAll('select[name=jobclass] option').forEach(function (o) {
    var v = o.value === '' ? -1 : +o.value;
    if (v === 22 || (v >= 26 && v <= 29) || v >= 4050) o.remove();
  });
  var DB_PAGE = /module=(item|monster)\b/.test(location.search);
  // Banco de monstros: tamanho, raca, elemento e comportamento (so em module=monster)
  var MON_PAGE = /module=monster\b/.test(location.search);
  var ELEM = { 'Neutral': 'Neutro', 'Water': 'Água', 'Earth': 'Terra', 'Fire': 'Fogo', 'Wind': 'Vento', 'Poison': 'Veneno',
    'Holy': 'Sagrado', 'Dark': 'Sombrio', 'Shadow': 'Sombrio', 'Ghost': 'Fantasma', 'Undead': 'Morto-vivo' };
  var MON = {
    'Any': 'Qualquer', 'Small': 'Pequeno', 'Medium': 'Médio', 'Large': 'Grande', 'Yes': 'Sim', 'No': 'Não',
    'Formless': 'Amorfo', 'Brute': 'Bruto', 'Plant': 'Planta', 'Insect': 'Inseto', 'Fish': 'Peixe', 'Demon': 'Demônio',
    'Demi-Human': 'Humanoide', 'Angel': 'Anjo', 'Dragon': 'Dragão',
    'Can Move': 'Anda', 'Can Attack': 'Ataca', 'Looter': 'Pega itens do chão', 'Aggressive': 'Agressivo', 'Assist': 'Ajuda os aliados',
    'Cast Sensor Idle': 'Percebe magias (parado)', 'Cast Sensor Chase': 'Percebe magias (perseguindo)', 'Change Chase': 'Troca de alvo ao perseguir',
    'Change Target Chase': 'Troca de alvo (perseguindo)', 'Change Target Melee': 'Troca de alvo (corpo a corpo)', 'Angry': 'Raivoso',
    'Detector': 'Detecta escondidos', 'Boss': 'Chefe', 'MVP': 'MVP', 'Target Weak': 'Prefere alvos fracos', 'Random Target': 'Alvo aleatório',
    'No Random Walk': 'Não anda à toa', 'No Cast': 'Não usa magias', 'Can Fly': 'Voa', 'Teleport Block': 'Bloqueia teleporte',
    'Knockback Immune': 'Não é empurrado', 'Status Immune': 'Imune a status', 'Skill Immune': 'Imune a habilidades', 'Fixed Item Drop': 'Drop fixo',
    'Ignore Melee': 'Ignora corpo a corpo', 'Ignore Magic': 'Ignora magia', 'Ignore Ranged': 'Ignora longa distância', 'Ignore Misc': 'Ignora dano especial'
  };
  var TOPNOUNS = { 'Characters': 'jogadores', 'Guilds': 'guildas', 'Richest Characters': 'mais ricos', 'Most Killed Characters': 'que mais morreram', 'Alchemist Characters': 'alquimistas', 'Blacksmith Characters': 'ferreiros', 'Homunculi': 'homúnculos' };
  var NOUNS = { 'Characters': 'personagens', 'Guilds': 'guildas', 'Alchemists': 'alquimistas', 'Blacksmiths': 'ferreiros' };
  function tr(key, raw) {
    var m;
    if (MAP[key]) return raw.replace(key, MAP[key]);
    if (MON_PAGE) {
      if (MON[key]) return raw.replace(key, MON[key]);
      if (ELEM[key]) return raw.replace(key, ELEM[key]);
      if ((m = key.match(/^(\w+) \(Lv (\d)\)$/)) && ELEM[m[1]]) return raw.replace(key, ELEM[m[1]] + ' (Nv ' + m[2] + ')');
    }
    if ((m = key.match(/^(.+?)\s*([\u25B2\u25BC])$/)) && MAP[m[1]]) return raw.replace(key, MAP[m[1]] + ' ' + m[2]);
    if (/^Server Status for /.test(key)) return raw.replace(key, 'Status do servidor');
    if ((m = key.match(/^Top (\d+) (Richest Characters|Most Killed Characters|Alchemist Characters|Blacksmith Characters|Characters|Guilds|Homunculi)(?: \((.+?)\))? on .*$/))) {
      var noun = TOPNOUNS[m[2]] || m[2].toLowerCase();
      return raw.replace(key, 'Top ' + m[1] + ' ' + noun + (m[3] ? ' (' + m[3] + ')' : ''));
    }
    if ((m = key.match(/^Latest (\d+) Kills$/))) return raw.replace(key, 'Últimos ' + m[1] + ' abates');
    if ((m = key.match(/^(.+) Item Drops$/))) return raw.replace(key, 'Drops de ' + m[1]);
    if (/^Showing players on-line/.test(key)) return raw.replace(key, 'Jogadores conectados agora.');
    if (/^No characters found on /.test(key)) return raw.replace(key, 'Nenhum personagem online no momento.');
    if ((m = key.match(/^(\d+) (person has|people have) chosen to hide themselves from this list\.$/))) return raw.replace(key, m[1] + (m[1] === '1' ? ' jogador escolheu' : ' jogadores escolheram') + ' não aparecer nesta lista.');
    if (/No news articles have been found/.test(key)) {
      return raw.replace(key, /module=news/.test(location.search)
        ? 'Ainda não há novidades por aqui. Veja as notícias do servidor no topo do site.'
        : 'Aqui você cria sua conta, vê seus personagens e acompanha o status do servidor.');
    }
    return null;
  }
  function walk(root) {
    var w = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, null), n, list = [];
    while ((n = w.nextNode())) list.push(n);
    list.forEach(function (t) {
      var raw = t.nodeValue, trimmed = raw.trim(), key = trimmed.replace(/\s+/g, ' ');
      if (!key) return;
      var out = tr(key, key);
      if (out === null && JOBS[key] && !DB_PAGE && t.parentNode && /^(TD|OPTION|A|SPAN)$/.test(t.parentNode.nodeName)) out = JOBS[key];
      if (out !== null) t.nodeValue = raw.replace(trimmed, out);
    });
    root.querySelectorAll && root.querySelectorAll('input[type=submit],input[type=button]').forEach(function (b) { if (MAP[b.value]) b.value = MAP[b.value]; });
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
      var np = document.createElement('p'), st = document.createElement('strong');
      st.textContent = 'Senha:'; np.appendChild(st); np.appendChild(document.createTextNode(' ' + txt));
      notes[0].parentNode.insertBefore(np, notes[0]);
      notes.forEach(function (p) { p.remove(); });
    }
  }
  var c = document.getElementById('content'); if (c) walk(c);
  document.querySelectorAll('td[align=right]').forEach(walk);

  // Menu de abas: os rankings (Jogadores, Guildas, Zeny, Mortes, MVPs) viram uma aba só, "Rankings",
  // porque a própria página de ranking já tem as abas de cada um. A aba da página atual fica marcada.
  function organizarMenu(menu) {
    if (!menu) return;
    var aqui = new URLSearchParams(location.search), modAqui = aqui.get('module') || 'main', acaoAqui = aqui.get('action') || '';
    var ativa = null;
    menu.querySelectorAll('td.menuitem a[href*="module="]').forEach(function (a) {
      var u = new URLSearchParams(a.getAttribute('href').split('?')[1] || ''), mod = u.get('module'), acao = u.get('action') || '';
      var td = a.closest('td');
      if (mod === 'ranking') {
        if (acao && acao !== 'character') { td.classList.add('rv-oculto'); return; }
        var alvo = a.querySelector('span') || a; alvo.textContent = 'Rankings';
      }
      if (mod === modAqui && (mod === 'ranking' || !acao || acao === acaoAqui)) {
        td.classList.add('rv-ativo'); a.setAttribute('aria-current', 'page'); ativa = ativa || td;
      }
    });
    // no celular o menu rola de lado: mostra a aba atual
    if (ativa) {
      var trilho = menu.querySelector('tbody') || menu, rolar = function () {
        if (trilho.scrollWidth > trilho.clientWidth) trilho.scrollLeft += ativa.getBoundingClientRect().left - trilho.getBoundingClientRect().left - 12;
      };
      // espera as fontes: a largura das abas muda quando elas carregam
      if (document.fonts && document.fonts.ready) document.fonts.ready.then(rolar); else rolar();
    }
  }

  // Números no jeito brasileiro nas tabelas: 99,999,999 -> 99.999.999 (o FluxCP formata em inglês)
  function numerosEmPortugues() {
    var rx = /^(\d{1,3}(?:,\d{3})+)(\s?z|\s?zeny)?$/i;
    document.querySelectorAll('#content .horizontal-table td, #content .vertical-table td').forEach(function (td) {
      var w = document.createTreeWalker(td, NodeFilter.SHOW_TEXT, null), n;
      while ((n = w.nextNode())) {
        var t = n.nodeValue.trim(), m = t.match(rx);
        if (m) n.nodeValue = n.nodeValue.replace(t, m[1].replace(/,/g, '.') + (m[2] || ''));
      }
    });
  }
})();
