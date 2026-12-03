<?php if (!defined('FLUX_ROOT')) exit; ?>
<link rel="stylesheet" href="/css/flux-wiki.css" type="text/css" />
<div class="wiki">
<p class="wiki-nav"><a href="<?php echo $this->url('wiki') ?>">Guia do servidor</a> · <a href="<?php echo $this->url('wiki','comandos') ?>">Comandos</a> · <a href="<?php echo $this->url('wiki','vip') ?>">VIP</a> · <a href="<?php echo $this->url('wiki','battleground') ?>">Battleground</a></p>
<h2>VIP</h2>
<p class="wiki-lead">O VIP ainda não está ativo no servidor. Jogar é grátis.</p>
<section aria-labelledby="sit-t">
                <h2 id="sit-t">Situação do VIP</h2>
                <p class="note">O sistema de VIP ainda não foi ativado neste servidor: nenhuma conta recebe bônus de VIP e não há como ativá-lo hoje. Se isso mudar, avisamos nas Notícias e esta página passa a mostrar o que o VIP dá e como ativar.</p>
            </section>
</div>
<script>
(function () {
  var q = document.querySelector('.wiki .search'); if (!q) return;
  var items = document.querySelectorAll(q.getAttribute('data-filter')), secs = q.getAttribute('data-sections') ? document.querySelectorAll(q.getAttribute('data-sections')) : [], empty = document.getElementById(q.getAttribute('data-empty'));
  q.addEventListener('input', function () {
    var v = q.value.trim().toLowerCase(), n = 0;
    items.forEach(function (el) { var ok = !v || el.textContent.toLowerCase().indexOf(v) > -1; el.hidden = !ok; if (ok) n++; });
    secs.forEach(function (s) { s.hidden = !!v && !s.querySelector('.f-item:not([hidden])'); });
    if (empty) empty.hidden = n > 0;
  });
})();
</script>