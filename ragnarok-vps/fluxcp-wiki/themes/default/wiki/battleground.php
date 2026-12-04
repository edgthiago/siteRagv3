<?php if (!defined('FLUX_ROOT')) exit; ?>
<link rel="stylesheet" href="/css/flux-wiki.css" type="text/css" />
<div class="wiki">
<p class="wiki-nav"><a href="<?php echo $this->url('wiki') ?>">Guia do servidor</a> · <a href="<?php echo $this->url('wiki','comandos') ?>">Comandos</a> · <a href="<?php echo $this->url('wiki','vip') ?>">VIP</a> · <a href="<?php echo $this->url('wiki','eventos') ?>">Eventos</a> · <a href="<?php echo $this->url('wiki','battleground') ?>">Battleground</a></p>
<h2>Battleground</h2>
<p class="wiki-lead">Partidas de time contra time (Time Azul × Time Vermelho) em arenas que se revezam. Vale pontos de ranking e
War Badges. Veja quem está na frente em <a href="<?php echo $this->url('battleground') ?>">Rankings &gt; Battleground</a>.</p>

<section aria-labelledby="entrar-t">
	<h2 id="entrar-t">Como entrar</h2>
	<ol class="num-steps">
		<li><h3>Tenha nível 80 ou mais</h3><p>É o nível mínimo de todas as arenas.</p></li>
		<li><h3>Entre na fila</h3><p>Digite <code>@joinbg 0</code> no chat (sozinho), <code>@joinbg 1</code> (com o seu grupo) ou
			<code>@joinbg 2</code> (com a sua guilda). Ou fale com o <strong>Maroll Battle Recruiter</strong> em Prontera, Geffen,
			Payon, Al De Baran, Ruínas de Morroc, Lighthalzen ou Rachel.</p></li>
		<li><h3>Espere a partida</h3><p>Um anúncio mostra quantos jogadores faltam. Hoje a partida começa com pelo menos
			1 jogador em cada time; os times são montados equilibrando as classes.</p></li>
	</ol>
	<p>Uma arena por vez: se ninguém jogar, a arena da vez muda a cada 2 minutos (rodízio). O recrutador também leva à
	<strong>sala da Battleground</strong>, onde ficam a Kafra e a loja.</p>
</section>

<section aria-labelledby="modos-t">
	<h2 id="modos-t">Modos</h2>
	<div class="faq">
		<details><summary>Team DeathMatch</summary><p>Mata-mata: cada time começa com 50 vidas e perde uma a cada morte.
			Vence quem zerar o outro time ou tiver mais vidas ao fim de 15 minutos.</p></details>
		<details><summary>Domination</summary><p>No Tierra Gorge: capture e segure as bases Norte, Central e Sul ficando perto delas.
			Base capturada dá pontos ao time e um atalho de renascimento perto dela. 15 minutos.</p></details>
		<details><summary>Capture the Flag</summary><p>No Flavius: pegue a bandeira do outro time e leve até a sua base.
			Se o portador cair, a bandeira fica no chão e pode ser devolvida. 8 minutos.</p></details>
		<details><summary>Conquest</summary><p>Cerco de castelo: um time ataca e o outro defende (sorteado). Derrube as duas Pedras
			Guardiãs, depois os portões, um a um, e por fim o Emperium. Cada etapa tem 6 minutos; se o tempo acabar, o defensor
			vence. O castelo muda a cada partida.</p></details>
		<details><summary>Stone Control</summary><p>Leve as pedras do centro até os pontos do seu time e roube as do adversário.
			Pontua quem controla mais pedras. 15 minutos.</p></details>
		<details><summary>Bossnia</summary><p>Cada time protege um guardião (Baphomet, depois Lord of Death e Thanatos).
			Os guardiões só levam dano depois que um time captura a Bandeira do Equilíbrio no centro. Vence quem perder menos
			guardiões; derrubar 3 encerra a partida. 15 minutos.</p></details>
		<details><summary>Rush</summary><p>Corrida pelo castelo: quem quebrar o Emperium primeiro vira defensor, e o outro time
			tem uma última chance de retomar. 7 minutos. O castelo muda a cada partida.</p></details>
		<details><summary>Double Inferno</summary><p>Cada morte deixa uma caveira no chão (Blue Skull do time azul, Red Skull do
			vermelho). Pegue as caveiras do time inimigo e leve até o totem do seu time para sacrificar. Vence quem chegar a 50
			ou estiver na frente ao fim de 15 minutos. As caveiras somem do inventário no fim da partida.</p></details>
	</div>
	<p>Em todos os modos o time renasce a cada 25 segundos no seu acampamento, onde a terapeuta recupera HP/SP e abre o armazém.</p>
</section>

<section aria-labelledby="premios-t">
	<h2 id="premios-t">Prêmios</h2>
	<ul>
		<li><strong>War Badge</strong> no fim da partida: 20 para quem vence, 10 para quem perde ou empata
			(no Bossnia, mais 3 por guardião inimigo derrubado).</li>
		<li><strong>Happy Hour</strong>: das 16h às 18h e das 20h às 22h (horário de Brasília) o prêmio vale 20% a mais.</li>
		<li><strong>Pontos de ranking</strong> por vitória e pelas ações de cada modo (abates, bases, bandeiras, guardiões…).</li>
		<li>Na sala da Battleground, o <strong>Erundek</strong> troca medalhas por armas, armaduras, capas, botas, Medalhas de
			Honra e consumíveis de Battleground. Aceita War Badge: cada Bravery ou Valor Badge do preço vale 5 War Badges
			(uma arma de 100 Bravery sai por 500 War Badges).</li>
		<li>A <strong>Telma</strong> troca War Badges por consumíveis de Battleground (poções, garrafas, gemas), que só funcionam
			dentro das arenas.</li>
	</ul>
</section>

<section aria-labelledby="regras-t">
	<h2 id="regras-t">Regras da partida</h2>
	<ul>
		<li><strong>Ficar parado</strong>: depois de 30 segundos sem agir o time é avisado; com 60 segundos o jogador é expulso.
			Qualquer jogador do time pode expulsar quem está AFK com <code>@reportafk Nome</code>.</li>
		<li><strong>Líder</strong>: o primeiro a entrar lidera o time; ele pode passar a liderança com <code>@leader Nome</code>
			e mandar recados com <code>@order mensagem</code>. O líder usa as skills de guilda do time (Ordem de Batalha,
			Regeneração, Restauração e Chamado Urgente), com recarga própria do time. No Domination e no Capture the Flag
			o Chamado Urgente não funciona.</li>
		<li><strong>Buffs de área</strong> como Magnificat, Glória e Adrenalina pegam no time inteiro em volta, mesmo sem grupo.</li>
		<li>Quem fica até o fim da partida sai com Aumentar Agilidade e Bênção; quem abandona, não.</li>
		<li><code>@listenbg</code> liga ou desliga os anúncios da Battleground no chat; <code>@bgrank</code> mostra o ranking.</li>
	</ul>
</section>
</div>
