# Sistemas "idle": teste no jogo e tarefa do navegador

Pedido do dono em 21/12/2026, a partir de um anúncio de servidor idle: ganho de EXP offline, praças de EXP e de Zeny,
caça automática e jogar pelo navegador/celular. **RMT ficou para depois** (decisão do dono).

Os três scripts abaixo foram escritos pelo Claude do GitHub **sem acesso ao jogo**: estão desligados em
`server/npc/ativos.txt` e o site só os cita no roadmap como "planejado". Só ligam de vez depois deste teste.

## Como testar (Claude da VPS ou sócio)

> Na VPS: **"Leia o arquivo docs/teste-idle.md e faça o teste dos três scripts."**

1. Copiar os três arquivos para a pasta de teste que já existe (`C:\rathena\npc\custom\ragnaverse-teste`, bloco de
   teste do `scripts_custom.conf`), ou tirar o `#` em `ativos.txt` numa branch `vps/AAAA-MM-DD`. Não commitar na `main`.
2. Conferir **antes** de carregar. **Feito pelo Claude da VPS em 21/12/2026:**
   - nenhum outro script usa os mapas `guild_vs4` e `guild_vs5` (só os mapflags oficiais, que o `pracas.txt` ajusta);
   - a posição `prontera 146,204` está livre e é andável (fica colada no Caçador MVP, em 147,204);
   - o centro `50,50` de `guild_vs4`/`guild_vs5` é andável;
   - na VPS `@afk` e `@autotrade` **disparam** o logout do script (`at_logout_event: yes`): o `dormir.txt` foi
     corrigido para ignorar esses casos (conferir na linha do `@afk` da tabela abaixo);
   - a caça automática foi corrigida para olhar a vida do alvo (monstro morto que vai renascer continua "existindo");
   - carga no map-server isolado (`C:\rathena-ebg`, `--run-once` e uma execução de 70 s): zero erros; as praças
     ficam sem PvP/GvG e o cronômetro de 1 minuto reinicia sozinho. O que **não** dá para testar sem jogador é a
     tabela do passo 4.
3. `@reloadscript` (avisar quem estiver jogando) e olhar o `map-server.err.log`: não pode haver erro de script.
4. Testar com conta **comum** e marcar:

| Feito | Sistema | Como testar | O que deve acontecer |
|---|---|---|---|
| [ ] | Sono | Sair numa cidade, esperar 15 min, voltar com o mesmo personagem | Mensagem "[Sono] Você dormiu 0h15min..." e 2,5% da barra de base e de classe |
| [ ] | Sono | Sair fora de cidade e voltar depois de 15 min | Não ganha nada |
| [ ] | Sono | Personagem A dorme; entrar com o B; depois com o A | B vê o aviso de EXP guardada; A recebe só o tempo até a entrada do B |
| [ ] | Sono | Personagem 99/70 dorme | Não ganha nada e não dá erro |
| [ ] | Sono | Ficar em `@afk` ou com loja `@autotrade` numa cidade | Não conta como sono |
| [ ] | Sono | `@dormir` | Explica as regras |
| [ ] | Praças | Falar com a Guardiã das Praças e entrar em cada praça; `@praca exp`, `@praca zeny`, `@praca sair` | Entra, sai para o ponto salvo, e `@praca` mostra os minutos do dia |
| [ ] | Praças | Ficar 10 min na Praça de Zeny | +5.000z e mensagem a cada 10 min |
| [ ] | Praças | Ficar 6 min na Praça de EXP | Cerca de 2% da barra de base e de classe |
| [ ] | Praças | Dois personagens de guildas diferentes dentro da praça | Não conseguem se atacar; não dá para abrir loja nem usar galho |
| [ ] | Praças | Passar do limite diário (baixar `.limite_min` para 3 só no teste) | Para de ganhar e avisa uma vez |
| [ ] | VIP | Conta VIP 10 min na Praça de Zeny; `@cacar` com conta VIP | +5.500z; a mensagem mostra limite de 132 min |
| [ ] | Caça | `@cacar` num campo com monstros | Ataca o mais próximo, vai para o seguinte, anda quando não há ninguém perto |
| [ ] | Caça | `@cacar` de novo; morrer; trocar de mapa | Desliga nos três casos |
| [ ] | Caça | `@cacar` em Prontera, numa arena PvP e na Sala de Eventos | Recusa |
| [ ] | Caça | Monstro preso atrás de parede | Depois de 20 s desiste dele e procura outro |
| [ ] | Caça | Mapa com MVP vivo; monstro já lutando com outro jogador | Ignora os dois |
| [ ] | Caça | Arqueiro (ataque à distância) e classe sem arma | Funciona ou anotar o que acontece |

5. Valores **confirmados pelo dono em 21/12/2026**: praças com 20% da barra por hora, 500z por minuto e 120 min por dia
   em cada uma; caça automática com 120 min por dia. VIP ganha 10% a mais nas praças (EXP e zeny)
   e 10% a mais de tempo de caça (132 min); o sono com EXP é igual para todos.
6. Depois de ligar: tirar o aviso "Em breve" de `idle.html` (a página já existe), pôr os comandos novos em `wiki-comandos.html` **e** no painel
   (`ragnarok-vps/fluxcp-wiki/themes/default/wiki/comandos.php`), trocar o status no `data/roadmap.json`. Isso é com
   o Claude do GitHub.

## Navegador e celular

Já existe: roBrowserLegacy em `/jogar/`, com senha, guia em `docs/jogar-no-navegador.md`. A ofuscação de pacotes **não é
bloqueio** (chaves zeradas, achado de 14/12/2026). O que falta é só o **roteiro de teste** daquele guia ("O que testar"),
que continua todo em branco, em especial:

- no computador: login, andar, NPC, lutar, e os NPCs nossos;
- **no celular** (o ponto do pedido): abre? dá para andar, atacar e usar o chat com o toque? A tela cabe?
- tempo do primeiro carregamento.

> Na VPS: **"Leia docs/jogar-no-navegador.md, rode `install-robrowser.ps1` sem argumento (diagnóstico) e me diga o que
> falta para eu testar `/jogar/` no celular."**

O roBrowser é um cliente pronto: uma interface própria para celular (botões reposicionados, como no anúncio) seria um
projeto à parte, depois de saber o que já funciona. O site continua **sem prometer** jogar no navegador até o teste passar.
