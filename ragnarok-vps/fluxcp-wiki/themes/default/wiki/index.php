<?php if (!defined('FLUX_ROOT')) exit; ?>
<link rel="stylesheet" href="/css/flux-wiki.css" type="text/css" />
<div class="wiki">
<p class="wiki-nav"><a href="<?php echo $this->url('wiki') ?>">Guia do servidor</a> · <a href="<?php echo $this->url('wiki','comandos') ?>">Comandos</a> · <a href="<?php echo $this->url('wiki','vip') ?>">VIP</a> · <a href="<?php echo $this->url('wiki','eventos') ?>">Eventos</a> · <a href="<?php echo $this->url('wiki','battleground') ?>">Battleground</a></p>
<h2>Guia do servidor</h2>
<p class="wiki-lead">Guias para começar a jogar e aproveitar o servidor. Tudo aqui descreve o que o servidor realmente tem.</p>
<div class="wiki-tools">
                <label class="sr-only" for="wiki-q">Buscar na Wiki</label>
                <input class="search" id="wiki-q" type="search" placeholder="Buscar na Wiki: comando, VIP, rates..." autocomplete="off" data-filter=".f-item" data-sections=".f-sec" data-empty="wiki-empty">
                <p class="search-empty" id="wiki-empty" role="status" hidden>Nada encontrado. Tente outra palavra.</p>
            </div>

            <section class="f-sec" aria-labelledby="guias-t">
                <h2 id="guias-t">Guias</h2>
                <div class="cols cols-3">
                    <a class="card card-link f-item" href="<?php echo $this->url('wiki','comandos') ?>"><h3>Comandos do jogador</h3><p>Os comandos do chat: o que todo jogador pode usar e o que é exclusivo de contas Super Player.</p></a>
                    <a class="card card-link f-item" href="<?php echo $this->url('wiki','vip') ?>"><h3>VIP</h3><p>O que o VIP dá e como ativar.</p></a>
                    <a class="card card-link f-item" href="<?php echo $this->url('wiki','battleground') ?>"><h3>Battleground</h3><p>Arenas em time contra time: como entrar, os modos, os prêmios e os comandos.</p></a>
                    <a class="card card-link f-item" href="/servidor.html"><h3>Ficha do servidor</h3><p>Modo, rates e mecânicas (status e ASPD máximos, perda ao morrer...), lidos do servidor.</p></a>
                    <a class="card card-link f-item" href="<?php echo $this->url('map') ?>#onde-upar"><h3>Onde upar</h3><p>Digite o seu nível e veja os mapas com mais monstros da sua faixa.</p></a>
                    <a class="card card-link f-item" href="/rankings.html"><h3>Rankings</h3><p>Maiores níveis por classe, classes mais jogadas, mais ricos e Corrida ao 99.</p></a>
                    <a class="card card-link f-item" href="/ranking-pvp.html#pvp-c"><h3>Arena PvP</h3><p>Como entrar (<code>@arena</code>), as duas arenas, o que conta no ranking e os prêmios do Top 3.</p></a>
                    <a class="card card-link f-item" href="<?php echo $this->url('wiki','eventos') ?>"><h3>Eventos</h3><p>Os dez eventos automáticos: horários, como entrar, prêmios e a Loja de Eventos.</p></a>
                </div>
            </section>

            <section class="f-sec" aria-labelledby="pp-t">
                <h2 id="pp-t">Primeiros passos</h2>
                <ol class="num-steps">
                    <li class="f-item"><h3>Crie a conta</h3><p>Pelo botão <a href="<?php echo $this->url('account','create') ?>">Criar conta</a>, com usuário, senha e e-mail.</p></li>
                    <li class="f-item"><h3>Instale o cliente</h3><p>Use a versão 2022-04-06. Veja a página de <a href="/download.html">Download</a>.</p></li>
                    <li class="f-item"><h3>Crie o personagem</h3><p>Entre com a sua conta, escolha o visual e o nome e comece como Aprendiz.</p></li>
                    <li class="f-item"><h3>Vire a primeira classe</h3><p>Com nível de classe 10, faça a mudança para a primeira classe. Veja as <a href="/#classes">classes</a> antes de escolher.</p></li>
                    <li class="f-item"><h3>Descubra onde upar</h3><p>Em <a href="<?php echo $this->url('map') ?>#onde-upar">Onde upar</a>, digite o seu nível e veja os mapas com mais monstros da sua faixa.</p></li>
                    <li class="f-item"><h3>Veja os comandos</h3><p>A <a href="<?php echo $this->url('wiki','comandos') ?>">lista de comandos</a> mostra o que cada tipo de conta pode usar no chat do jogo.</p></li>
                    <li class="f-item"><h3>Proteja a conta</h3><p>A equipe nunca pede a sua senha, nem no jogo nem fora dele. Quem pede é golpe.</p></li>
                </ol>
            </section>

            <section class="f-sec" aria-labelledby="faq-t">
                <h2 id="faq-t">Perguntas frequentes</h2>
                <div class="faq">
                    <details class="f-item"><summary>Como vejo as rates do servidor?</summary><p>As rates em vigor aparecem na <a href="/servidor.html">Ficha do servidor</a> (lidas direto do servidor). Contas Super Player também veem com <code>@rates</code> no chat.</p></details>
                    <details class="f-item"><summary>Como recebo os itens direto na mochila?</summary><p>Contas Super Player usam <code>@autoloot on</code>. Com <code>@alootid +ID</code> escolhem itens específicos.</p></details>
                    <details class="f-item"><summary>Como descubro de qual monstro vem um item?</summary><p>Pelo site, use o Banco de itens e o Banco de monstros (menu Banco de dados do painel). No jogo, contas Super Player têm <code>@whodrops nome do item</code> e <code>@mobinfo nome do monstro</code>.</p></details>
                    <details class="f-item"><summary>Como sei onde um monstro aparece?</summary><p>Pelo site, veja a página de Mapas do painel (Banco de dados) ou abra o monstro no Banco de monstros. No jogo, contas Super Player têm <code>@whereis nome do monstro</code>.</p></details>
                    <details class="f-item"><summary>O personagem travou ou ficou fora de posição.</summary><p>Contas Super Player podem digitar <code>@refresh</code> para sincronizar a posição e o estado com o servidor. Para as demais, relogar resolve.</p></details>
                    <details class="f-item"><summary>Preciso falar com a equipe dentro do jogo.</summary><p>Contas Super Player usam <code>@request sua mensagem</code>, que chega para todos os GMs conectados. Para as demais contas, fale com a equipe quando ela estiver no ar.</p></details>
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