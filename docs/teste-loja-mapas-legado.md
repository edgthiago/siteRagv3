# Loja dos Pontos, Mapas de EXP e Legado da conta: teste no jogo

Pedido do dono em 21/12/2026: os três primeiros da ordem sugerida em `docs/pesquisa-sistemas-2026-12.md`.
Os scripts foram escritos pelo Claude do GitHub **sem acesso ao jogo**: estão desligados em `server/npc/ativos.txt`
e o site só os cita no roadmap como "planejado".

## Como testar (Claude da VPS ou sócio)

> Na VPS: **"Leia o arquivo docs/teste-loja-mapas-legado.md e faça o teste dos três scripts."**

1. Copiar os três arquivos para a pasta de teste (`C:\rathena\npc\custom\ragnaverse-teste`) ou tirar o `#` em
   `ativos.txt` numa branch `vps/AAAA-MM-DD`. Não commitar na `main`.
2. Conferir **antes** de carregar:
   - a posição `prontera 150,204` está livre (se não, trocar no `loja_pontos.txt`);
   - os 12 itens da loja existem no `item_db` da pré-renovação com esses IDs (lista no cabeçalho do script);
   - o `corrida99.txt` está ligado (o Legado lê a tabela `corrida99`);
   - o `OnPCStatCalcEvent` está habilitado no rAthena da VPS (procurar por `stat_calc_event_name` em `C:\rathena\src\map\script.cpp` e em `conf\script_athena.conf`).
3. `@reloadscript` (avisar quem estiver jogando) e olhar o `map-server.err.log`: não pode haver erro de script. O
   Mapas de EXP escreve no console quais mapas da lista não existem no servidor; anotar para tirar da lista.
4. Testar com conta **comum** e marcar:

| Feito | Sistema | Como testar | O que deve acontecer |
|---|---|---|---|
| [ ] | Loja | Falar com a Loja de Pontos; `@lojapontos` | Mostra o saldo e abre a janela de compra com os preços em pontos |
| [ ] | Loja | Comprar 1 Poring Coin tendo 2 pontos ou mais; `@pontos` | Recebe o item e o saldo cai 2 |
| [ ] | Loja | Tentar comprar sem pontos | A compra é recusada e o saldo não fica negativo |
| [ ] | Loja | `@lojapontos` numa arena PvP | Recusa |
| [ ] | Mapas | `@mapexp`; entrar no jogo | Lista os 3 mapas de hoje; lembrete no login |
| [ ] | Mapas | Matar o mesmo monstro dentro e fora de um mapa do dia | Dentro rende 25% a mais de EXP de base e de classe |
| [ ] | Mapas | Matar em grupo, os dois no mapa | O bônus é dividido entre os dois |
| [ ] | Mapas | GM: `@mapexp sortear`; reiniciar o map-server no mesmo dia | O comando troca os mapas; o restart não troca |
| [ ] | Mapas | Mapa do dia + monstro da Raça do Dia | Os dois bônus somam |
| [ ] | Legado | Levar um personagem de teste ao 99 (ou inserir uma linha de teste na tabela `corrida99`) e relogar | `@legado` marca a classe; o atributo sobe em **todos** os personagens da conta |
| [ ] | Legado | Conta sem nenhum 99 | `@legado` lista tudo como faltando; nenhum erro no log |
| [ ] | Legado | Trocar de equipamento, subir de nível, morrer | O bônus continua (é reaplicado a cada recálculo) |

5. **Valores confirmados pelo dono em 21/12/2026** (não há decisão pendente; falta só o teste):
   - preços da loja, em pontos (1 ponto = 1 hora jogada): Poring Coin 2, Manual de Combate 3, Chiclete 5, e 1 ponto
     para Espelho Convexo, Seguro de Vida, Galho Seco, Megafone, Cartão Kafra, Asa de Mosca Gigante e os pergaminhos
     de Bênção e Agilidade; Símbolo de Siegfried 2;
   - bônus dos Mapas de EXP (25%);
   - tabela de bônus do Legado (no cabeçalho do `legado.txt`) que vale também em PvP/WoE.
6. Depois de ligar: tirar o aviso "Em breve" de `pontos-mapas-legado.html` (a página já existe); site (`servidor.html`, roadmap, tirar "Ainda não há loja" do item Pontos Online) e comandos novos
   em `wiki-comandos.html` **e** no painel. Isso é com o Claude do GitHub.

## Os nativos, para o Claude da VPS

Da mesma pesquisa, dependem de ver o que já está ligado na VPS (por isso não foram feitos pelo GitHub):
Teleportadora (`npc/custom/warper.txt`), Resetadora (`npc/custom/resetnpc.txt`), Removedor de cartas
(`npc/custom/card_remover.txt`), `@duel` no grupo 0 (`groups.yml`, precisa de restart) e bônus de party de 10% por membro.

> Na VPS: **"Leia a seção 2 de docs/pesquisa-sistemas-2026-12.md e me diga quais desses NPCs nativos já estão ligados."**
