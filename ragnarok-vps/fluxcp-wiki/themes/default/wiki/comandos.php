<?php if (!defined('FLUX_ROOT')) exit; ?>
<link rel="stylesheet" href="/css/flux-wiki.css" type="text/css" />
<div class="wiki">
<p class="wiki-nav"><a href="<?php echo $this->url('wiki') ?>">Guia do servidor</a> · <a href="<?php echo $this->url('wiki','comandos') ?>">Comandos</a> · <a href="<?php echo $this->url('wiki','vip') ?>">VIP</a></p>
<h2>Comandos do jogador</h2>
<p class="wiki-lead">Digite estes comandos no chat do jogo. Os comandos que você pode usar também aparecem com <code>@commands</code>.</p>
<section aria-labelledby="lista-t">
                <h2 id="lista-t">Lista de comandos</h2>
                <div class="wiki-tools">
                    <label class="sr-only" for="cmd-q">Buscar comando</label>
                    <input class="search" id="cmd-q" type="search" placeholder="Buscar comando: autoloot, mobinfo, rates..." autocomplete="off" data-filter=".cmd-table tbody tr" data-empty="cmd-empty">
                    <p class="search-empty" id="cmd-empty" role="status" hidden>Nenhum comando encontrado.</p>
                </div>
                <div class="table-wrap" role="region" aria-label="Tabela de comandos, role para o lado" tabindex="0">
                    <table class="cmd-table">
                        <thead><tr><th scope="col">Comando</th><th scope="col">O que faz</th><th scope="col">Exemplo</th></tr></thead>
                        <tbody><tr><td><code>@commands</code></td><td>Lista os comandos que você pode usar.</td><td></td></tr><tr><td><code>@help</code> <span class="alias">@h</span></td><td>Mostra a ajuda de um comando.</td><td><code>@help rates</code></td></tr><tr><td><code>@rates</code></td><td>Mostra as rates atuais do servidor.</td><td></td></tr><tr><td><code>@exp</code></td><td>Mostra seus níveis atuais e o progresso em porcentagem.</td><td></td></tr><tr><td><code>@showexp</code></td><td>Mostra ou oculta a experiência ganha.</td><td></td></tr><tr><td><code>@showzeny</code></td><td>Mostra ou oculta o zeny ganho.</td><td></td></tr><tr><td><code>@mobinfo</code> <span class="alias">@mi, @monsterinfo</span></td><td>Mostra status, experiência e drops de um monstro.</td><td><code>@mobinfo poring</code></td></tr><tr><td><code>@iteminfo</code> <span class="alias">@ii</span></td><td>Mostra o tipo, o preço e os dados de um item.</td><td><code>@iteminfo Red Potion</code></td></tr><tr><td><code>@whodrops</code></td><td>Mostra quais monstros dropam um item (os de maior chance).</td><td><code>@whodrops Jellopy</code></td></tr><tr><td><code>@whereis</code></td><td>Mostra os mapas onde um monstro normalmente nasce.</td><td><code>@whereis poring</code></td></tr><tr><td><code>@autoloot</code></td><td>Os itens vão direto para o inventário. Aceita on, off ou um número.</td><td><code>@autoloot on</code></td></tr><tr><td><code>@alootid</code> <span class="alias">@autolootitem</span></td><td>Escolhe itens específicos para o autoloot. Use +ID para adicionar e -ID para remover.</td><td><code>@alootid +607</code></td></tr><tr><td><code>@autoloottype</code> <span class="alias">@aloottype</span></td><td>Faz o autoloot por tipo de item. Use +tipo e -tipo.</td><td></td></tr><tr><td><code>@autotrade</code> <span class="alias">@at</span></td><td>Permite vender com a loja aberta mesmo com você desconectado.</td><td></td></tr><tr><td><code>@noask</code></td><td>Recusa automaticamente convites e propostas de troca.</td><td></td></tr><tr><td><code>@noks</code></td><td>Liga ou desliga a proteção contra roubo de monstros (kill steal).</td><td></td></tr><tr><td><code>@channel</code> <span class="alias">@main</span></td><td>Usa os canais de chat do servidor. Sem parâmetros mostra a ajuda.</td><td></td></tr><tr><td><code>@request</code></td><td>Envia uma mensagem para todos os GMs conectados.</td><td><code>@request preciso de ajuda</code></td></tr><tr><td><code>@refresh</code></td><td>Sincroniza posição e estado entre o seu cliente e o servidor.</td><td></td></tr><tr><td><code>@servertime</code> <span class="alias">@time, @date</span></td><td>Mostra a data e a hora do servidor.</td><td></td></tr><tr><td><code>@uptime</code></td><td>Mostra há quanto tempo o servidor está no ar.</td><td></td></tr><tr><td><code>@showdelay</code></td><td>Mostra ou oculta a mensagem de atraso depois de uma habilidade.</td><td></td></tr><tr><td><code>@hominfo / @homstats</code></td><td>Mostra os status do seu homúnculo.</td><td></td></tr><tr><td><code>@jailtime</code></td><td>Mostra o tempo restante de prisão.</td><td></td></tr><tr><td><code>@langtype</code></td><td>Muda o idioma das mensagens.</td><td></td></tr></tbody>
                    </table>
                </div>
                <p class="note">Os comandos de moderação ficam só com a equipe. Os nomes entre parênteses são atalhos do mesmo comando.</p>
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