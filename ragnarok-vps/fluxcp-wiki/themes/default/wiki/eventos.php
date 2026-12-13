<?php if (!defined('FLUX_ROOT')) exit; ?>
<link rel="stylesheet" href="/css/flux-wiki.css" type="text/css" />
<div class="wiki">
<p class="wiki-nav"><a href="<?php echo $this->url('wiki') ?>">Guia do servidor</a> · <a href="<?php echo $this->url('wiki','comandos') ?>">Comandos</a> · <a href="<?php echo $this->url('wiki','vip') ?>">VIP</a> · <a href="<?php echo $this->url('wiki','eventos') ?>">Eventos</a> · <a href="<?php echo $this->url('wiki','battleground') ?>">Battleground</a></p>
<h2>Eventos</h2>
<p class="wiki-lead">Dez eventos automáticos acontecem todos os dias. Os prêmios incluem Poring Coins, que você troca por itens na
Loja de Eventos. Os horários são de Brasília.</p>

<section aria-labelledby="como-t">
	<h2 id="como-t">Como participar</h2>
	<ol class="num-steps">
		<li><h3>Fique de olho no anúncio</h3><p>Quando um evento abre, aparece um aviso para todo o servidor. Digite <code>@eventos</code>
			para ver a agenda e o que está aberto agora.</p></li>
		<li><h3>Vá para a Sala de Eventos</h3><p>Fale com o NPC <strong>Sala de Eventos</strong> no centro de Prontera ou digite
			<code>@eventos ir</code>. Lá ficam os NPCs de cada evento, a Loja de Eventos e a saída.</p></li>
		<li><h3>Entre a tempo</h3><p>Cada evento fica aberto por poucos minutos (veja abaixo). O Poring Bomba é o único que se entra
			por comando: <code>@bomb</code>.</p></li>
	</ol>
	<p class="note">Não há eventos durante a Guerra do Emperium. Alguns eventos precisam de um número mínimo de jogadores e são
	cancelados se ninguém entrar. A equipe também pode iniciar um evento fora do horário.</p>
</section>

<section aria-labelledby="agenda-t">
	<h2 id="agenda-t">Agenda</h2>
	<div class="table-wrap" role="region" aria-label="Agenda de eventos, role para o lado" tabindex="0">
		<table class="cmd-table">
			<thead><tr><th scope="col">Evento</th><th scope="col">Horários (todos os dias)</th><th scope="col">Como entra</th></tr></thead>
			<tbody>
				<tr><td>Poring Premiado</td><td>12h e 22h</td><td>NPC na Sala de Eventos, nos 2 minutos antes do início</td></tr>
				<tr><td>Dice</td><td>12h30 e 22h30</td><td>NPC na Sala de Eventos, por 5 minutos</td></tr>
				<tr><td>Corrida dos Porings</td><td>13h e 23h</td><td>NPC na Sala de Eventos e aposta com o Apostador</td></tr>
				<tr><td>Sortudo</td><td>13h30 e 23h30</td><td>NPC na Sala de Eventos, por 5 minutos</td></tr>
				<tr><td>Corrida Maluca</td><td>14h e 18h</td><td>NPC na Sala de Eventos, por 5 minutos</td></tr>
				<tr><td>Poring Bomba</td><td>14h30 e 18h30</td><td>Comando <code>@bomb</code>, por 5 minutos</td></tr>
				<tr><td>Evento Tarô</td><td>15h e 19h30</td><td>Inscrição no NPC na Sala de Eventos, por 1 minuto</td></tr>
				<tr><td>Arena de Caça</td><td>15h30</td><td>NPC na Sala de Eventos, por 5 minutos</td></tr>
				<tr><td>MVP vs MVP</td><td>16h e 20h</td><td>Comando <code>@mvpjoin</code>, por 1 minuto</td></tr>
				<tr><td>Devil Square</td><td>19h</td><td>NPC na Sala de Eventos, por 5 minutos</td></tr>
			</tbody>
		</table>
	</div>
</section>

