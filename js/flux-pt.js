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
    [/^\?module=news\/?$|^\?module=news&(?!action)/, '/noticias.html'],
    // a wiki do painel repetia a do site: fica só a página da Battleground (que o site não tem)
    [/^\?module=wiki\/?$|^\?module=wiki&action=index\b/, '/wiki.html'],
    [/^\?module=wiki&action=comandos\b/, '/wiki-comandos.html'],
    [/^\?module=wiki&action=vip\b/, '/wiki-vip.html'],
    [/^\?module=wiki&action=eventos\b/, '/eventos.html']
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
  // Banco de itens: tipos e subtipos (na tabela e no filtro de busca)
  var ITEM_PAGE = /module=item\b/.test(location.search);
  var TIPOS = {
    'Any': 'Qualquer', 'Ammo': 'Munição', 'Armor': 'Armadura', 'Card': 'Carta', 'Cash Shop Reward': 'Recompensa da Loja de Cash',
    'Delay Consume': 'Consumível com espera', 'Etc': 'Diversos', 'Healing': 'Cura', 'Pet Armor': 'Equipamento de mascote', 'Pet Egg': 'Ovo de mascote',
    'Shadow Equipment': 'Equipamento sombrio', 'Usable': 'Consumível', 'Weapon': 'Arma', 'Arrow': 'Flecha', 'Bullet': 'Bala', 'Throwing Dagger': 'Adaga de arremesso',
    'Cannonball': 'Bala de canhão', 'Grenade': 'Granada', 'Kunai': 'Kunai', 'Shell': 'Cartucho', 'Shuriken': 'Shuriken', 'Throwable Item (Sling Item)': 'Item de arremesso',
    'Enchant': 'Encantamento', 'One-Handed Axe': 'Machado de uma mão', 'One-Handed Spear': 'Lança de uma mão', 'One-Handed Sword': 'Espada de uma mão',
    'Two-Handed Axe': 'Machado de duas mãos', 'Two-Handed Spear': 'Lança de duas mãos', 'Two-Handed Staff': 'Cajado de duas mãos', 'Two-Handed Sword': 'Espada de duas mãos',
    'Book': 'Livro', 'Bow': 'Arco', 'Dagger': 'Adaga', 'Gatling Gun': 'Metralhadora', 'Grenade Launcher': 'Lança-granadas', 'Fuuma Shuriken': 'Shuriken Fuuma',
    'Katar': 'Katar', 'Knuckle': 'Soqueira', 'Mace': 'Maça', 'Musical Instrument': 'Instrumento musical', 'Pistol': 'Pistola', 'Revolver': 'Revólver', 'Rifle': 'Rifle',
    'Shotgun': 'Escopeta', 'Staff': 'Cajado', 'Whip': 'Chicote', 'Yes': 'Sim', 'No': 'Não',
    'Upper Headgear': 'Topo', 'Middle Headgear': 'Meio', 'Lower Headgear': 'Baixo', 'Body': 'Corpo', 'Shield': 'Escudo', 'Garment': 'Capa',
    'Footgear': 'Calçado', 'Accessory': 'Acessório', 'Left Accessory': 'Acessório esquerdo', 'Right Accessory': 'Acessório direito',
    'Right Hand': 'Mão direita', 'Left Hand': 'Mão esquerda', 'Both Hands': 'Duas mãos'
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
    if (ITEM_PAGE) {
      if (TIPOS[key]) return raw.replace(key, TIPOS[key]);
      if ((m = key.match(/^(.+?) - (.+)$/)) && TIPOS[m[1]] && TIPOS[m[2]]) return raw.replace(key, TIPOS[m[1]] + ' - ' + TIPOS[m[2]]);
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

  // Painel organizado (14/12/2026):
  // - o topo vira o mesmo menu do site (Guia, Servidor, Eventos, Banco de dados) + conta à direita;
  // - a barra de abas mostra só o grupo da página atual (Banco de dados, Rankings, Servidor ou Conta);
  // - a linha "Você está conectado como..." vai para o botão da conta no topo.
  // O menu lateral original do FluxCP continua no HTML (escondido), e é de lá que saem os itens da conta.
  function organizarMenu(menu) {
    var aqui = new URLSearchParams(location.search), mod = aqui.get('module') || 'main', acao = aqui.get('action') || 'index';
    var F = '/fluxcp/?module=';
    // itens da seção "Conta" do menu do FluxCP (mudam se a pessoa está logada)
    var conta = [], secao = '';
    if (menu) menu.querySelectorAll('tr').forEach(function (tr) {
      var th = tr.querySelector('th.menuitem'), a = tr.querySelector('td.menuitem a');
      if (th) secao = th.textContent.trim();
      else if (a && /^(Conta|Account)$/.test(secao)) conta.push([a.textContent.trim(), a.getAttribute('href')]);
    });
    var logado = conta.some(function (c) { return /action=logout/.test(c[1]); });
    var nomeEl = document.querySelector('#loginbox strong a') || document.querySelector('#loginbox strong');
    var nome = nomeEl ? nomeEl.textContent.trim() : 'Minha conta';

    // ---- topo igual ao site ----
    var nav = document.querySelector('.site-nav');
    if (nav) {
      var GRUPOS = [
        ['Guia', [['Wiki', '/wiki.html'], ['Comandos', '/wiki-comandos.html'], ['Onde upar', '/wiki-upar.html'], ['VIP', '/wiki-vip.html'], ['Sono, Praças e Caça', '/idle.html'], ['Loja, Mapas e Legado', '/pontos-mapas-legado.html'], ['Classes', '/wiki.html#classes']]],
        ['Servidor', [['Rates e sistemas', '/servidor.html'], ['Status do servidor', F + 'server&action=status'], ['Quem está online', F + 'character&action=online'],
          ['Notícias', '/noticias.html'], ['Roadmap', '/roadmap.html'], ['Rankings', '/rankings.html'], ['Ranking de MVP', '/ranking-mvp.html'],
          ['Ranking PvP', '/ranking-pvp.html'], ['Cronômetro de MVP', '/mvp-timer.html']]],
        ['Eventos', [['Agenda diária', '/eventos.html'], ['Battleground', F + 'wiki&action=battleground']]],
        ['Banco de dados', [['Itens', F + 'item'], ['Monstros', F + 'monster'], ['Mapas', F + 'map'], ['Mercado', F + 'mercado'], ['Drops raros', F + 'drops']]]
      ];
      var el = function (tag, cls, txt) { var e = document.createElement(tag); if (cls) e.className = cls; if (txt) e.textContent = txt; return e; };
      var link = function (t, h) { var x = el('a', '', t); x.href = h; return x; };
      var dd = function (titulo, itens, cls) {
        var box = el('div', 'rv-dd' + (cls ? ' ' + cls : '')), bt = el('button', 'rv-dd-t', titulo), m = el('div', 'rv-dd-menu');
        bt.type = 'button'; bt.setAttribute('aria-expanded', 'false');
        itens.forEach(function (i) { m.appendChild(link(i[0], i[1])); });
        bt.addEventListener('click', function (ev) {
          ev.stopPropagation(); var abrir = !box.classList.contains('aberto');
          document.querySelectorAll('.rv-dd.aberto').forEach(function (o) { o.classList.remove('aberto'); o.firstChild.setAttribute('aria-expanded', 'false'); });
          box.classList.toggle('aberto', abrir); bt.setAttribute('aria-expanded', String(abrir));
        });
        box.appendChild(bt); box.appendChild(m); return box;
      };
      nav.textContent = ''; nav.classList.add('rv-nav'); nav.id = 'rv-nav';
      nav.appendChild(link('Início', '/'));
      GRUPOS.forEach(function (g) { nav.appendChild(dd(g[0], g[1])); });
      nav.appendChild(link('Download', '/download.html'));
      var fim = el('div', 'rv-fim');
      if (logado) fim.appendChild(dd(nome, conta, 'rv-conta'));
      else {
        var ent = link('Entrar', F + 'account&action=login'); ent.className = 'rv-btn';
        var cri = link('Criar conta', F + 'account&action=create'); cri.className = 'rv-btn rv-btn-ouro';
        fim.appendChild(ent); fim.appendChild(cri);
      }
      var mb = el('button', 'rv-menu-btn', 'Menu'); mb.type = 'button'; mb.setAttribute('aria-controls', 'rv-nav'); mb.setAttribute('aria-expanded', 'false');
      mb.addEventListener('click', function () { var ab = document.body.classList.toggle('rv-menu-aberto'); mb.setAttribute('aria-expanded', String(ab)); });
      fim.appendChild(mb);
      nav.parentNode.appendChild(fim);
      nav.parentNode.classList.add('rv-topo');
      document.addEventListener('click', function () { document.querySelectorAll('.rv-dd.aberto').forEach(function (o) { o.classList.remove('aberto'); }); });
      document.addEventListener('keydown', function (e) { if (e.key === 'Escape') document.querySelectorAll('.rv-dd.aberto').forEach(function (o) { o.classList.remove('aberto'); }); });
      // a página atual fica marcada no menu do topo
      nav.querySelectorAll('a').forEach(function (a) {
        var u = new URLSearchParams((a.getAttribute('href').split('?')[1]) || '');
        if (a.getAttribute('href').indexOf('/fluxcp/') === 0 && u.get('module') === mod && (!u.get('action') || u.get('action') === acao)) {
          a.setAttribute('aria-current', 'page'); var g = a.closest('.rv-dd'); if (g) g.classList.add('rv-aqui');
        }
      });
    }

    // ---- abas só do assunto da página ----
    // [texto, endereço, chave] — chave "modulo" ou "modulo:acao" diz quando a aba é a da página atual
    var ABAS = [
      [['Itens', F + 'item', 'item'], ['Monstros', F + 'monster', 'monster'], ['Mapas', F + 'map', 'map'], ['Mercado', F + 'mercado', 'mercado'], ['Drops raros', F + 'drops', 'drops']],
      [['Rankings do site', '/rankings.html'], ['Nível, guilda e zeny', F + 'ranking&action=character', 'ranking'], ['Battleground', F + 'battleground', 'battleground'],
        ['MVP do mês', '/ranking-mvp.html'], ['PvP', '/ranking-pvp.html']],
      [['Status do servidor', F + 'server&action=status', 'server'], ['Quem está online', F + 'character&action=online', 'character:online']]
    ];
    var bate = function (chave) { if (!chave) return false; var p = chave.split(':'); return p[0] === mod && (!p[1] || p[1] === acao); };
    var grupo = null;
    ABAS.forEach(function (g) { if (!grupo && g.some(function (t) { return bate(t[2]); })) grupo = g; });
    if (!grupo && logado && /^(main|account|history|servicedesk|character|logdata|ipban)$/.test(mod) && !/^(login|create)$/.test(acao)) {
      grupo = conta.map(function (c) {
        var u = new URLSearchParams(c[1].split('?')[1] || ''); return [c[0], c[1], u.get('module') + (u.get('action') ? ':' + u.get('action') : '')];
      });
    }
    if (menu) {
      var td = menu.parentNode;
      if (grupo && grupo.length > 1) {
        var abas = document.createElement('nav'); abas.className = 'rv-abas'; abas.setAttribute('aria-label', 'Nesta seção');
        var ativa = null;
        grupo.forEach(function (t) {
          var a = document.createElement('a'); a.textContent = t[0]; a.href = t[1];
          if (bate(t[2])) { a.className = 'rv-ativa'; a.setAttribute('aria-current', 'page'); ativa = ativa || a; }
          abas.appendChild(a);
        });
        td.insertBefore(abas, menu);
        // no celular as abas rolam de lado: mostra a atual
        if (ativa) {
          var rolar = function () { if (abas.scrollWidth > abas.clientWidth) abas.scrollLeft += ativa.getBoundingClientRect().left - abas.getBoundingClientRect().left - 12; };
          if (document.fonts && document.fonts.ready) document.fonts.ready.then(rolar); else rolar();
        }
      } else td.classList.add('rv-sem-abas');
    }
    // submenu com uma aba só ("Listar itens") não ajuda: some
    var sub = document.getElementById('submenu');
    if (sub) sub.querySelectorAll('a[href*="status-xml"]').forEach(function (a) { a.remove(); }); // XML não serve para o jogador
    if (sub && sub.querySelectorAll('a').length < 2) sub.classList.add('rv-oculto');
    // a caixa "Você está conectado como..." só fica se tiver o menu de administrador
    var lb = document.getElementById('loginbox');
    if (lb && !lb.querySelector('.loginbox-admin-menu, #admin_menu')) lb.classList.add('rv-oculto');
    // início do painel: atalhos para o que se faz aqui (antes era só uma frase)
    var h2 = document.querySelector('#content h2');
    if (mod === 'main' && h2) {
      var AT = logado
        ? [['Minha conta', 'Personagens, senha e e-mail.', F + 'account&action=view'], ['Status do servidor', 'Login, personagens e mapas no ar?', F + 'server&action=status'],
           ['Banco de itens', 'Busque qualquer item pelo nome.', F + 'item'], ['Rankings', 'Quem está na frente em Midgard.', '/rankings.html']]
        : [['Criar conta', 'Grátis, leva um minuto.', F + 'account&action=create'], ['Entrar', 'Já tem conta? Faça login.', F + 'account&action=login'],
           ['Baixar o cliente', 'Tudo o que precisa para jogar.', '/download.html'], ['Status do servidor', 'Login, personagens e mapas no ar?', F + 'server&action=status']];
      var box = document.createElement('div'); box.className = 'rv-atalhos';
      AT.forEach(function (t) {
        var a = document.createElement('a'), b = document.createElement('b'), sp = document.createElement('span');
        a.href = t[2]; b.textContent = t[0]; sp.textContent = t[1]; a.appendChild(b); a.appendChild(sp); box.appendChild(a);
      });
      h2.parentNode.appendChild(box);
    }
    document.body.classList.add('rv-painel');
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
