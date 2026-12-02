<?php if (!defined('FLUX_ROOT')) exit; ?>
<link rel="stylesheet" href="/css/flux-wiki.css" type="text/css" />
<div class="wiki">
<p class="wiki-nav"><a href="<?php echo $this->url('wiki') ?>">Guia do servidor</a> · <a href="<?php echo $this->url('wiki','comandos') ?>">Comandos</a> · <a href="<?php echo $this->url('wiki','vip') ?>">VIP</a></p>
<h2>Guia do servidor</h2>
<p class="wiki-lead">Guias para começar a jogar e aproveitar o servidor. Tudo aqui descreve o que o servidor realmente tem.</p>
<div class="wiki-tools">
                <label class="sr-only" for="wiki-q">Buscar na Wiki</label>
                <input class="search" id="wiki-q" type="search" placeholder="Buscar na Wiki: comando, VIP, rates..." autocomplete="off" data-filter=".f-item" data-sections=".f-sec" data-empty="wiki-empty">
                <p class="search-empty" id="wiki-empty" role="status" hidden>Nada encontrado. Tente outra palavra ou veja as perguntas no Discord.</p>
            </div>

            <section class="f-sec" aria-labelledby="guias-t">
                <h2 id="guias-t">Guias</h2>
                <div class="cols cols-3">
                    <a class="card card-link f-item" href="<?php echo $this->url('wiki','comandos') ?>"><h3>Comandos do jogador</h3><p>Os comandos que você pode digitar no chat do jogo: rates, autoloot, informações de itens e monstros e mais.</p></a>
                    <a class="card card-link f-item" href="<?php echo $this->url('wiki','vip') ?>"><h3>VIP</h3><p>O que o VIP dá, quanto vale cada bônus e como ele é ativado.</p></a>
                    <a class="card card-link f-item" href="/#ficha"><h3>Ficha do servidor</h3><p>Modo, rates e versão do cliente. Tudo em uma tabela.</p></a>
                </div>
            </section>

            <section class="f-sec" aria-labelledby="pp-t">
                <h2 id="pp-t">Primeiros passos</h2>
                <ol class="num-steps">
                    <li class="f-item"><h3>Crie a conta</h3><p>Pelo site, com usuário, senha e e-mail.</p></li>
                    <li class="f-item"><h3>Instale o cliente</h3><p>Use a versão 2022-04-06. Veja a página de download.</p></li>
                    <li class="f-item"><h3>Escolha a classe</h3><p>Crie seu personagem e entre em Midgard.</p></li>
                    <li class="f-item"><h3>Digite <code>@commands</code></h3><p>No chat, para ver todos os comandos que você pode usar.</p></li>
                </ol>
            </section>

            <section class="f-sec" aria-labelledby="faq-t">
                <h2 id="faq-t">Perguntas frequentes</h2>
                <div class="faq">
                    <details class="f-item"><summary>Como vejo as rates do servidor?</summary><p>Digite <code>@rates</code> no chat. O servidor mostra as rates de experiência e de drop em vigor.</p></details>
                    <details class="f-item"><summary>Como recebo os itens direto na mochila?</summary><p>Use <code>@autoloot on</code>. Com <code>@alootid +ID</code> você escolhe itens específicos.</p></details>
                    <details class="f-item"><summary>Como descubro de qual monstro vem um item?</summary><p>Digite <code>@whodrops nome do item</code>. Para ver os status e os drops de um monstro, use <code>@mobinfo nome do monstro</code>.</p></details>
                    <details class="f-item"><summary>Como sei onde um monstro aparece?</summary><p>Use <code>@whereis nome do monstro</code>: o servidor lista os mapas onde ele nasce.</p></details>
                    <details class="f-item"><summary>O personagem travou ou ficou fora de posição.</summary><p>Digite <code>@refresh</code> para sincronizar a posição e o estado com o servidor.</p></details>
                    <details class="f-item"><summary>Preciso falar com a equipe dentro do jogo.</summary><p>Use <code>@request sua mensagem</code>. Ela chega para todos os GMs conectados. Se não houver ninguém online, chame no Discord.</p></details>
                </div>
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