<section aria-labelledby="ev-t">
	<h2 id="ev-t">Os eventos</h2>
	<div class="faq">
		<details><summary>Poring Premiado</summary><p>Surgem 100 Porings com nomes parecidos, e só um é o Poring verdadeiro. Se você
			derrotar um falso, volta para Prontera. Quem achar o verdadeiro ganha <strong>20 Poring Coins, 1 Galho Sangrento e
			1 Goma de Mascar</strong>. O evento dura até 10 minutos.</p></details>
		<details><summary>Dice</summary><p>O mapa tem quatro áreas, numeradas de 1 a 4. A cada rodada você escolhe uma área e o NPC
			sorteia um número: quem não estiver na área sorteada é eliminado (ficar na escada também elimina). O último que sobrar
			fala com o NPC e ganha <strong>20 Poring Coins, 1 Galho Sangrento e 1 Espelho Convexo</strong>. Precisa de pelo
			menos 2 jogadores.</p></details>
		<details><summary>Corrida dos Porings</summary><p>Aposte 35.000 zeny em um dos seis corredores: Poring, Angeling, Metaling,
			Deviling, Poring Noel ou Poporing. Quem apostar no vencedor ganha <strong>20 Poring Coins e 1 Galho
			Sangrento</strong>. Sem apostas em 5 minutos, a corrida é cancelada.</p></details>
		<details><summary>Sortudo</summary><p>Depois que a entrada fecha, aparecem 8 Baús da Sorte. Abra um e receba, ao acaso:
			<strong>2 Galhos Sangrentos, 1 Goma de Mascar, 10 Poring Coins, 10.000.000 de zeny</strong>... ou a morte. Depois
			você volta para Prontera.</p></details>
		<details><summary>Corrida Maluca</summary><p>Uma corrida pela pista com armadilhas, sem habilidades e sem comandos.
			Não dá para entrar com Poção do Vento, Emblema Oficial, Caixa do Trovão, montaria ou carrinho, e quem largar antes da
			hora volta para o início. Os três primeiros falam com o Premiador na chegada:
			<strong>1º lugar</strong>, 20 Poring Coins, 3 Galhos Sangrentos e 1 Goma de Mascar; <strong>2º</strong>, 15 Poring Coins,
			2 Galhos Sangrentos e 1 Goma de Mascar; <strong>3º</strong>, 10 Poring Coins, 1 Galho Sangrento e 1 Espelho
			Convexo.</p></details>
		<details><summary>Poring Bomba</summary><p>Digite <code>@bomb</code> enquanto o evento estiver aberto. Você entra com a vida
			cheia e com a agilidade reduzida. São 5 rodadas, cada uma com mais Porings Bomba: fuja deles. Quem morrer volta para
			Prontera; quem sobreviver às 5 rodadas ganha <strong>10 Poring Coins e 3 caixas de Frutos de Yggdrasil</strong>.</p></details>
		<details><summary>Evento Tarô</summary><p>Inscreva-se no NPC durante o minuto de inscrições (precisa de pelo menos 2
			jogadores). A cada rodada, cada participante tira uma carta: quem tirar a carta que elimina sai do evento com
			500.000 a 1.000.000 de zeny. O último que sobrar ganha <strong>20 Poring Coins, 2 Galhos Sangrentos e 1 Espelho
			Convexo</strong>.</p></details>
		<details><summary>Arena de Caça</summary><p>Na arena, os monstros se chamam "Alvo de N pontos" (de 1 a 2.000 pontos) e não
			soltam itens. A caçada dura cerca de 11 minutos depois que o portal fecha. Os pontos ficam guardados no seu
			personagem e são trocados com a Recepcionista da Arena: Goma de Mascar (5.000 pontos), Galho Sangrento (2.000),
			Espelho Convexo (1.500), Token of Siegfried (1.000), caixa de Frutos de Yggdrasil (800) e Poring Coin (100).</p></details>
		<details><summary>MVP vs MVP</summary><p>Digite <code>@mvpjoin</code> durante o minuto de entrada para assistir na arena. Dois MVPs sorteados entre todos os do servidor lutam entre si, e o nome deles é anunciado antes. Com <code>@mvpbet</code> você aposta <strong>300.000z</strong> em um deles (1 minuto para apostar): se ele vencer, recebe <strong>1.500.000z</strong>. Em caso de empate a aposta é devolvida. Não acontece durante a Guerra do Emperium.</p></details>
		<details><summary>Devil Square</summary><p>Seis rodadas de monstros cada vez mais fortes, com chefes e MVPs nas últimas.
			Vencendo todas, aparecem 20 Baús do Tesouro. Cada baú dá <strong>5 Poring Coins e 2 unidades de uma caixa</strong>
			(Token of Siegfried, Frutos de Yggdrasil, Acid Bomb, Poison Bottle ou Speed Potion), com chance extra de Galho
			Sangrento (0,2%), Goma de Mascar (1%) ou Espelho Convexo (2%). Até 100 jogadores.</p></details>
	</div>
</section>

<section aria-labelledby="loja-t">
	<h2 id="loja-t">Loja de Eventos</h2>
	<p>Fica na Sala de Eventos. Troca Poring Coins por itens:</p>
	<div class="table-wrap" role="region" aria-label="Itens da Loja de Eventos, role para o lado" tabindex="0">
		<table class="cmd-table">
			<thead><tr><th scope="col">Item</th><th scope="col">Poring Coins</th></tr></thead>
			<tbody>
				<tr><td>Goma de Mascar (Bubble Gum)</td><td>100</td></tr>
				<tr><td>Espelho Convexo</td><td>50</td></tr>
				<tr><td>Galho Sangrento</td><td>30</td></tr>
				<tr><td>Token of Siegfried</td><td>30</td></tr>
				<tr><td>Caixa de Conversor de Fogo, Água, Vento ou Terra</td><td>15 cada</td></tr>
				<tr><td>Caixa de Speed Potion (10)</td><td>15</td></tr>
				<tr><td>Caixa de Acid Bomb (10)</td><td>10</td></tr>
				<tr><td>Caixa de Poison Bottle (30)</td><td>10</td></tr>
				<tr><td>Caixa de Frutos de Yggdrasil</td><td>10</td></tr>
			</tbody>
		</table>
	</div>
</section>
</div>
