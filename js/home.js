/* RagnaVerse — efeitos da home: partículas, parallax, tilt, contadores, datas de eventos */
(function () {
  'use strict';
  var reduce = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  // Partículas flutuantes (brilhos mágicos)
  var cv = document.getElementById('hero-particles');
  if (cv && !reduce) {
    var ctx = cv.getContext('2d'), W, H, ps = [], hero = cv.parentElement, running = false, looping = false;
    function size() { W = cv.width = hero.offsetWidth; H = cv.height = hero.offsetHeight; }
    function mk() { return { x: Math.random() * W, y: H + Math.random() * 50, r: Math.random() * 2.2 + .6,
      v: Math.random() * .6 + .2, d: Math.random() * 2 * Math.PI, c: ['#fbbf24', '#ec4899', '#22d3ee', '#fff'][Math.floor(Math.random() * 4)] }; }
    size(); window.addEventListener('resize', size);
    var n = window.innerWidth < 700 ? 35 : 80;
    for (var i = 0; i < n; i++) { var p = mk(); p.y = Math.random() * H; ps.push(p); }
    new IntersectionObserver(function (e) { running = e[0].isIntersecting; if (running && !looping) loop(); }).observe(hero);
    function loop() {
      if (!running) { looping = false; return; }
      looping = true;
      ctx.clearRect(0, 0, W, H);
      ps.forEach(function (p, i) {
        p.y -= p.v; p.d += .02; p.x += Math.sin(p.d) * .5;
        if (p.y < -10) ps[i] = mk();
        ctx.globalAlpha = .75; ctx.fillStyle = p.c; ctx.shadowColor = p.c; ctx.shadowBlur = 12;
        ctx.beginPath(); ctx.arc(p.x, p.y, p.r, 0, 6.283); ctx.fill();
      });
      requestAnimationFrame(loop);
    }
  }

  // Parallax por scroll
  var layers = document.querySelectorAll('[data-speed]');
  if (layers.length && !reduce) {
    var tick = false;
    window.addEventListener('scroll', function () {
      if (tick) return; tick = true;
      requestAnimationFrame(function () {
        var y = window.scrollY;
        if (y < window.innerHeight * 1.2) layers.forEach(function (l) { l.style.transform = 'translate3d(0,' + (y * l.dataset.speed) + 'px,0)'; });
        tick = false;
      });
    }, { passive: true });
  }

  // Tilt 3D + brilho que segue o mouse
  document.querySelectorAll('.glow-card').forEach(function (c) {
    c.addEventListener('mousemove', function (e) {
      var r = c.getBoundingClientRect(), x = (e.clientX - r.left) / r.width, y = (e.clientY - r.top) / r.height;
      c.style.setProperty('--mx', x * 100 + '%'); c.style.setProperty('--my', y * 100 + '%');
      if (!reduce) c.style.transform = 'perspective(700px) rotateX(' + ((.5 - y) * 10) + 'deg) rotateY(' + ((x - .5) * 12) + 'deg) translateZ(6px)';
    });
    c.addEventListener('mouseleave', function () { c.style.transform = ''; });
  });

  // Revelar ao rolar
  var io = new IntersectionObserver(function (es) {
    es.forEach(function (e) {
      if (!e.isIntersecting) return;
      var el = e.target; el.classList.add('show'); io.unobserve(el);
      el.addEventListener('transitionend', function done(t) {
        if (t.propertyName !== 'opacity') return;
        el.style.transitionDelay = ''; el.classList.add('done'); el.removeEventListener('transitionend', done);
      });
    });
  }, { threshold: .12 });
  document.querySelectorAll('.reveal').forEach(function (el, i) { el.style.transitionDelay = (i % 4) * 90 + 'ms'; io.observe(el); });

  // Contadores animados (data-count)
  var co = new IntersectionObserver(function (es) {
    es.forEach(function (e) {
      if (!e.isIntersecting) return; co.unobserve(e.target);
      var el = e.target, to = +el.dataset.count, suf = el.dataset.suffix || '', t0 = performance.now();
      (function step(t) {
        var k = Math.min((t - t0) / 1400, 1);
        el.textContent = Math.round(to * (1 - Math.pow(1 - k, 3))).toLocaleString('pt-BR') + suf;
        if (k < 1) requestAnimationFrame(step);
      })(t0);
    });
  });
  document.querySelectorAll('[data-count]').forEach(function (el) { co.observe(el); });

  // Eventos: próxima ocorrência em horário de Brasília (UTC-3, sem horário de verão)
  var BRT = -3 * 3600e3;
  function next(dow, hour) {
    var now = Date.now(), s = new Date(now + BRT);
    var t = Date.UTC(s.getUTCFullYear(), s.getUTCMonth(), s.getUTCDate(), hour, 0, 0);
    var add = (dow - s.getUTCDay() + 7) % 7;
    if (add === 0 && t <= now + BRT) add = 7;
    return new Date(t + add * 864e5 - BRT);
  }
  var fmt = new Intl.DateTimeFormat('pt-BR', { weekday: 'long', day: '2-digit', month: '2-digit', timeZone: 'America/Sao_Paulo' });
  var events = [];
  function apply(ev) {
    var d = next(ev.dow, ev.hour); ev.at = d.getTime();
    if (ev.timer) { ev.timer.setAttribute('data-date', d.toISOString()); ev.timer.style.color = ''; }
    if (ev.when) ev.when.textContent = fmt.format(d) + ' — ' + ev.hour + 'h (horário de Brasília)';
  }
  document.querySelectorAll('[data-dow]').forEach(function (el) {
    events.push({ dow: +el.dataset.dow, hour: +el.dataset.hour, timer: el.querySelector('.timer'), when: el.querySelector('.when') });
  });
  var cd = document.getElementById('countdown-timer');
  if (cd) { cd.classList.add('timer'); events.push({ dow: 6, hour: 18, timer: cd, when: null }); }
  events.forEach(apply);
  // Depois de 2h do início, passa para a próxima semana (página aberta por dias não fica presa em "Em andamento")
  setInterval(function () { events.forEach(function (ev) { if (Date.now() > ev.at + 2 * 3600e3) apply(ev); }); }, 1000);

  // Discord: link único configurável
  var DISCORD = 'https://discord.gg/ragnaverse';
  document.querySelectorAll('.discord-link').forEach(function (a) { a.href = DISCORD; a.target = '_blank'; a.rel = 'noopener'; });
})();
