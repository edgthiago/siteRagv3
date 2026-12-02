/* RagnaVerse v2 — status ao vivo, numeros, top 5, agenda (desligada), menu e downloads.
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

  function getJSON(url) { return fetch(url).then(function (r) { return r.ok ? r.json() : null; }).catch(function () { return null; }); }
  function load() {
    getJSON('/api/?endpoint=status').then(setStatus);
    if (document.getElementById('top-players')) getJSON('/api/?endpoint=top').then(setTop);
  }
  setState('loading');
  load(); setInterval(load, 30000);

  // ---------- Hora do servidor (rodape) ----------
  var copy = document.querySelector('.footer .copy');
  if (copy) {
    var tz = C.timezone || 'America/Sao_Paulo', p = document.createElement('p'); p.className = 'srv-time';
    copy.parentNode.appendChild(p);
    var tf;
    try { tf = new Intl.DateTimeFormat('pt-BR', { timeZone: tz, day: '2-digit', month: '2-digit', year: 'numeric', hour: '2-digit', minute: '2-digit' }); } catch (e) { tf = null; }
    var tick = function () { if (tf) p.textContent = 'Horário do servidor: ' + tf.format(new Date()) + (tz === 'America/Sao_Paulo' ? ' (Brasília)' : ''); };
    tick(); setInterval(tick, 30000);
  }

  // ---------- Agenda (hoje desligada na home: ver comentario em index.html) ----------
  // Mantida para quando a secao for reativada. Horarios em Brasilia (UTC-3, sem horario de verao).
  var BRT = -3 * 3600e3;
  function next(dow, hour) {
    var now = Date.now(), s = new Date(now + BRT);
    var t = Date.UTC(s.getUTCFullYear(), s.getUTCMonth(), s.getUTCDate(), hour, 0, 0);
    var add = (dow - s.getUTCDay() + 7) % 7;
    if (add === 0 && t <= now + BRT) add = 7;
    return t + add * 864e5 - BRT;
  }
  var fmt = new Intl.DateTimeFormat('pt-BR', { weekday: 'long', day: '2-digit', month: '2-digit', timeZone: 'America/Sao_Paulo' });
  var events = [];
  $all('[data-dow]').forEach(function (el) {
    var ev = { li: el, dow: +el.dataset.dow, hour: +el.dataset.hour, when: el.querySelector('.when'), timer: el.querySelector('.timer') };
    ev.at = next(ev.dow, ev.hour);
    events.push(ev);
  });
  if (events.length) {
    events.sort(function (a, b) { return a.at - b.at; });
    events.forEach(function (ev) { ev.li.parentNode.appendChild(ev.li); });
    var pad = function (n) { return (n < 10 ? '0' : '') + n; };
    var tickAgenda = function () {
      events.forEach(function (ev) {
        var left = ev.at - Date.now();
        if (left < -2 * 3600e3) { ev.at = next(ev.dow, ev.hour); left = ev.at - Date.now(); }
        if (ev.when) ev.when.textContent = fmt.format(new Date(ev.at)) + ', ' + ev.hour + 'h (Brasília)';
        if (!ev.timer) return;
        if (left <= 0) { ev.timer.textContent = 'Em andamento'; return; }
        var d = Math.floor(left / 864e5), h = Math.floor(left % 864e5 / 3600e3), m = Math.floor(left % 3600e3 / 60e3), s = Math.floor(left % 60e3 / 1e3);
        ev.timer.textContent = (d ? d + 'd ' : '') + pad(h) + ':' + pad(m) + ':' + pad(s);
      });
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
        m.textContent = [d && !isNaN(d) ? d.toLocaleDateString('pt-BR') : '', n.author || ''].filter(Boolean).join(' · ');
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
})();
