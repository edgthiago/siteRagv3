/* Cronometro de MVP: o jogador marca a hora em que matou e recebe aviso quando o MVP puder renascer.
 * Dados: data/mvps.json (gerado por ragnarok-vps/gerar-mvps-json.ps1). Marcacoes ficam so neste navegador (localStorage). */
(function () {
  'use strict';
  var KEY = 'rv_mvp_kills', KEY_CFG = 'rv_mvp_cfg';
  var mvps = [], kills = load(KEY, {}), cfg = Object.assign({ antes: 5, som: true }, load(KEY_CFG, {}));
  var avisados = {}; // chave -> {antes:bool, abriu:bool} (so na sessao)
  var $ = function (id) { return document.getElementById(id); };

  function load(k, def) { try { return JSON.parse(localStorage.getItem(k)) || def; } catch (e) { return def; } }
  function save() { localStorage.setItem(KEY, JSON.stringify(kills)); localStorage.setItem(KEY_CFG, JSON.stringify(cfg)); }
  function key(m) { return m.id + '@' + m.mapa; }
  function hhmm(t) { var d = new Date(t); return ('0' + d.getHours()).slice(-2) + ':' + ('0' + d.getMinutes()).slice(-2); }
  function dur(ms) {
    var s = Math.max(0, Math.round(ms / 1000)), h = Math.floor(s / 3600), m = Math.floor(s % 3600 / 60);
    return (h ? h + 'h ' : '') + ('0' + m).slice(-2) + 'min ' + ('0' + s % 60).slice(-2) + 's';
  }
  function esc(s) { return String(s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); }

  function beep() {
    if (!cfg.som) return;
    try {
      var a = new (window.AudioContext || window.webkitAudioContext)(), o = a.createOscillator(), g = a.createGain();
      o.connect(g); g.connect(a.destination); o.frequency.value = 880; g.gain.value = .15;
      o.start(); o.stop(a.currentTime + .35);
    } catch (e) {}
  }
  function avisar(titulo, texto) {
    beep();
    if (window.Notification && Notification.permission === 'granted') {
      try { new Notification(titulo, { body: texto, icon: '/assets/icon-180.png?v=2', tag: titulo }); } catch (e) {}
    }
    var t = $('mt-toast');
    if (t) { t.textContent = titulo + ' - ' + texto; t.hidden = false; clearTimeout(avisar.t); avisar.t = setTimeout(function () { t.hidden = true; }, 15000); }
  }

  function render() {
    var now = Date.now(), q = ($('mt-busca').value || '').toLowerCase(), so = $('mt-so-marcados').checked;
    var itens = mvps.filter(function (m) {
      return (!q || (m.nome + ' ' + m.mapa).toLowerCase().indexOf(q) >= 0) && (!so || kills[key(m)]);
    }).map(function (m) {
      var k = kills[key(m)], ini = k ? k + m.min * 60000 : null, fim = k ? ini + m.var * 60000 : null;
      return { m: m, k: k, ini: ini, fim: fim };
    });
    itens.sort(function (a, b) { // marcados primeiro (os mais proximos), depois por nome
      if (a.k && b.k) return a.ini - b.ini;
      if (a.k) return -1; if (b.k) return 1;
      return a.m.nome.localeCompare(b.m.nome) || a.m.mapa.localeCompare(b.m.mapa);
    });
    var html = itens.map(function (x) {
      var m = x.m, kk = key(m), st, cls = '';
      if (!x.k) st = '<span class="mt-off">Sem marcação</span>';
      else if (now < x.ini) st = 'Abre em <b>' + dur(x.ini - now) + '</b><br><small>janela ' + hhmm(x.ini) + ' - ' + hhmm(x.fim) + '</small>';
      else if (now <= x.fim) { cls = ' mt-open'; st = '<b>Pode ter nascido!</b><br><small>até ' + hhmm(x.fim) + ' (' + dur(x.fim - now) + ')</small>'; }
      else { cls = ' mt-late'; st = '<b>Já devia ter nascido</b><br><small>desde ' + hhmm(x.ini) + '</small>'; }
      return '<tr class="mt-row' + cls + '"><td><a class="mt-mvp" href="/fluxcp/?module=monster&amp;action=view&amp;id=' + m.id + '"><img class="mob-ico" src="/assets/jogo/mob/' + m.id + '.png" alt="" loading="lazy"><b>' + esc(m.nome) + '</b></a></td>' +
        '<td><code>' + esc(m.mapa) + '</code></td><td>' + m.min + (m.var ? '-' + (m.min + m.var) : '') + ' min</td><td>' + st + '</td>' +
        '<td class="mt-acts"><button type="button" class="btn btn-primary btn-sm" data-a="agora" data-k="' + kk + '">Matei agora</button> ' +
        '<button type="button" class="btn btn-ghost btn-sm" data-a="hora" data-k="' + kk + '">Outra hora</button>' +
        (x.k ? ' <button type="button" class="btn btn-ghost btn-sm" data-a="limpar" data-k="' + kk + '" aria-label="Remover marcação">✕</button>' : '') + '</td></tr>';
    }).join('');
    $('mt-corpo').innerHTML = html || '<tr><td colspan="5" class="note">Nenhum MVP encontrado.</td></tr>';
  }

  function checar() {
    var now = Date.now();
    mvps.forEach(function (m) {
      var k = kills[key(m)]; if (!k) return;
      var ini = k + m.min * 60000, a = avisados[key(m) + k] || (avisados[key(m) + k] = {});
      if (!a.antes && cfg.antes > 0 && now >= ini - cfg.antes * 60000 && now < ini) {
        a.antes = true; avisar(m.nome + ' nasce em ' + cfg.antes + ' min', m.mapa + ' - janela abre às ' + hhmm(ini));
      }
      if (!a.abriu && now >= ini && now <= ini + (m.var + 30) * 60000) {
        a.abriu = true; avisar(m.nome + ' pode ter nascido!', m.mapa + ' - vá matar agora');
      }
    });
  }

  function marcar(k, t) { kills[k] = t; save(); render(); checar(); }

  function init(lista) {
    mvps = lista;
    $('mt-corpo').addEventListener('click', function (e) {
      var b = e.target.closest('button[data-a]'); if (!b) return;
      var k = b.getAttribute('data-k'), a = b.getAttribute('data-a');
      if (a === 'agora') marcar(k, Date.now());
      else if (a === 'limpar') { delete kills[k]; save(); render(); }
      else if (a === 'hora') {
        var v = prompt('Que horas você matou? (HH:MM, horário do seu aparelho; se for depois de agora conto como ontem)', hhmm(Date.now()));
        var r = v && /^(\d{1,2}):(\d{2})$/.exec(v.trim()); if (!r || +r[1] > 23 || +r[2] > 59) { if (v) alert('Hora inválida. Use HH:MM, por exemplo 14:35.'); return; }
        var d = new Date(); d.setHours(+r[1], +r[2], 0, 0); if (d.getTime() > Date.now()) d.setDate(d.getDate() - 1);
        marcar(k, d.getTime());
      }
    });
    $('mt-busca').addEventListener('input', render);
    $('mt-so-marcados').addEventListener('change', render);
    $('mt-antes').value = String(cfg.antes); $('mt-som').checked = cfg.som;
    $('mt-antes').addEventListener('change', function () { cfg.antes = +this.value; save(); });
    $('mt-som').addEventListener('change', function () { cfg.som = this.checked; save(); if (cfg.som) beep(); });
    $('mt-limpar-tudo').addEventListener('click', function () { if (confirm('Apagar todas as marcações?')) { kills = {}; save(); render(); } });
    var bn = $('mt-notif');
    function estado() {
      if (!window.Notification) { bn.textContent = 'Este navegador não tem notificações'; bn.disabled = true; return; }
      bn.textContent = Notification.permission === 'granted' ? 'Notificações ativas ✓' : Notification.permission === 'denied' ? 'Notificações bloqueadas no navegador' : 'Ativar notificações';
      bn.disabled = Notification.permission !== 'default';
    }
    bn.addEventListener('click', function () { Notification.requestPermission().then(estado); });
    estado(); render(); checar();
    setInterval(function () { render(); checar(); }, 1000);
  }

  fetch('/data/mvps.json', { cache: 'no-cache' }).then(function (r) { return r.json(); }).then(init)
    .catch(function () { $('mt-corpo').innerHTML = '<tr><td colspan="5" class="note">Não consegui carregar a lista de MVPs. Tente recarregar a página.</td></tr>'; });
})();
