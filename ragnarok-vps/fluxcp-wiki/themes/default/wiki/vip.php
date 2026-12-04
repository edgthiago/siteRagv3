<?php if (!defined('FLUX_ROOT')) exit; ?>
<link rel="stylesheet" href="/css/flux-wiki.css" type="text/css" />
<div class="wiki">
<p class="wiki-nav"><a href="<?php echo $this->url('wiki') ?>">Guia do servidor</a> · <a href="<?php echo $this->url('wiki','comandos') ?>">Comandos</a> · <a href="<?php echo $this->url('wiki','vip') ?>">VIP</a> · <a href="<?php echo $this->url('wiki','eventos') ?>">Eventos</a> · <a href="<?php echo $this->url('wiki','battleground') ?>">Battleground</a></p>
<h2>VIP</h2>
<p class="wiki-lead">Jogar é grátis. O VIP é opcional e dá bônus e acesso à Sala VIP.</p>
<section aria-labelledby="ganha-t">
                <h2 id="ganha-t">O que o VIP dá</h2>
                <ul>
                    <li>+50% de EXP de base e de classe e +50% de chance de drop;</li>
                    <li>armazém com 300 espaços a mais (600 no total) e mais vagas de personagem na conta;</li>
                    <li>Sala VIP: curandeira com Bênção e Agilidade, armazém grátis, resetadora e removedor de cartas grátis, refino +10 de todo o equipamento (1.000.000.000 de zeny), estilista, troca de sexo, anunciador para o servidor, lojas e salas para invocar MVP;</li>
                    <li>comando <code>@salavip</code>, que leva você à Sala VIP (fora de PvP, WoE, Batalha Campal e instâncias).</li>
                </ul>
            </section>
<section aria-labelledby="como-t">
                <h2 id="como-t">Como ativar</h2>
                <p>Compre um <strong>Ticket VIP</strong> na Loja de Cash do jogo (botão da loja no canto da tela) e use o ticket no inventário:</p>
                <ul>
                    <li>[1Day] Premium Subscription Box: 1 dia de VIP, 1.000 de cash;</li>
                    <li>[7Day] Premium Subscription Box: 7 dias, 5.000 de cash;</li>
                    <li>[30Day] Premium Subscription Box: 30 dias, 15.000 de cash.</li>
                </ul>
                <p class="note">Usar outro ticket soma os dias ao VIP que você já tem. Ao entrar no jogo, o chat mostra quanto tempo de VIP ainda resta. Para receber cash, fale com a equipe.</p>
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