<?php if (!defined('FLUX_ROOT')) exit; ?>
<link rel="stylesheet" href="/css/flux-wiki.css" type="text/css" />
<div class="wiki">
<p class="wiki-nav"><a href="<?php echo $this->url('wiki') ?>">Guia do servidor</a> · <a href="<?php echo $this->url('wiki','comandos') ?>">Comandos</a> · <a href="<?php echo $this->url('wiki','vip') ?>">VIP</a></p>
<h2>VIP</h2>
<p class="wiki-lead">O VIP é opcional e dá bônus a quem apoia o servidor. Jogar continua grátis.</p>
<section aria-labelledby="bonus-t">
                <h2 id="bonus-t">O que o VIP dá</h2>
                <dl class="kpis">
                    <div class="kpi"><dt>EXP de base</dt><dd>+30%</dd><dd class="kpi-d">Soma à rate do servidor.</dd></div>
                    <div class="kpi"><dt>EXP de classe</dt><dd>+30%</dd><dd class="kpi-d">Soma à rate do servidor.</dd></div>
                    <div class="kpi"><dt>Drop de itens</dt><dd>+10%</dd><dd class="kpi-d">Chance extra de drop.</dd></div>
                    <div class="kpi"><dt>Armazém</dt><dd>+300</dd><dd class="kpi-d">Espaços a mais para guardar itens.</dd></div>
                </dl>
                <p class="kpi-foot"><span>Mostra as rates ao entrar <b>Sim</b></span></p>
                <p class="note">Os bônus de experiência e de drop se somam às rates do servidor. Use <code>@rates</code> no jogo para ver os valores em vigor.</p>
            </section>

            <section aria-labelledby="como-t">
                <h2 id="como-t">Como ativar</h2>
                <ol class="num-steps">
                    <li><h3>Doe</h3><p>Pague pela página de doações.</p></li>
                    <li><h3>Envie o comprovante</h3><p>No Discord, com o seu usuário do jogo.</p></li>
                    <li><h3>A equipe ativa</h3><p>Em até 24 horas o VIP é ativado na sua conta.</p></li>
                    <li><h3>Entre no jogo</h3><p>Faça login de novo para o bônus valer.</p></li>
                </ol>
                <p style="margin-top:20px"><a href="/doacoes.html" class="btn btn-primary">Ver doações</a></p>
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