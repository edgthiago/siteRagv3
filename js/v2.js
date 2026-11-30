/* RagnaVerse v2 — status ao vivo, agenda de eventos, menu e PIX */
(function () {
  'use strict';
  var DISCORD = 'https://discord.gg/ragnaverse';
  var PIX = 'ragna.verse@pix.com';

  // Menu no celular
  var btn = document.querySelector('.menu-btn'), nav = document.getElementById('nav');
  if (btn && nav) {
    btn.addEventListener('click', function () {
      var open = nav.classList.toggle('open');
      btn.setAttribute('aria-expanded', open ? 'true' : 'false');
    });
    nav.addEventListener('click', function (e) { if (e.target.tagName === 'A') { nav.classList.remove('open'); btn.setAttribute('aria-expanded', 'false'); } });
  }

  // Link do Discord
  document.querySelectorAll('.js-discord').forEach(function (a) { a.href = DISCORD; a.target = '_blank'; a.rel = 'noopener'; });

  // Status ao vivo (API do servidor)
  function setStatus(d) {
    var on = !!(d && d.online);
    document.querySelectorAll('.js-live').forEach(function (el) { el.classList.toggle('is-online', on); });
    document.querySelectorAll('.js-state').forEach(function (el) { el.textContent = on ? 'Servidor online' : 'Servidor indisponível'; });
    document.querySelectorAll('.js-players').forEach(function (el) { el.textContent = on ? Number(d.players_online || 0).toLocaleString('pt-BR') : '-'; });
    document.querySelectorAll('.js-accounts').forEach(function (el) { el.textContent = on ? Number(d.total_accounts || 0).toLocaleString('pt-BR') : '-'; });
  }
  function loadStatus() {
    fetch('/api/?endpoint=status').then(function (r) { return r.ok ? r.json() : null; })
      .then(setStatus).catch(function () { setStatus(null); });
  }
  loadStatus(); setInterval(loadStatus, 60000);

  // Agenda: próxima ocorrência em horário de Brasília (UTC-3, sem horário de verão)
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
  document.querySelectorAll('[data-dow]').forEach(function (li) {
    var ev = { li: li, dow: +li.dataset.dow, hour: +li.dataset.hour, when: li.querySelector('.when'), timer: li.querySelector('.timer') };
    ev.at = next(ev.dow, ev.hour);
    events.push(ev);
  });
  // Evento mais próximo primeiro
  events.sort(function (a, b) { return a.at - b.at; });
  events.forEach(function (ev) { ev.li.parentNode.appendChild(ev.li); });
  function pad(n) { return (n < 10 ? '0' : '') + n; }
  function tick() {
    events.forEach(function (ev) {
      var left = ev.at - Date.now();
      if (left < -2 * 3600e3) { ev.at = next(ev.dow, ev.hour); left = ev.at - Date.now(); }
      if (ev.when) ev.when.textContent = fmt.format(new Date(ev.at)) + ', ' + ev.hour + 'h (Brasília)';
      if (!ev.timer) return;
      if (left <= 0) { ev.timer.textContent = 'Em andamento'; return; }
      var d = Math.floor(left / 864e5), h = Math.floor(left % 864e5 / 3600e3), m = Math.floor(left % 3600e3 / 60e3), s = Math.floor(left % 60e3 / 1e3);
      ev.timer.textContent = (d ? d + 'd ' : '') + pad(h) + ':' + pad(m) + ':' + pad(s);
    });
  }
  tick(); setInterval(tick, 1000);

  // Copiar chave PIX
  var pixBtn = document.getElementById('copy-pix');
  if (pixBtn) pixBtn.addEventListener('click', function () {
    function ok() { pixBtn.textContent = 'Chave copiada'; setTimeout(function () { pixBtn.textContent = 'Copiar chave'; }, 2200); }
    if (navigator.clipboard) navigator.clipboard.writeText(PIX).then(ok, ok); else ok();
  });

  // Download: link do cliente (preencha CLIENT_URL quando o arquivo estiver publicado)
  var CLIENT_URL = '';
  var CLIENT_HASH = ''; // SHA-256 do arquivo; quando preenchido, aparece a seção "Confira o arquivo"
  var cl = document.getElementById('client-link');
  if (cl && CLIENT_URL) {
    cl.href = CLIENT_URL; cl.removeAttribute('aria-disabled');
    var note = document.getElementById('client-note'); if (note) note.hidden = true;
  }
  var hs = document.getElementById('hash-sec'), hv = document.getElementById('client-hash');
  if (hs && hv && CLIENT_HASH) { hv.textContent = CLIENT_HASH; hs.hidden = false; }

  // Notícias: usa a API; sem resposta, mantém o texto de boas-vindas da página
  var newsBox = document.getElementById('news-list');
  if (newsBox) {
    fetch('/api/?endpoint=news&limit=10').then(function (r) { return r.ok ? r.json() : []; }).then(function (items) {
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
    }).catch(function () {});
  }

  // PWA
  if ('serviceWorker' in navigator) window.addEventListener('load', function () { navigator.serviceWorker.register('/sw.js').catch(function () {}); });

  // Busca da Wiki: filtra itens pelo texto
  document.querySelectorAll('input[data-filter]').forEach(function (inp) {
    var items = Array.prototype.slice.call(document.querySelectorAll(inp.dataset.filter));
    var secs = inp.dataset.sections ? Array.prototype.slice.call(document.querySelectorAll(inp.dataset.sections)) : [];
    var empty = document.getElementById(inp.dataset.empty);
    var norm = function (t) { return t.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, ''); };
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
