/* RagnaVerse v2 — status ao vivo, numeros, top 5, agenda de eventos, menu e downloads.
 * Configuracao (Discord, meta de contas, fuso): js/site-config.js */
(function () {
  'use strict';
  var C = window.RV_CONFIG || {};
  var DISCORD = (C.discord || '').trim();

  function $all(sel) { return document.querySelectorAll(sel); }
  function nf(n) { return Number(n || 0).toLocaleString('pt-BR'); }

  // Menu no celular
  var btn = document.querySelector('.menu-btn'), nav = document.getElementById('nav');
  if (btn && nav) {
    btn.addEventListener('click', function () {
      var open = nav.classList.toggle('open');
      btn.setAttribute('aria-expanded', open ? 'true' : 'false');
    });
    nav.addEventListener('click', function (e) { if (e.target.tagName === 'A') { nav.classList.remove('open'); btn.setAttribute('aria-expanded', 'false'); } });
  }

  // Discord: so aparece quando houver link em RV_CONFIG.discord
  if (DISCORD) {
    $all('.js-discord').forEach(function (a) { a.href = DISCORD; a.target = '_blank'; a.rel = 'noopener'; });
    $all('.js-discord, .js-discord-section, .if-discord').forEach(function (el) { el.hidden = false; });
  }

  // ---------- Status ao vivo (API) ----------
  var STATE = { loading: 'Verificando', online: 'Online', offline: 'Offline' };
  function setText(sel, txt) { $all(sel).forEach(function (el) { el.textContent = txt; }); }
  function setState(s) {
    $all('.js-live').forEach(function (el) { el.classList.toggle('is-online', s === 'online'); });
    setText('.js-state', STATE[s]);
  }
  function rate(x) { return x == null ? 'variável' : nf(x) + 'x'; }
  // Chance de carta: quase toda carta tem 0,01% no jogo oficial; multiplicada pela rate e limitada pelo teto do servidor.
  function cardPct(mult, maxPct) {
    if (mult == null) return '-';
    var p = mult * 0.01;
    if (maxPct != null && p > maxPct) p = maxPct;
    return '~' + p.toLocaleString('pt-BR', { maximumFractionDigits: 2 }) + '%';
  }
  function svc(ok) { return ok ? 'Online' : 'Offline'; }

  function setGoal(accounts, known) {
    var goal = Number(C.accountGoal) || 0, box = document.querySelector('.goal');
    if (!box) return;
    if (goal <= 0) { box.hidden = true; return; }
    var pct = known ? Math.min(100, Math.round(accounts / goal * 100)) : 0;
    setText('.js-goal-text', (known ? nf(accounts) : '-') + ' / ' + nf(goal) + ' contas');
    var fill = box.querySelector('.js-goal-fill'), bar = box.querySelector('.goal-bar');
    if (fill) fill.style.width = pct + '%';
    if (bar) bar.setAttribute('aria-valuenow', String(pct));
  }

  function setStatus(d) {
    if (!d) { // sem resposta da API
      setState('offline');
      ['.js-players', '.js-accounts', '.js-chars', '.js-guilds', '.js-peak'].forEach(function (s) { setText(s, '-'); });
      ['login', 'char', 'map'].forEach(function (k) { setText('.js-svc-' + k, '-'); });
      setGoal(0, false);
      return;
    }
    var up = !!d.online, db = !!d.db_ok;
    setState(up ? 'online' : 'offline');
    setText('.js-players', up && db ? nf(d.players_online) : '-');
    setText('.js-accounts', db ? nf(d.total_accounts) : '-');
    setText('.js-chars', db ? nf(d.total_characters) : '-');
    setText('.js-guilds', db ? nf(d.total_guilds) : '-');
    setText('.js-peak', db ? nf(d.peak_online) : '-');
    if (d.services) ['login', 'char', 'map'].forEach(function (k) { setText('.js-svc-' + k, svc(d.services[k])); });
    if (d.rates) {
      setText('.js-rate-base', rate(d.rates.base));
      setText('.js-rate-job', rate(d.rates.job));
      setText('.js-rate-drop', rate(d.rates.drop));
      setText('.js-rate-mvp', d.rates.mvp == null ? '-' : rate(d.rates.mvp));
      setText('.js-rate-card', cardPct(d.rates.card, d.rates.card_max));
      setText('.js-rate-card-mvp', cardPct(d.rates.card_mvp, d.rates.card_max));
    }
    setGoal(d.total_accounts, db);
  }

  // ---------- Top 5 ----------
  function li(cls) { var e = document.createElement('li'); if (cls) e.className = cls; return e; }
  function span(cls, txt) { var e = document.createElement('span'); e.className = cls; e.textContent = txt; return e; }
  function fillList(id, rows, emptyMsg, build) {
    var ol = document.getElementById(id); if (!ol) return;
    ol.textContent = '';
    if (!rows || !rows.length) { var e = li('top-empty'); e.textContent = emptyMsg; ol.appendChild(e); return; }
    rows.forEach(function (r, i) {
      var item = li(); item.appendChild(span('top-pos', String(i + 1)));
      build(item, r); ol.appendChild(item);
    });
  }
  function setTop(d) {
    var ok = d && d.available;
    fillList('top-players', ok ? d.players : null,
      ok ? 'Ainda não há jogadores no ranking. Crie seu personagem e seja o primeiro!' : 'Ranking indisponível no momento.',
      function (item, p) { item.appendChild(span('top-name', p.name)); item.appendChild(span('top-meta', p.class + ' · Nv ' + p.level)); });
    fillList('top-guilds', ok ? d.guilds : null,
      ok ? 'Nenhuma guilda foi criada ainda.' : 'Ranking indisponível no momento.',
      function (item, g) { item.appendChild(span('top-name', g.name)); item.appendChild(span('top-meta', 'Nv ' + g.level + ' · ' + g.members + (g.members === 1 ? ' membro' : ' membros'))); });
  }

  // ---------- Drops raros (ultimos 5, via API) ----------
  function fmtDate(iso) {
    var d = new Date(iso); if (isNaN(d)) return '';
    return d.toLocaleString('pt-BR', { day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit', timeZone: C.timezone || 'America/Sao_Paulo' });
  }
  // Ícone do item como no jogo: toda carta usa o mesmo ícone; os demais vêm da API (guardados na VPS).
  // Se o ícone não existir, a imagem some (nunca mostra o ícone de outro item).
  function itemIcon(r, manterEspaco) {
    var src = r.kind === 'Carta' ? '/assets/jogo/carta.png' : (r.item_id ? '/api/?endpoint=icone&id=' + encodeURIComponent(r.item_id) : '');
    if (!src) return null;
    var img = document.createElement('img');
    img.className = 'item-ico'; img.src = src; img.width = 24; img.height = 24; img.alt = ''; img.loading = 'lazy'; img.decoding = 'async';
    img.addEventListener('error', function () { if (manterEspaco) img.style.visibility = 'hidden'; else img.remove(); });
    return img;
  }
  function setDrops(d) {
    var ok = d && d.available;
    fillList('home-drops', ok ? d.drops : null,
      ok ? 'Ainda não há drops raros registrados. Assim que alguém conseguir uma carta ou um item de MVP, ele aparece aqui.' : 'Drops raros indisponíveis no momento.',
      function (item, r) {
        var ico = itemIcon(r, true); if (ico) item.appendChild(ico);
        var w = span('drop-item', ''); var b = document.createElement('b'); b.textContent = r.character;
        w.appendChild(b); w.appendChild(document.createTextNode(' conseguiu ' + r.item));
        var s = document.createElement('small'); s.textContent = (r.monster ? 'de ' + r.monster + ' · ' : '') + fmtDate(r.at);
        w.appendChild(s); item.appendChild(w);
      });
  }

  // ---------- Roadmap (arquivo unico: /data/roadmap.json) ----------
  var RM_TAG = { concluido: 'Concluído', andamento: 'Em andamento', planejado: 'Planejado' };
  function rmClass(s) { return 'rm-tag ' + (RM_TAG[s] ? s : 'planejado'); }
  function rmItem(it) {
    var box = document.createElement('div'); box.className = 'rm-item';
    var h = document.createElement('h3'); h.appendChild(document.createTextNode(it.titulo || ''));
    h.appendChild(span(rmClass(it.status), RM_TAG[it.status] || RM_TAG.planejado));
    box.appendChild(h);
    if (it.descricao) { var p = document.createElement('p'); p.textContent = it.descricao; box.appendChild(p); }
    return box;
  }
  function monthLabel(m) {
    var x = /^(\d{4})-(\d{2})$/.exec(m || ''); if (!x) return 'Sem data definida';
    var s = new Date(+x[1], +x[2] - 1, 1).toLocaleDateString('pt-BR', { month: 'long', year: 'numeric' });
    return s.charAt(0).toUpperCase() + s.slice(1);
  }
  function setRoadmapPage(d) {
    var box = document.getElementById('roadmap-list'); if (!box) return;
    box.textContent = '';
    var items = d && d.itens ? d.itens : [];
    if (!items.length) {
      var n = document.createElement('p'); n.className = 'note';
      n.textContent = d ? 'O roadmap ainda não foi preenchido.' : 'Não foi possível carregar o roadmap agora. Tente de novo em alguns minutos.';
      box.appendChild(n); return;
    }
    var months = [];
    items.forEach(function (it) { var m = it.mes || ''; if (months.indexOf(m) < 0) months.push(m); });
    months.sort(function (a, b) { return a === '' ? 1 : b === '' ? -1 : (a < b ? 1 : -1); });   // mais recente primeiro; sem data por ultimo
    months.forEach(function (m) {
      var h = document.createElement('h3'); h.className = 'rm-month'; h.textContent = monthLabel(m); box.appendChild(h);
      var g = document.createElement('div'); g.className = 'rm-group';
      items.filter(function (it) { return (it.mes || '') === m; }).forEach(function (it) { g.appendChild(rmItem(it)); });
      box.appendChild(g);
    });
  }
  function setRoadmapHome(d) {
    var ul = document.getElementById('home-roadmap'); if (!ul) return;
    ul.textContent = '';
    var items = d && d.itens ? d.itens : [];
    if (!items.length) { var e = li('top-empty'); e.textContent = d ? 'O roadmap ainda não foi preenchido.' : 'Roadmap indisponível no momento.'; ul.appendChild(e); return; }
    var next = items.filter(function (i) { return i.status === 'andamento' || i.status === 'planejado'; }).slice(0, 3);
    var done = items.filter(function (i) { return i.status === 'concluido'; }).slice(0, 5 - next.length);
    next.concat(done).forEach(function (it) {
      var item = li(); item.appendChild(span('top-name', it.titulo || ''));
      item.appendChild(span(rmClass(it.status), RM_TAG[it.status] || RM_TAG.planejado));
      ul.appendChild(item);
    });
  }

  function getJSON(url) { return fetch(url, { cache: 'no-cache' }).then(function (r) { return r.ok ? r.json() : null; }).catch(function () { return null; }); }
  function load() {
    getJSON('/api/?endpoint=status').then(setStatus);
    if (document.getElementById('top-players')) getJSON('/api/?endpoint=top').then(setTop);
    if (document.getElementById('home-drops')) getJSON('/api/?endpoint=drops&limit=5').then(setDrops);
  }
  setState('loading');
  load(); setInterval(load, 30000);
  if (document.getElementById('home-roadmap')) getJSON('/data/roadmap.json').then(setRoadmapHome);
  if (document.getElementById('roadmap-list')) getJSON('/data/roadmap.json').then(setRoadmapPage);

  // ---------- Guerra de MVPs (pagina guerra-mvp.html) ----------
  var RODADA_NOME = { 1: 'Quartas de final', 2: 'Semifinal', 3: 'Final' };
  // Monstros do jogo: nome e id dos MVPs (data/mvps.json, o mesmo do Cronometro) para pôr a imagem ao lado do nome.
  // Imagem em /assets/jogo/mob/<id>.png; se nao existir, some sem deixar buraco.
  var mobsP = null;
  function mobs() {
    return mobsP || (mobsP = getJSON('/data/mvps.json').then(function (l) {
      var m = { porNome: {}, porId: {} };
      (Array.isArray(l) ? l : []).forEach(function (x) { m.porNome[String(x.nome).toLowerCase()] = x.id; m.porId[x.id] = x.nome; });
      return m;
    }));
  }
  function mobImg(id, cls) {
    var i = document.createElement('img'); i.className = cls || 'mob-ico'; i.src = '/assets/jogo/mob/' + id + '.png'; i.alt = ''; i.loading = 'lazy';
    i.addEventListener('error', function () { i.remove(); }, { once: true });
    return i;
  }
  // Celula: texto, ou lista de partes (texto ou { t: 'Baphomet', mob: 1039 }) para pôr a imagem do monstro antes do nome
  function gmCell(td, c) {
    if (!Array.isArray(c)) { td.textContent = c; return; }
    var w = document.createElement('span'); w.className = 'ev-nome';
    c.forEach(function (p) {
      if (typeof p === 'string') { w.appendChild(document.createTextNode(p)); return; }
      if (p.mob) w.appendChild(mobImg(p.mob));
      w.appendChild(document.createTextNode(p.t));
    });
    td.appendChild(w);
  }
  function mobParte(m, nome) { var id = m && nome ? m.porNome[String(nome).toLowerCase()] : null; return id ? [{ t: nome, mob: id }] : nome; }
  function gmTable(heads, rows) {
    var w = document.createElement('div'); w.className = 'table-wrap';
    var t = document.createElement('table'); t.className = 'cmd-table'; t.style.minWidth = '0';
    var tr = document.createElement('tr'); heads.forEach(function (h) { var th = document.createElement('th'); th.textContent = h; tr.appendChild(th); });
    var thead = document.createElement('thead'); thead.appendChild(tr); t.appendChild(thead);
    var tb = document.createElement('tbody');
    rows.forEach(function (r) { var row = document.createElement('tr'); r.forEach(function (c) { var td = document.createElement('td'); gmCell(td, c); row.appendChild(td); }); tb.appendChild(row); });
    t.appendChild(tb); w.appendChild(t); return w;
  }
  function setGuerra(d, m) {
    var ed = document.getElementById('guerra-edicao'), rk = document.getElementById('guerra-ranking');
    if (!ed || !rk) return;
    ed.textContent = ''; rk.textContent = '';
    function note(box, txt) { var n = document.createElement('p'); n.className = 'note'; n.textContent = txt; box.appendChild(n); }
    if (!d || !d.available) { note(ed, 'Dados indisponíveis no momento. Tente de novo em alguns minutos.'); note(rk, 'Dados indisponíveis no momento.'); return; }
    if (!d.edicao) { note(ed, 'Ainda não aconteceu nenhuma edição da Guerra de MVPs.'); }
    else {
      var e = d.edicao, quando = new Date(e.inicio).toLocaleString('pt-BR', { timeZone: C.timezone || 'America/Sao_Paulo', day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit' });
      var st = e.status === 'concluida' ? 'concluída' : (e.status === 'cancelada' ? 'cancelada' : 'em andamento');
      note(ed, 'Edição de ' + quando + ' (' + st + ')' + (e.campeao ? '. Campeão: ' + e.campeao + '.' : '.'));
      if (d.lutas.length) {
        var rows = d.lutas.map(function (l) {
          var v = l.vencedor === 1 ? l.a : (l.vencedor === 2 ? l.b : (l.vencedor === 3 ? 'Empate (apostas devolvidas)' : 'Em disputa'));
          var luta = [].concat(mobParte(m, l.a), ' x ', mobParte(m, l.b));
          return [RODADA_NOME[l.rodada] || ('Rodada ' + l.rodada), luta, l.apostas_a + ' x ' + l.apostas_b, v];
        });
        ed.appendChild(gmTable(['Rodada', 'Luta', 'Apostas', 'Vencedor'], rows));
      }
    }
    if (!d.ranking.length) note(rk, 'Ainda não há apostadores no ranking.');
    else rk.appendChild(gmTable(['#', 'Jogador', 'Pontos', 'Acertos / apostas'], d.ranking.map(function (r, i) { return [String(i + 1), r.nome, String(r.pontos), r.acertos + ' / ' + r.apostas]; })));
  }
  if (document.getElementById('guerra-edicao')) { var gmLoad = function () { Promise.all([getJSON('/api/?endpoint=guerra'), mobs()]).then(function (r) { setGuerra(r[0], r[1]); }); }; gmLoad(); setInterval(gmLoad, 30000); }

  // ---------- Invasao de MVP (pagina invasao-mvp.html) ----------
  function setInvasao(d, m) {
    var hi = document.getElementById('invasao-historico'), rk = document.getElementById('invasao-ranking');
    if (!hi || !rk) return;
    hi.textContent = ''; rk.textContent = '';
    function note(box, txt) { var n = document.createElement('p'); n.className = 'note'; n.textContent = txt; box.appendChild(n); }
    if (!d || !d.available) { note(hi, 'Dados indisponíveis no momento. Tente de novo em alguns minutos.'); note(rk, 'Dados indisponíveis no momento.'); return; }
    var fmt = new Intl.DateTimeFormat('pt-BR', { timeZone: C.timezone || 'America/Sao_Paulo', day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit' });
    if (!d.invasoes.length) note(hi, 'Ainda não aconteceu nenhuma invasão.');
    else hi.appendChild(gmTable(['Quando', 'MVP', 'Guerreiros', 'Resultado', 'Golpe final'], d.invasoes.map(function (v) {
      var res = v.status === 'vitoria' ? 'Vitória em ' + Math.floor(v.tempo_s / 60) + 'min' + (v.tempo_s % 60) + 's' : (v.status === 'derrota' ? 'O MVP escapou' : 'Em andamento');
      return [fmt.format(new Date(v.inicio)), mobParte(m, v.boss), String(v.jogadores), res, v.golpe_final || '-'];
    })));
    if (!d.ranking.length) note(rk, 'Ainda não há guerreiros no ranking.');
    else rk.appendChild(gmTable(['#', 'Jogador', 'Vitórias', 'Golpes finais', 'Sobrevivências', 'Participações'], d.ranking.map(function (r, i) {
      return [String(i + 1), r.nome, String(r.vitorias), String(r.golpes_finais), String(r.sobrevivencias), String(r.participacoes)];
    })));
  }
  if (document.getElementById('invasao-historico')) { var ivLoad = function () { Promise.all([getJSON('/api/?endpoint=invasao'), mobs()]).then(function (r) { setInvasao(r[0], r[1]); }); }; ivLoad(); setInterval(ivLoad, 30000); }

  // ---------- Tesouro Perdido (pagina tesouro-perdido.html) ----------
  function setTesouro(d) {
    var hi = document.getElementById('tesouro-historico'), rk = document.getElementById('tesouro-ranking');
    if (!hi || !rk) return;
    hi.textContent = ''; rk.textContent = '';
    function note(box, txt) { var n = document.createElement('p'); n.className = 'note'; n.textContent = txt; box.appendChild(n); }
    if (!d || !d.available) { note(hi, 'Dados indisponíveis no momento. Tente de novo em alguns minutos.'); note(rk, 'Dados indisponíveis no momento.'); return; }
    var fmt = new Intl.DateTimeFormat('pt-BR', { timeZone: C.timezone || 'America/Sao_Paulo', day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit' });
    if (!d.cacadas.length) note(hi, 'Ainda não aconteceu nenhuma caçada.');
    else hi.appendChild(gmTable(['Quando', 'Mapa', 'Resultado', 'Achado por'], d.cacadas.map(function (v) {
      var res = v.status === 'achado' ? 'Achado em ' + Math.floor(v.tempo_s / 60) + 'min' + (v.tempo_s % 60) + 's' : 'Ninguém achou';
      return [fmt.format(new Date(v.inicio)), v.mapa, res, v.achado_por || '-'];
    })));
    if (!d.ranking.length) note(rk, 'Ainda não há caçadores no ranking.');
    else rk.appendChild(gmTable(['#', 'Jogador', 'Vezes em 1º', 'Prêmios'], d.ranking.map(function (r, i) {
      return [String(i + 1), r.nome, String(r.tesouros), String(r.premios)];
    })));
  }
  if (document.getElementById('tesouro-historico')) { var tpLoad = function () { getJSON('/api/?endpoint=tesouro').then(setTesouro); }; tpLoad(); setInterval(tpLoad, 30000); }

  // ---------- Ponto Quente (pagina ponto-quente.html) ----------
  function setPontoQuente(d) {
    var hi = document.getElementById('pq-historico'), rk = document.getElementById('pq-ranking');
    if (!hi || !rk) return;
    hi.textContent = ''; rk.textContent = '';
    function note(box, txt) { var n = document.createElement('p'); n.className = 'note'; n.textContent = txt; box.appendChild(n); }
    if (!d || !d.available) { note(hi, 'Dados indisponíveis no momento. Tente de novo em alguns minutos.'); note(rk, 'Dados indisponíveis no momento.'); return; }
    var fmt = new Intl.DateTimeFormat('pt-BR', { timeZone: C.timezone || 'America/Sao_Paulo', day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit' });
    if (!d.disputas.length) note(hi, 'Ainda não aconteceu nenhuma disputa.');
    else hi.appendChild(gmTable(['Quando', 'Mapa', 'Jogadores', 'Rei do ponto', 'Pontos'], d.disputas.map(function (v) {
      return [fmt.format(new Date(v.inicio)), v.mapa, String(v.jogadores), v.vencedor || 'Ninguém pontuou', v.pontos === null ? '-' : String(v.pontos)];
    })));
    if (!d.ranking.length) note(rk, 'Ainda não há reis no ranking.');
    else rk.appendChild(gmTable(['#', 'Jogador', 'Vitórias', 'Pódios', 'Participações', 'Pontos somados'], d.ranking.map(function (r, i) {
      return [String(i + 1), r.nome, String(r.vitorias), String(r.podios), String(r.participacoes), String(r.pontos_total)];
    })));
  }
  if (document.getElementById('pq-historico')) { var pqLoad = function () { getJSON('/api/?endpoint=pontoquente').then(setPontoQuente); }; pqLoad(); setInterval(pqLoad, 30000); }

  // ---------- Desafio Real (pagina desafio-real.html) ----------
  function setDesafioReal(d, m) {
    var ca = document.getElementById('dr-castelo'), hi = document.getElementById('dr-historico'), rk = document.getElementById('dr-ranking');
    if (!ca || !hi || !rk) return;
    ca.textContent = ''; hi.textContent = ''; rk.textContent = '';
    function note(box, txt) { var n = document.createElement('p'); n.className = 'note'; n.textContent = txt; box.appendChild(n); }
    if (!d || !d.available) { note(ca, 'Dados indisponíveis no momento.'); note(hi, 'Dados indisponíveis no momento. Tente de novo em alguns minutos.'); note(rk, 'Dados indisponíveis no momento.'); return; }
    var fmt = new Intl.DateTimeFormat('pt-BR', { timeZone: C.timezone || 'America/Sao_Paulo', day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit' });
    var p = document.createElement('p');
    var b = document.createElement('b'); b.textContent = d.castelo.nome;
    p.appendChild(document.createTextNode('Castelo da semana: ')); p.appendChild(b);
    p.appendChild(document.createTextNode(d.castelo.guild ? '. Dona atual: ' + d.castelo.guild + '.' : '. Ainda sem dona: a guild que conquistar na próxima WoE passa a ter o Desafio Real.'));
    ca.appendChild(p);
    function dur(s) { return s === null ? '-' : Math.floor(s / 60) + 'min' + (s % 60) + 's'; }
    if (!d.desafios.length) note(hi, 'Ainda não aconteceu nenhum desafio.');
    else hi.appendChild(gmTable(['Quando', 'Castelo', 'Guild', 'MVP', 'Membros', 'Resultado'], d.desafios.map(function (v) {
      return [fmt.format(new Date(v.inicio)), v.castelo, v.guild, mobParte(m, v.boss), String(v.jogadores), v.status === 'vitoria' ? 'Vitória em ' + dur(v.tempo_s) : 'O MVP escapou'];
    })));
    if (!d.ranking.length) note(rk, 'Ainda não há guilds no ranking.');
    else rk.appendChild(gmTable(['#', 'Guild', 'Vitórias', 'Derrotas', 'Melhor tempo'], d.ranking.map(function (r, i) {
      return [String(i + 1), r.guild, String(r.vitorias), String(r.derrotas), dur(r.melhor_tempo_s)];
    })));
  }
  if (document.getElementById('dr-historico')) { var drLoad = function () { Promise.all([getJSON('/api/?endpoint=castelo'), mobs()]).then(function (r) { setDesafioReal(r[0], r[1]); }); }; drLoad(); setInterval(drLoad, 30000); }

  // ---------- Ranking de MVP (pagina ranking-mvp.html) ----------
  // Desenho do personagem: ilustracao feita de cor de cabelo, sexo, classe e se usa chapeu. A estatua no jogo mostra o visual exato.
  var MVP_HAIR = ['#6b4a2b', '#e0c04a', '#c94a4a', '#4a7bd0', '#4aa86b', '#8a5ad0', '#d97fb4', '#2b2b33', '#e8e8ee'];
  var MVP_FAM = { novice: '#9aa4bd', sword: '#c0463c', mage: '#3f6fd0', archer: '#3f9a5c', acolyte: '#e8e2cf', merchant: '#a87a3c', thief: '#6a4a9a', special: '#d0a030' };
  var MVP_ARMA = {
    sword: '<path d="M80 92 L80 40" stroke="#dfe6f5" stroke-width="3"/><path d="M74 92 H86" stroke="#c9a23a" stroke-width="3"/>',
    mage: '<path d="M80 96 L80 42" stroke="#8a5a2b" stroke-width="3"/><circle cx="80" cy="38" r="6" fill="#7fd0ff"/>',
    archer: '<path d="M78 48 Q96 70 78 96" stroke="#8a5a2b" stroke-width="3" fill="none"/><path d="M78 48 L78 96" stroke="#dfe6f5" stroke-width="1"/>',
    acolyte: '<path d="M50 70 V90 M42 78 H58" stroke="#c9a23a" stroke-width="3"/>',
    merchant: '<rect x="68" y="80" width="16" height="14" rx="3" fill="#6b4a1f"/>',
    thief: '<path d="M80 96 L84 70" stroke="#dfe6f5" stroke-width="3"/>',
    special: '<path d="M80 60 l3 7 7 1 -5 5 2 7 -7 -4 -7 4 2 -7 -5 -5 7 -1z" fill="#ffd45c"/>'
  };
  // Personagem real (imagem do jogo, gerada na VPS pelo zrenderer) quando a API manda p.img; senao, o desenho simples.
  function mvpAvatar(p) {
    if (p.img && /^\/api\/\?endpoint=sprite&h=[a-f0-9]{20}$/.test(p.img)) {
      var alt = String(p.class || '').replace(/[<>"&]/g, '');
      return '<img class="sprite-real" src="' + p.img.replace('&', '&amp;') + '" width="160" height="220" alt="Personagem ' + alt + ', como aparece no jogo" decoding="async">';
    }
    return mvpDesenho(p);
  }
  // Se a imagem real nao carregar, troca pelo desenho simples
  function ligaReserva(box, p) {
    var img = box.querySelector('img.sprite-real');
    if (img) img.addEventListener('error', function () { box.innerHTML = mvpDesenho(p); }, { once: true });
  }
  function mvpDesenho(p) {
    var l = p.look, hair = MVP_HAIR[l.hair_color % MVP_HAIR.length] || MVP_HAIR[0], cor = MVP_FAM[p.family] || MVP_FAM.novice, f = l.sex === 'F';
    var s = '<svg viewBox="0 0 100 130" width="120" height="156" role="img" aria-label="Personagem ' + p.class + '" xmlns="http://www.w3.org/2000/svg">';
    s += '<ellipse cx="50" cy="122" rx="30" ry="6" fill="rgba(0,0,0,.35)"/>';
    s += '<rect x="34" y="88" width="12" height="30" rx="4" fill="#2c3354"/><rect x="54" y="88" width="12" height="30" rx="4" fill="#2c3354"/>';
    s += '<rect x="30" y="52" width="40" height="44" rx="10" fill="' + cor + '"/>';
    s += '<rect x="22" y="56" width="10" height="30" rx="5" fill="' + cor + '"/><rect x="68" y="56" width="10" height="30" rx="5" fill="' + cor + '"/>';
    s += (MVP_ARMA[p.family] || '');
    if (f) s += '<path d="M28 34 Q26 66 36 72 L36 40Z M72 34 Q74 66 64 72 L64 40Z" fill="' + hair + '"/>';
    s += '<circle cx="50" cy="34" r="19" fill="#f2cfa5"/>';
    s += '<path d="M30 34 Q30 12 50 13 Q70 12 70 34 Q62 22 50 24 Q38 22 30 34Z" fill="' + hair + '"/>';
    s += '<circle cx="43" cy="37" r="2.2" fill="#2a2a3a"/><circle cx="57" cy="37" r="2.2" fill="#2a2a3a"/><path d="M45 45 Q50 49 55 45" stroke="#a5604a" stroke-width="1.6" fill="none"/>';
    if (l.head_top > 0) s += '<path d="M33 18 L38 4 L45 14 L50 2 L55 14 L62 4 L67 18Z" fill="#e8c24a" stroke="#a8841c" stroke-width="1"/>';
    return s + '</svg>';
  }
  function mvpFig(p, destaque, m) {
    var d = document.createElement('div'); d.className = 'mvp-fig' + (destaque ? ' mvp-fig-' + p.pos : '');
    var medalha = ['', 'moeda-ouro', 'moeda-prata', 'moeda-bronze'][p.pos] || '';
    var av = document.createElement('div'); av.className = 'mvp-av'; av.innerHTML = mvpAvatar(p); ligaReserva(av, p); d.appendChild(av);
    // o MVP que ele mais matou no mes, ao lado do personagem
    if (p.fav) { var fv = mobImg(p.fav, 'mvp-fav'); fv.title = (m && m.porId[p.fav]) || ''; av.appendChild(fv); }
    var n = document.createElement('b');
    if (medalha) { var md = document.createElement('img'); md.className = 'mvp-medalha'; md.src = '/assets/jogo/' + medalha + '.png'; md.width = 24; md.height = 24; md.alt = p.pos + 'º lugar:'; n.appendChild(md); }
    n.appendChild(document.createTextNode(p.name)); d.appendChild(n);
    var c = document.createElement('span'); c.className = 'mvp-cls';
    c.textContent = p.class + (p.level ? ' · nv ' + p.level : '') + (p.guild ? ' · ' + p.guild : ''); d.appendChild(c);
    var k = document.createElement('span'); k.className = 'mvp-k'; k.textContent = p.placar || (p.kills + (p.kills === 1 ? ' MVP' : ' MVPs')); d.appendChild(k);
    if (p.fav && m && m.porId[p.fav]) { var fn = document.createElement('span'); fn.className = 'mvp-cls'; fn.textContent = 'Mais caçado: ' + m.porId[p.fav]; d.appendChild(fn); }
    if (p.premio) { var pr = document.createElement('span'); pr.className = 'mvp-pr'; pr.textContent = 'Prêmio: ' + p.premio; d.appendChild(pr); }
    return d;
  }
  function mvpPodio(box, lista, destaque, m) {
    box.textContent = '';
    var ordem = [1, 2, 3], row = document.createElement('div'); row.className = 'mvp-podio';
    ordem.forEach(function (pos) {
      var p = lista.filter(function (x) { return x.pos === pos; })[0];
      var col = document.createElement('div'); col.className = 'mvp-col mvp-col-' + pos;
      if (p) col.appendChild(mvpFig(p, destaque, m));
      var ped = document.createElement('div'); ped.className = 'mvp-ped'; ped.textContent = pos + 'º'; col.appendChild(ped);
      row.appendChild(col);
    });
    box.appendChild(row);
  }
  // Podio vazio: tres MVPs esperando o primeiro cacador do mes
  function mvpVazio(box, txt) {
    box.textContent = '';
    var row = document.createElement('div'); row.className = 'mvp-podio mvp-vazio';
    [[1, 1039, 'Baphomet'], [2, 1272, 'Dark Lord'], [3, 1511, 'Amon Ra']].forEach(function (x) {
      var col = document.createElement('div'); col.className = 'mvp-col mvp-col-' + x[0];
      var f = document.createElement('div'); f.className = 'mvp-fig';
      var av = document.createElement('div'); av.className = 'mvp-av'; av.appendChild(mobImg(x[1], 'mvp-espera')); f.appendChild(av);
      var b = document.createElement('b'); b.textContent = 'Vaga aberta'; f.appendChild(b);
      col.appendChild(f);
      var ped = document.createElement('div'); ped.className = 'mvp-ped'; ped.textContent = x[0] + 'º'; col.appendChild(ped);
      row.appendChild(col);
    });
    box.appendChild(row);
    var n = document.createElement('p'); n.className = 'note'; n.style.textAlign = 'center'; n.textContent = txt; box.appendChild(n);
  }
  function setMvp(d, mb) {
    var po = document.getElementById('mvp-podio'), rk = document.getElementById('mvp-ranking'), hl = document.getElementById('mvp-hall'), pe = document.getElementById('mvp-periodo');
    if (!po || !rk || !hl) return;
    function note(box, txt) { box.textContent = ''; var n = document.createElement('p'); n.className = 'note'; n.textContent = txt; box.appendChild(n); }
    if (!d || !d.available) { note(po, 'Dados indisponíveis no momento. Tente de novo em alguns minutos.'); note(rk, ''); note(hl, ''); return; }
    if (pe && d.periodo) { var m = d.periodo.split('-'); pe.textContent = m[1] + '/' + m[0]; }
    if (!d.ranking.length) { mvpVazio(po, 'Ninguém matou um MVP neste mês ainda. O primeiro a cair no ranking aparece aqui!'); note(rk, 'Ranking vazio.'); }
    else {
      mvpPodio(po, d.ranking.slice(0, 3), true, mb);
      rk.textContent = '';
      rk.appendChild(gmTable(['#', 'Personagem', 'Classe', 'Guild', 'MVPs mortos', 'Mais caçado'], d.ranking.map(function (r) {
        var fav = r.fav && mb && mb.porId[r.fav] ? [{ t: mb.porId[r.fav], mob: r.fav }] : '-';
        return [String(r.pos), r.name, r.class, r.guild || '-', String(r.kills), fav];
      })));
    }
    if (!d.hall.top.length) note(hl, 'A primeira premiação acontece na virada do mês.');
    else { var h = document.createElement('div'); mvpPodio(h, d.hall.top, false); hl.textContent = ''; var t = document.createElement('p'); t.className = 'note'; t.textContent = 'Período ' + d.hall.periodo; hl.appendChild(t); hl.appendChild(h); }
  }
  if (document.getElementById('mvp-podio')) { var mvpLoad = function () { Promise.all([getJSON('/api/?endpoint=mvp'), mobs()]).then(function (r) { setMvp(r[0], r[1]); }); }; mvpLoad(); setInterval(mvpLoad, 30000); }

  // ---------- Ranking PvP (pagina ranking-pvp.html) ----------
  // Mesmo podio do Ranking de MVP; o placar mostra vitorias e mortes. Dados: /api/?endpoint=pvp.
  function pvpPlacar(p) { p.placar = p.kills + (p.kills === 1 ? ' vitória' : ' vitórias') + ' · ' + p.mortes + (p.mortes === 1 ? ' morte' : ' mortes'); return p; }
  function setPvp(d) {
    var po = document.getElementById('pvp-podio'), rk = document.getElementById('pvp-ranking'), hl = document.getElementById('pvp-hall'), pe = document.getElementById('pvp-periodo');
    if (!po || !rk || !hl) return;
    function note(box, txt) { box.textContent = ''; var n = document.createElement('p'); n.className = 'note'; n.textContent = txt; box.appendChild(n); }
    if (!d || !d.available) { note(po, 'Dados indisponíveis no momento. Tente de novo em alguns minutos.'); note(rk, ''); note(hl, ''); return; }
    if (pe && d.periodo) { var m = d.periodo.split('-'); pe.textContent = m[1] + '/' + m[0]; }
    if (!d.ranking.length) { note(po, 'Ninguém venceu uma luta na arena neste mês ainda. O primeiro a vencer aparece aqui!'); note(rk, 'Ranking vazio.'); }
    else {
      mvpPodio(po, d.ranking.slice(0, 3).map(pvpPlacar), true);
      rk.textContent = '';
      rk.appendChild(gmTable(['#', 'Personagem', 'Classe', 'Guild', 'Vitórias', 'Mortes', 'Maior sequência'], d.ranking.map(function (r) {
        return [String(r.pos), r.name, r.class, r.guild || '-', String(r.kills), String(r.mortes), String(r.seq_max)];
      })));
    }
    if (!d.hall.top.length) note(hl, 'A primeira premiação acontece na virada do mês.');
    else { var h = document.createElement('div'); mvpPodio(h, d.hall.top.map(pvpPlacar), false); hl.textContent = ''; var t = document.createElement('p'); t.className = 'note'; t.textContent = 'Período ' + d.hall.periodo; hl.appendChild(t); hl.appendChild(h); }
  }
  if (document.getElementById('pvp-podio')) { var pvpLoad = function () { getJSON('/api/?endpoint=pvp').then(setPvp); }; pvpLoad(); setInterval(pvpLoad, 30000); }

  // ---------- Rankings (pagina rankings.html) ----------
  // Abas: nivel (com filtro de classe), classes, ricos, corrida. Dados em /api/?endpoint=rankings&tipo=...
  var rkBox = document.getElementById('rk-conteudo');
  if (rkBox) (function () {
    var tabs = Array.prototype.slice.call(document.querySelectorAll('.rk [role="tab"]'));
    var painel = document.getElementById('painel-rk'), filtro = document.getElementById('rk-filtro'), sel = document.getElementById('rk-familia'), desc = document.getElementById('rk-desc');
    var DESC = {
      nivel: 'Os 50 personagens de nível mais alto. Empate: quem tem mais EXP no nível.',
      classes: 'Quantos personagens existem de cada classe (só quem já passou do nível 1).',
      ricos: 'Os 20 personagens com mais zeny na mão (não conta itens nem o armazém).',
      corrida: 'Quem chegou primeiro ao nível 99, na ordem de chegada.'
    };
    var tipo = 'nivel', vez = 0;
    function note(txt) { rkBox.textContent = ''; var n = document.createElement('p'); n.className = 'note'; n.textContent = txt; rkBox.appendChild(n); }
    function quando(iso) { var d = new Date(iso); return isNaN(d) ? '-' : d.toLocaleDateString('pt-BR') + ' ' + d.toLocaleTimeString('pt-BR', { hour: '2-digit', minute: '2-digit' }); }
    function desenha(d) {
      if (!d || !d.available) { note('Dados indisponíveis no momento. Tente de novo em alguns minutos.'); return; }
      if (d.tipo === 'corrida' && !d.ligado) { note('A Corrida ao 99 ainda não está ligada no servidor. Quando for ligada, quem chegar ao 99 a partir daí aparece aqui.'); return; }
      if (!d.rows.length) { note(d.tipo === 'corrida' ? 'Ninguém chegou ao 99 ainda. O primeiro aparece aqui!' : 'Ninguém neste ranking ainda.'); return; }
      rkBox.textContent = '';
      if (d.tipo === 'classes') {
        var max = d.rows[0].count, total = d.rows.reduce(function (a, r) { return a + r.count; }, 0);
        var ul = document.createElement('ul'); ul.className = 'rk-bars';
        d.rows.forEach(function (r) {
          var li = document.createElement('li');
          var n = document.createElement('span'); n.className = 'rk-bar-n'; n.textContent = r.class;
          var b = document.createElement('span'); b.className = 'rk-bar'; var f = document.createElement('i'); f.style.width = Math.max(2, Math.round(r.count / max * 100)) + '%'; b.appendChild(f);
          var q = document.createElement('span'); q.className = 'rk-bar-q'; q.textContent = nf(r.count) + ' (' + Math.round(r.count / total * 100) + '%)';
          li.appendChild(n); li.appendChild(b); li.appendChild(q); ul.appendChild(li);
        });
        rkBox.appendChild(ul); return;
      }
      var heads, rows;
      if (d.tipo === 'nivel') {
        heads = ['#', 'Personagem', 'Classe', 'Nível', 'Guild'];
        rows = d.rows.map(function (r, i) { return [String(i + 1), r.name, r.class, r.level + ' / ' + r.job_level, r.guild || '-']; });
      } else if (d.tipo === 'ricos') {
        heads = ['#', 'Personagem', 'Classe', 'Zeny', 'Guild'];
        rows = d.rows.map(function (r, i) { return [String(i + 1), r.name, r.class, nf(r.zeny) + ' z', r.guild || '-']; });
      } else {
        heads = ['#', 'Personagem', 'Classe ao chegar', 'Quando', 'Guild'];
        rows = d.rows.map(function (r, i) { return [String(i + 1) + 'º', r.name, r.class, quando(r.at), r.guild || '-']; });
      }
      rkBox.appendChild(gmTable(heads, rows));
    }
    function carrega() {
      var v = ++vez, url = '/api/?endpoint=rankings&tipo=' + tipo + (tipo === 'nivel' && sel.value ? '&classe=' + encodeURIComponent(sel.value) : '');
      getJSON(url).then(function (d) { if (v === vez) desenha(d); });   // ignora resposta de uma aba antiga
    }
    function escolhe(t, foco) {
      tabs.forEach(function (b) { var on = b === t; b.setAttribute('aria-selected', on ? 'true' : 'false'); b.tabIndex = on ? 0 : -1; });
      tipo = t.getAttribute('data-tipo'); painel.setAttribute('aria-labelledby', t.id);
      filtro.hidden = tipo !== 'nivel'; desc.textContent = DESC[tipo] || '';
      if (foco) t.focus();
      note('Carregando...'); carrega();
      if (history.replaceState) history.replaceState(null, '', '#' + tipo);
    }
    tabs.forEach(function (t, i) {
      t.addEventListener('click', function () { escolhe(t); });
      t.addEventListener('keydown', function (e) {
        var j = e.key === 'ArrowRight' ? i + 1 : e.key === 'ArrowLeft' ? i - 1 : -1;
        if (j < 0 && e.key !== 'ArrowLeft') return;
        e.preventDefault(); escolhe(tabs[(j + tabs.length) % tabs.length], true);
      });
    });
    sel.addEventListener('change', function () { note('Carregando...'); carrega(); });
    var ini = tabs.filter(function (t) { return '#' + t.getAttribute('data-tipo') === location.hash; })[0] || tabs[0];
    escolhe(ini);
    setInterval(carrega, 60000);
  })();

  // ---------- Mecanicas (pagina servidor.html) ----------
  // Tudo vem de /api/?endpoint=info, lido da configuracao do rAthena. Valor que nao existe no arquivo nao aparece.
  function setMecanicas(d) {
    var box = document.getElementById('mecanicas'); if (!box) return;
    box.textContent = '';
    if (!d || !d.available) {
      var n = document.createElement('p'); n.className = 'note'; n.textContent = 'Não foi possível ler a configuração do servidor agora. Tente de novo em alguns minutos.';
      box.appendChild(n); return;
    }
    function dec(x) { return Number(x).toLocaleString('pt-BR', { maximumFractionDigits: 2 }); }
    var itens = [
      ['Status máximo', d.max_parameter, function (v) { return v; }, 'Para cada atributo (FOR, AGI, VIT, INT, DES, SOR).'],
      ['ASPD máxima', d.max_aspd, function (v) { return v; }, 'Velocidade de ataque mais alta possível.'],
      ['Conjuração instantânea', d.castrate_dex_scale, function (v) { return v + ' DES'; }, 'Com essa destreza, as magias saem sem tempo de conjuração.'],
      ['Perda ao morrer', d.death_penalty_base, function (v) { return dec(v) + '%'; }, d.death_penalty_job != null ? 'Da EXP de base. Na de classe: ' + dec(d.death_penalty_job) + '%.' : 'Da EXP de base.'],
      ['Bônus por atacante', d.exp_bonus_attacker, function (v) { return '+' + v + '%'; }, 'De EXP para cada jogador a mais batendo no mesmo monstro' + (d.exp_bonus_max_attacker ? ' (até ' + d.exp_bonus_max_attacker + ' atacantes).' : '.')],
      ['Grupo: diferença de nível', d.party_share_level, function (v) { return v; }, 'Diferença máxima de nível para dividir a EXP igualmente.'],
      ['Bônus de grupo', d.party_even_share_bonus, function (v) { return '+' + v + '%'; }, 'De EXP por membro, quando o grupo divide a EXP igualmente.'],
      ['EXP de MVP', d.mvp_exp_rate, function (v) { return dec(v) + 'x'; }, 'Bônus de EXP de quem dá o golpe mais forte no MVP.'],
      ['EXP de quests', d.quest_exp_rate, function (v) { return dec(v) + 'x'; }, 'Multiplicador da EXP das missões.'],
      ['Captura de pet', d.pet_catch_rate, function (v) { return dec(v) + 'x'; }, 'Multiplica a chance de domar um monstro com o item de captura.'],
      ['Lealdade do pet', d.pet_friendly_rate, function (v) { return dec(v) + 'x'; }, 'Velocidade com que o bichinho fica amigo.'],
      ['Lealdade do homúnculo', d.homunculus_friendly_rate, function (v) { return dec(v) + 'x'; }, 'Velocidade com que o homúnculo ganha intimidade.']
    ];
    itens.forEach(function (it) {
      if (it[1] == null || (it[0] === 'Bônus de grupo' && !it[1])) return;   // bonus de grupo zerado: nao mostra
      var k = document.createElement('div'); k.className = 'kpi';
      var dt = document.createElement('dt'); dt.textContent = it[0];
      var dd = document.createElement('dd'); dd.textContent = it[2](it[1]);
      var ds = document.createElement('dd'); ds.className = 'kpi-d'; ds.textContent = it[3];
      k.appendChild(dt); k.appendChild(dd); k.appendChild(ds); box.appendChild(k);
    });
  }
  if (document.getElementById('mecanicas')) getJSON('/api/?endpoint=info').then(setMecanicas);

  // ---------- Rodape: zeny em circulacao e hora do servidor (ao vivo) ----------
  // Os destaques (zeny e campeoes) vem de /api/?endpoint=destaques, uma vez por pagina e de novo a cada minuto.
  var destaques = null;
  function carregarDestaques() { destaques = getJSON('/api/?endpoint=destaques'); return destaques; }
  // A home mostra os dois na ficha do servidor (.kpi-foot); nas outras paginas eles ficam numa barra no rodape.
  var copy = document.querySelector('.footer .copy');
  if (copy && !document.querySelector('.js-clock')) {
    var bar = document.createElement('div'); bar.className = 'srv-bar';
    bar.innerHTML = '<span class="srv-item srv-zeny" hidden><span>Zeny em circulação</span> <b class="js-zeny">-</b></span>' +
      '<span class="srv-item"><i class="dot" aria-hidden="true"></i><span>Horário do servidor</span> <b class="js-clock">-</b></span>';
    copy.parentNode.insertBefore(bar, copy);
  }
  if (document.querySelector('.js-clock')) {
    var tz = C.timezone || 'America/Sao_Paulo';
    var tf, df;
    try {
      tf = new Intl.DateTimeFormat('pt-BR', { timeZone: tz, hour: '2-digit', minute: '2-digit', second: '2-digit' });
      df = new Intl.DateTimeFormat('pt-BR', { timeZone: tz, day: '2-digit', month: '2-digit' });
    } catch (e) { tf = null; }
    var tick = function () { if (tf) { var d = new Date(); setText('.js-clock', tf.format(d) + ' · ' + df.format(d) + (tz === 'America/Sao_Paulo' ? ' (Brasília)' : '')); } };
    tick(); setInterval(tick, 1000);
    var setZeny = function (d) {
      if (d && typeof d.zeny === 'number') {
        setText('.js-zeny', nf(d.zeny) + ' z');
        $all('.srv-zeny').forEach(function (el) { el.hidden = false; });
      }
    };
    carregarDestaques().then(setZeny);
    setInterval(function () { carregarDestaques().then(setZeny); }, 60000);
  }

  // ---------- Agenda de eventos (home) ----------
  // Precisa bater com o servidor: rAthena npc/custom/ragnaverse-eventos/eventos_agenda.txt.
  // Horarios em Brasilia (UTC-3, sem horario de verao). Mostra os 3 proximos eventos com contagem regressiva.
  var AGENDA = [
    { n: 'Poring Premiado', b: 'poring-premiado', mob: 1002, h: ['12:00', '22:00'], d: 'Entre 100 Porings falsos, ache o verdadeiro e leve o prêmio.' },
    { n: 'Dice', b: 'dice', mob: 1110, h: ['12:30', '22:30'], d: 'Escolha um número de 1 a 4 a cada rodada. O último que sobrar vence.' },
    { n: 'Corrida dos Porings', b: 'corrida-dos-porings', mob: 1096, h: ['13:00', '23:00'], d: 'Aposte no Poring que vai cruzar a linha de chegada primeiro.' },
    { n: 'Sortudo', b: 'sortudo', mob: 1191, h: ['13:30', '23:30'], d: 'Abra um Baú da Sorte: item, zeny ou azar.' },
    { n: 'Corrida Maluca', b: 'corrida-maluca', mob: 1049, h: ['14:00', '18:00'], d: 'Corrida cheia de armadilhas: os 3 primeiros ganham prêmios.' },
    { n: 'Poring Bomba', b: 'poring-bomba', mob: 1904, h: ['14:30', '18:30'], d: 'Fuja dos Porings Bomba por 5 rodadas. Entre com @bomb.' },
    { n: 'Evento Tarô', b: 'taro', mob: 1120, h: ['15:00', '19:30'], d: 'Tire uma carta do tarô e teste a sua sorte.' },
    { n: 'Arena de Caça', b: 'arena-de-caca', mob: 1023, h: ['15:30'], d: 'Cace os monstros da arena e troque os pontos por itens.' },
    { n: 'MVP vs MVP', b: 'mvp-vs-mvp', mob: 1039, h: ['16:00', '20:00'], d: 'Dois MVPs lutam entre si. Aposte 50.000z em um deles e leve 250.000z se acertar. Entre com @mvpjoin.' },
    { n: 'Devil Square', b: 'devil-square', mob: 1101, h: ['19:00'], d: 'Sobreviva às ondas de monstros e chefes até os baús do tesouro.' }
  ];
  var BRT = -3 * 3600e3, EM_ANDAMENTO = 15 * 60e3;
  var agendaLista = document.getElementById('agenda-lista');
  if (agendaLista) {
    var fmtDia = new Intl.DateTimeFormat('pt-BR', { weekday: 'long', day: '2-digit', month: '2-digit', timeZone: 'America/Sao_Paulo' });
    var pad = function (n) { return (n < 10 ? '0' : '') + n; };
    // proxima vez (em ms UTC) que o horario "HH:MM" de Brasilia acontece, contando o que comecou ha menos de 15 min
    var proxima = function (hhmm, agora) {
      var p = hhmm.split(':'), s = new Date(agora + BRT);
      var t = Date.UTC(s.getUTCFullYear(), s.getUTCMonth(), s.getUTCDate(), +p[0], +p[1], 0) - BRT;
      return t + EM_ANDAMENTO <= agora ? t + 864e5 : t;
    };
    var cards = Array.prototype.slice.call(agendaLista.querySelectorAll('li'), 0, 3);
    var mostrados = '';
    var montar = function () {
      var agora = Date.now(), lista = [];
      AGENDA.forEach(function (ev) {
        var at = Math.min.apply(null, ev.h.map(function (h) { return proxima(h, agora); }));
        lista.push({ ev: ev, at: at });
      });
      lista.sort(function (a, b) { return a.at - b.at; });
      return lista.slice(0, cards.length);
    };
    var tickAgenda = function () {
      var agora = Date.now(), prox = montar();
      var chave = prox.map(function (p) { return p.ev.n + p.at; }).join('|');
      prox.forEach(function (p, i) {
        var li = cards[i], left = p.at - agora;
        if (chave !== mostrados) {
          var h3 = li.querySelector('h3'); h3.textContent = p.ev.n;
          var bn = li.querySelector('.ag-banner');
          if (bn && p.ev.b) { bn.src = '/assets/eventos/' + p.ev.b + '-arte-640.webp'; bn.alt = 'Arte do evento ' + p.ev.n; }
          else if (p.ev.mob) { var mi = document.createElement('img'); mi.className = 'mob-ico'; mi.src = '/assets/jogo/mob/' + p.ev.mob + '.png'; mi.alt = ''; h3.insertBefore(mi, h3.firstChild); }
          li.querySelector('.desc').textContent = p.ev.d;
          var hm = new Date(p.at + BRT);
          li.querySelector('.when').textContent = fmtDia.format(new Date(p.at)) + ', ' + pad(hm.getUTCHours()) + 'h' + (hm.getUTCMinutes() ? pad(hm.getUTCMinutes()) : '') + ' (Brasília)';
        }
        var timer = li.querySelector('.timer');
        timer.hidden = false;
        if (left <= 0) { timer.textContent = 'Em andamento'; return; }
        var h = Math.floor(left / 3600e3), m = Math.floor(left % 3600e3 / 60e3), s = Math.floor(left % 60e3 / 1e3);
        timer.textContent = pad(h) + ':' + pad(m) + ':' + pad(s);
      });
      mostrados = chave;
    };
    tickAgenda(); setInterval(tickAgenda, 1000);
  }

  // Download: link do cliente (preencha CLIENT_URL quando o arquivo estiver publicado)
  var CLIENT_URL = '';
  var CLIENT_HASH = ''; // SHA-256 do arquivo; quando preenchido, aparece a secao "Confira o arquivo"
  var cl = document.getElementById('client-link');
  if (cl && CLIENT_URL) {
    cl.href = CLIENT_URL; cl.removeAttribute('aria-disabled');
    var note = document.getElementById('client-note'); if (note) note.hidden = true;
    var ctag = document.getElementById('client-tag'); if (ctag) ctag.hidden = true;
  }
  var hs = document.getElementById('hash-sec'), hv = document.getElementById('client-hash');
  if (hs && hv && CLIENT_HASH) { hv.textContent = CLIENT_HASH; hs.hidden = false; }

  // Noticias: usa a API; sem resposta, mantem o texto de boas-vindas da pagina
  var newsBox = document.getElementById('news-list');
  if (newsBox) {
    getJSON('/api/?endpoint=news&limit=10').then(function (items) {
      if (!Array.isArray(items) || !items.length) return;
      newsBox.textContent = '';
      items.forEach(function (n) {
        var a = document.createElement('article'); a.className = 'news-item';
        var h = document.createElement('h3'); h.textContent = n.title || '';
        var m = document.createElement('p'); m.className = 'meta';
        var d = n.created_at ? new Date(String(n.created_at).replace(' ', 'T')) : null;
        if (d && !isNaN(d)) { var tm = document.createElement('time'); tm.setAttribute('datetime', d.toISOString().slice(0, 10)); tm.textContent = d.toLocaleDateString('pt-BR'); m.appendChild(tm); if (n.author) m.appendChild(document.createTextNode(' · ' + n.author)); } else { m.textContent = n.author || ''; }
        var p = document.createElement('p'); p.textContent = n.content || '';
        a.appendChild(h); a.appendChild(m); a.appendChild(p); newsBox.appendChild(a);
      });
    });
  }

  // PWA
  if ('serviceWorker' in navigator) window.addEventListener('load', function () { navigator.serviceWorker.register('/sw.js').catch(function () {}); });

  // Busca da Wiki: filtra itens pelo texto
  $all('input[data-filter]').forEach(function (inp) {
    var items = Array.prototype.slice.call(document.querySelectorAll(inp.dataset.filter));
    var secs = inp.dataset.sections ? Array.prototype.slice.call(document.querySelectorAll(inp.dataset.sections)) : [];
    var empty = document.getElementById(inp.dataset.empty);
    var norm = function (t) { return t.toLowerCase().normalize('NFD').replace(/[̀-ͯ]/g, ''); };
    inp.addEventListener('input', function () {
      var q = norm(inp.value.trim()), shown = 0;
      items.forEach(function (el) {
        var hit = !q || norm(el.textContent).indexOf(q) !== -1;
        el.hidden = !hit; if (hit) shown++;
        if (hit && q && el.tagName === 'DETAILS') el.open = true;
      });
      secs.forEach(function (sec) { sec.hidden = !!q && !sec.querySelector('.f-item:not([hidden])'); });
      if (empty) empty.hidden = shown > 0;
    });
  });

  // Pagina de eventos: destaca o proximo horario (Brasilia, UTC-3)
  var agDia = document.getElementById('agenda-dia');
  if (agDia) {
    var agora = new Date(Date.now() - 3 * 3600 * 1000), min = agora.getUTCHours() * 60 + agora.getUTCMinutes();
    var linhas = agDia.querySelectorAll('tbody tr'), prox = null;
    for (var i = 0; i < linhas.length; i++) { if (+linhas[i].getAttribute('data-h') >= min) { prox = linhas[i]; break; } }
    var amanha = false;
    if (!prox && linhas.length) { prox = linhas[0]; amanha = true; }
    if (prox) {
      prox.classList.add('is-next');
      var ap = document.getElementById('agenda-prox');
      if (ap) ap.textContent = 'Próximo: ' + prox.cells[1].textContent.trim() + (amanha ? ', amanhã' : '') + ' às ' + prox.cells[0].textContent.trim() + '.';
    }
  }

  // ---------- Home: Hall dos campeoes (1o do MVP do mes e 1o da Battleground) ----------
  var champs = document.getElementById('campeoes');
  if (champs) {
    var setChamp = function (tipo, p, info, stat) {
      var card = champs.querySelector('[data-champ="' + tipo + '"]'); if (!card || !p) return;
      card.classList.add('has-champ');
      var av = card.querySelector('.champ-av'), novo = mvpAvatar(p);
      if (av.getAttribute('data-av') !== novo) { av.innerHTML = novo; av.setAttribute('data-av', novo); ligaReserva(av, p); } // nao redesenha a cada minuto
      card.querySelector('.champ-name').textContent = p.name;
      card.querySelector('.champ-info').textContent = info;
      card.querySelector('.champ-stat').textContent = stat;
    };
    var montarCampeoes = function (d) {
      var c = d && d.campeoes; if (!c) return;
      if (c.mvp) setChamp('mvp', c.mvp, c.mvp.class + (c.mvp.guild ? ' · ' + c.mvp.guild : ''), nf(c.mvp.kills) + (c.mvp.kills === 1 ? ' MVP derrotado' : ' MVPs derrotados'));
      if (c.bg) setChamp('bg', c.bg, c.bg.class + (c.bg.guild ? ' · ' + c.bg.guild : ''), nf(c.bg.points) + ' pontos · ' + nf(c.bg.win) + (c.bg.win === 1 ? ' vitória' : ' vitórias'));
    };
    (destaques || carregarDestaques()).then(montarCampeoes);
    setInterval(function () { (destaques || carregarDestaques()).then(montarCampeoes); }, 60000);
  }

  // ---------- Home: mural com abas (Noticias, Eventos de hoje, Changelog) ----------
  // Noticias e Changelog: /data/noticias.json (unico arquivo a editar). Eventos de hoje: a lista AGENDA acima.
  var mural = document.querySelector('#novidades .mural');
  if (mural) {
    var tabs = Array.prototype.slice.call(mural.querySelectorAll('[role="tab"]'));
    var ativar = function (t, foco) {
      tabs.forEach(function (b) {
        var on = b === t; b.setAttribute('aria-selected', on ? 'true' : 'false'); b.tabIndex = on ? 0 : -1;
        document.getElementById(b.getAttribute('aria-controls')).hidden = !on;
      });
      if (foco) t.focus();
    };
    tabs.forEach(function (b, k) {
      b.addEventListener('click', function () { ativar(b); });
      b.addEventListener('keydown', function (e) {
        var n = e.key === 'ArrowRight' ? 1 : e.key === 'ArrowLeft' ? -1 : 0;
        if (n) { e.preventDefault(); ativar(tabs[(k + n + tabs.length) % tabs.length], true); }
      });
    });
    var TAG = { noticia: ['Notícia', 'tag-news'], changelog: ['Update', 'tag-update'], evento: ['Evento', 'tag-event'] };
    var linha = function (tipo, titulo, data, link, extra) {
      var e = li('mural-item'), t = document.createElement('span');
      t.className = 'mural-tag ' + TAG[tipo][1]; t.textContent = TAG[tipo][0]; e.appendChild(t);
      var h = document.createElement(link ? 'a' : 'span'); h.className = 'mural-title'; h.textContent = titulo;
      if (link) h.href = link;
      e.appendChild(h);
      var d = document.createElement('span'); d.className = 'mural-date'; d.textContent = data; e.appendChild(d);
      if (extra) e.classList.add(extra);
      return e;
    };
    var vazio = function (ul, txt) { ul.textContent = ''; var e = li('mural-empty'); e.textContent = txt; ul.appendChild(e); };
    var dataBR = function (iso) { var p = String(iso || '').split('-'); return p.length === 3 ? p[2] + '/' + p[1] : ''; };
    getJSON('/data/noticias.json').then(function (d) {
      var itens = d && Array.isArray(d.itens) ? d.itens : null;
      ['noticia', 'changelog'].forEach(function (tipo) {
        var ul = document.getElementById(tipo === 'noticia' ? 'painel-noticias' : 'painel-changelog');
        if (!itens) { vazio(ul, 'Não foi possível carregar o mural agora.'); return; }
        var lista = itens.filter(function (x) { return x.tipo === tipo; }).slice(0, 5);
        if (!lista.length) { vazio(ul, 'Nada por aqui ainda.'); return; }
        ul.textContent = '';
        lista.forEach(function (x) { ul.appendChild(linha(tipo, x.titulo, dataBR(x.data), x.link)); });
      });
    });
    // Eventos de hoje, na ordem do horario (Brasilia), marcando o que ja passou e o que esta acontecendo
    var ulEv = document.getElementById('painel-eventos');
    var montarEventos = function () {
      var agora = new Date(Date.now() + BRT), min = agora.getUTCHours() * 60 + agora.getUTCMinutes(), hoje = [];
      AGENDA.forEach(function (ev) { ev.h.forEach(function (h) { var p = h.split(':'); hoje.push({ n: ev.n, h: h, m: +p[0] * 60 + +p[1] }); }); });
      hoje.sort(function (a, b) { return a.m - b.m; });
      ulEv.textContent = '';
      hoje.forEach(function (x) {
        var fase = min >= x.m + 15 ? 'is-past' : min >= x.m ? 'is-now' : '';
        ulEv.appendChild(linha('evento', x.n, fase === 'is-now' ? 'Agora' : x.h.replace(':', 'h'), '/eventos.html', fase));
      });
    };
    montarEventos(); setInterval(montarEventos, 60000);
  }

  // =====================================================================
  // Pacote de vida: particulas no hero, numeros contando, faixa "Ao vivo",
  // proximo evento no hero, cartoes 3D com brilho e Poring no rodape.
  // Tudo desliga com "reduzir movimento" do sistema.
  // =====================================================================
  var REDUZ = !!(window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches);
  var MOUSE = !!(window.matchMedia && window.matchMedia('(hover: hover) and (pointer: fine)').matches);
  var pad2 = function (n) { return (n < 10 ? '0' : '') + n; };

  // Proxima vez (ms UTC) de um evento da AGENDA, contando o que comecou ha menos de 15 min (horario de Brasilia)
  function proximoEvento(agora) {
    var melhor = null;
    AGENDA.forEach(function (ev) {
      ev.h.forEach(function (hhmm) {
        var p = hhmm.split(':'), s = new Date(agora + BRT);
        var t = Date.UTC(s.getUTCFullYear(), s.getUTCMonth(), s.getUTCDate(), +p[0], +p[1], 0) - BRT;
        if (t + EM_ANDAMENTO <= agora) t += 864e5;
        if (!melhor || t < melhor.at) melhor = { ev: ev, at: t, hhmm: hhmm };
      });
    });
    return melhor;
  }

  // ---------- Numeros contando ao aparecer ----------
  function contar(el, tentativas) {
    if (el.getAttribute('data-contou')) return;
    var txt = (el.textContent || '').trim(), m = txt.match(/^(\d[\d.]*)(.*)$/);
    if (!m) { if ((tentativas || 0) < 15) setTimeout(function () { contar(el, (tentativas || 0) + 1); }, 400); return; }
    var alvo = +m[1].replace(/\./g, ''), suf = m[2];
    el.setAttribute('data-contou', '1');
    if (REDUZ || !alvo) return;
    var t0 = null, dur = alvo > 999 ? 1600 : 1100, escrito = null;
    var passo = function (t) {
      if (escrito !== null && el.textContent !== escrito) return; // a API trocou o valor: para e deixa o novo
      if (t0 === null) t0 = t;
      var k = Math.min(1, (t - t0) / dur), e = 1 - Math.pow(1 - k, 3);
      escrito = nf(Math.round(alvo * e)) + suf; el.textContent = escrito;
      if (k < 1) requestAnimationFrame(passo);
    };
    requestAnimationFrame(passo);
  }
  if ('IntersectionObserver' in window) {
    var ioNum = new IntersectionObserver(function (es) {
      es.forEach(function (e) { if (e.isIntersecting) { ioNum.unobserve(e.target); contar(e.target); } });
    }, { threshold: .6 });
    $all('.kpi dd:not(.kpi-d), .js-zeny, .champ-stat, .js-accounts, .js-chars, .js-guilds').forEach(function (el) { ioNum.observe(el); });
  }

  // ---------- Hero: particulas de magia e profundidade com o mouse ----------
  var hero = document.querySelector('.hero'), fx = document.querySelector('.hero-fx');
  if (hero && fx && fx.getContext && !REDUZ) {
    var g = fx.getContext('2d'), W = 0, H = 0, DPR = Math.min(window.devicePixelRatio || 1, 2), parts = [], visivel = true;
    var CORES = ['255,214,120', '255,178,36', '190,150,255', '140,190,255'];
    var nova = function (inicio) {
      return { x: W * (.3 + Math.random() * .7), y: inicio ? Math.random() * H : H + 10, r: .6 + Math.random() * 2.2,
        vy: .15 + Math.random() * .55, vx: (Math.random() - .5) * .25, a: 0, max: .35 + Math.random() * .55,
        c: CORES[Math.floor(Math.random() * CORES.length)], fase: Math.random() * 6.28 };
    };
    var medir = function () {
      W = hero.clientWidth; H = hero.clientHeight;
      fx.width = W * DPR; fx.height = H * DPR; g.setTransform(DPR, 0, 0, DPR, 0, 0);
      var n = W < 760 ? 14 : 30; parts = []; for (var i = 0; i < n; i++) parts.push(nova(true));
    };
    medir(); window.addEventListener('resize', medir);
    if ('IntersectionObserver' in window) new IntersectionObserver(function (es) { visivel = es[0].isIntersecting; }).observe(hero);
    var ultimo = 0;
    var quadro = function (t) {
      requestAnimationFrame(quadro);
      if (!visivel || document.hidden || t - ultimo < 33) return; // ~30 quadros por segundo bastam para particulas lentas
      ultimo = t;
      g.clearRect(0, 0, W, H);
      parts.forEach(function (p, i) {
        p.y -= p.vy * 2; p.x += (p.vx + Math.sin(t / 1400 + p.fase) * .15) * 2;
        p.a = Math.min(p.max, p.a + .01);
        var fim = p.y < H * .15 ? p.y / (H * .15) : 1, al = p.a * Math.max(0, fim) * (.75 + .25 * Math.sin(t / 300 + p.fase));
        g.fillStyle = 'rgba(' + p.c + ',' + al.toFixed(3) + ')'; g.beginPath(); g.arc(p.x, p.y, p.r, 0, 6.28); g.fill();
        if (p.y < -10) parts[i] = nova(false);
      });
    };
    requestAnimationFrame(quadro);
    if (MOUSE) {
      hero.addEventListener('pointermove', function (e) {
        var r = hero.getBoundingClientRect(), x = (e.clientX - r.left) / r.width - .5, y = (e.clientY - r.top) / r.height - .5;
        fx.style.transform = 'translate(' + (x * 14).toFixed(1) + 'px,' + (y * 10).toFixed(1) + 'px)';
      });
      hero.addEventListener('pointerleave', function () { fx.style.transform = ''; });
    }
  }

  // ---------- Hero: contagem do proximo evento ----------
  var heroNext = document.getElementById('hero-next');
  if (heroNext) {
    var tickHero = function () {
      var agora = Date.now(), p = proximoEvento(agora); if (!p) return;
      var left = p.at - agora;
      heroNext.hidden = false;
      heroNext.classList.toggle('is-now', left <= 0);
      if (left <= 0) {
        heroNext.innerHTML = '<span class="hn-tag">Agora</span> <b></b> está acontecendo. No jogo, digite <code>@eventos ir</code>';
      } else {
        var h = Math.floor(left / 3600e3), m = Math.floor(left % 3600e3 / 60e3), s = Math.floor(left % 60e3 / 1e3);
        heroNext.innerHTML = '<span class="hn-tag">Próximo evento</span> <b></b> em <span class="hn-time"></span>';
        heroNext.querySelector('.hn-time').textContent = pad2(h) + ':' + pad2(m) + ':' + pad2(s);
      }
      heroNext.querySelector('b').textContent = p.ev.n;
    };
    tickHero(); setInterval(tickHero, 1000);
  }

  // ---------- Faixa "Ao vivo" (home): online, proximo evento, drops raros, campeoes e zeny ----------
  var ticker = document.getElementById('ticker');
  if (ticker) {
    var tickerBox = ticker.closest('.ticker');
    var montarTicker = function () {
      Promise.all([getJSON('/api/?endpoint=status'), getJSON('/api/?endpoint=drops&limit=5'), destaques || carregarDestaques()]).then(function (r) {
        var st = r[0], dr = r[1], de = r[2], itens = [];
        if (st && st.online && st.db_ok) itens.push(['ok', nf(st.players_online) + (st.players_online === 1 ? ' jogador' : ' jogadores') + ' em Midgard agora']);
        var p = proximoEvento(Date.now());
        if (p) itens.push(['ev', p.at <= Date.now() ? p.ev.n + ' está acontecendo agora' : 'Próximo evento: ' + p.ev.n + ' às ' + p.hhmm.replace(/:00$/, 'h').replace(':', 'h')]);
        if (dr && dr.available) {
          // drops iguais (mesmo personagem, item e monstro) viram uma linha so: "... (3x)"
          var grupos = [], porChave = {};
          dr.drops.forEach(function (d) {
            var k = d.character + '|' + d.item + '|' + (d.monster || '');
            if (porChave[k]) { porChave[k].n++; return; }
            porChave[k] = { d: d, n: 1 }; grupos.push(porChave[k]);
          });
          grupos.forEach(function (g) { var d = g.d; itens.push(['drop', d.character + ' conseguiu ' + d.item + (d.monster ? ' de ' + d.monster : '') + (g.n > 1 ? ' (' + g.n + 'x)' : ''), d]); });
        }
        var c = de && de.campeoes;
        if (c && c.mvp) itens.push(['champ', c.mvp.name + ' lidera o Ranking de MVP com ' + nf(c.mvp.kills) + (c.mvp.kills === 1 ? ' MVP' : ' MVPs')]);
        if (c && c.bg) itens.push(['champ', c.bg.name + ' lidera a Battleground com ' + nf(c.bg.points) + ' pontos']);
        if (de && typeof de.zeny === 'number') itens.push(['zeny', nf(de.zeny) + ' z em circulação']);
        if (st && st.db_ok && st.peak_online) itens.push(['ok', 'Recorde: ' + nf(st.peak_online) + ' jogadores ao mesmo tempo']);
        // so o proximo evento: ele ja aparece no topo e no quadro de eventos, entao a faixa nao repete
        if (!itens.length || (itens.length === 1 && itens[0][0] === 'ev')) { tickerBox.hidden = true; return; }
        ticker.textContent = '';
        for (var volta = 0; volta < 2; volta++) {
          itens.forEach(function (it) {
            var e = li('tk tk-' + it[0]); e.textContent = it[1];
            var ico = it[2] && it[2].kind !== 'Carta' && itemIcon(it[2]);   // item de MVP: o ícone dele no lugar da carta
            if (ico) { e.classList.add('tk-com-ico'); e.insertBefore(ico, e.firstChild); }
            if (volta) e.setAttribute('aria-hidden', 'true');
            ticker.appendChild(e);
          });
        }
        tickerBox.hidden = false;
        ticker.style.animationDuration = Math.max(20, ticker.scrollWidth / 2 / 55) + 's';
      });
    };
    montarTicker(); setInterval(montarTicker, 60000);
  }

  // ---------- Cartoes: inclinam em 3D e acendem onde o mouse passa ----------
  if (MOUSE && !REDUZ) {
    var TILT = '.card-link, .class-card, .kpi, .journey li, .champ, .benefit, .gallery a';
    var atual = null;
    var solta = function () { if (atual) { atual.style.transform = ''; atual.classList.remove('lit'); atual = null; } };
    var ultimoEv = null, agendado = false, caixa = null;
    var aplica = function () {
      agendado = false;
      var e = ultimoEv, el = e.target.closest && e.target.closest(TILT);
      if (el !== atual) { solta(); caixa = null; }
      if (!el) return;
      if (!caixa) { caixa = el.getBoundingClientRect(); el.classList.add('lit'); } // mede uma vez ao entrar no cartao
      atual = el;
      var x = Math.min(1, Math.max(0, (e.clientX - caixa.left) / caixa.width)), y = Math.min(1, Math.max(0, (e.clientY - caixa.top) / caixa.height));
      el.style.setProperty('--mx', (x * 100).toFixed(1) + '%'); el.style.setProperty('--my', (y * 100).toFixed(1) + '%');
      el.style.transform = 'perspective(900px) rotateX(' + ((.5 - y) * 7).toFixed(2) + 'deg) rotateY(' + ((x - .5) * 9).toFixed(2) + 'deg) translateY(-4px)';
    };
    document.addEventListener('pointermove', function (e) {
      ultimoEv = e;
      if (!agendado) { agendado = true; requestAnimationFrame(aplica); }
    }, { passive: true });
    window.addEventListener('scroll', function () { caixa = null; solta(); }, { passive: true });
    document.addEventListener('pointerleave', solta);
    window.addEventListener('blur', solta);
  }

  // ---------- Poring passeando no rodape ----------
  var rodape = document.querySelector('.footer');
  if (rodape && !REDUZ) {
    var poring = document.createElement('img');
    poring.src = '/assets/slime.webp'; poring.alt = ''; poring.className = 'footer-poring'; poring.width = 120; poring.height = 127;
    poring.setAttribute('aria-hidden', 'true'); poring.loading = 'lazy'; poring.decoding = 'async';
    poring.addEventListener('click', function () { poring.classList.remove('boing'); void poring.offsetWidth; poring.classList.add('boing'); });
    rodape.appendChild(poring);
  }

  // Home: secoes abaixo da dobra entram suavemente ao rolar (respeita "reduzir movimento")
  if (document.getElementById('ficha') && 'IntersectionObserver' in window &&
      !(window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches)) {
    var io = new IntersectionObserver(function (es) {
      es.forEach(function (e) { if (e.isIntersecting) { e.target.classList.add('is-in'); io.unobserve(e.target); } });
    }, { rootMargin: '0px 0px -8% 0px' });
    $all('main > .section').forEach(function (sec) {
      if (sec.getBoundingClientRect().top > window.innerHeight) { sec.classList.add('js-reveal'); io.observe(sec); }
    });
  }
  // Barra fixa do celular (home): aparece depois que os botoes do topo saem da tela
  var dock = document.querySelector('.dock'), heroCta = document.querySelector('.hero-cta');
  if (dock) {
    if (heroCta && 'IntersectionObserver' in window) {
      new IntersectionObserver(function (es) { dock.classList.toggle('is-on', !es[0].isIntersecting && es[0].boundingClientRect.top < 0); }).observe(heroCta);
    } else dock.classList.add('is-on');
  }
})();
