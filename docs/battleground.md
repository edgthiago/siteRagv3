# Battleground (BG) no RagnaVerse

> **Desatualizado (03/12/2026):** a BG nativa (Tierra/Flavius/KVM) foi **desligada** quando entrou a BG do servidor
> antigo (Extended Battleground). Veja `docs/bg-antiga.md`. Este arquivo fica só como referência do `install-bg.ps1`.

Foco atual: deixar a BG **funcional** com as BGs nativas do rAthena. A BG do servidor antigo vem depois, junto com os
outros sistemas (ver `ragnarok-vps/inventario-servidor-antigo.ps1`). Quando ela chegar, comparamos as duas e escolhemos.

## O que já existe no rAthena da VPS

| BG | Mapa(s) | Modo | Oficial |
|---|---|---|---|
| Tierra Gorge | `bat_a01`, `bat_a02` | Destruir a base inimiga | 6 por time, nível 80+ |
| Flavius | `bat_b01`, `bat_b02` | Quebrar o cristal inimigo (melhor de 3) | 6 por time, nível 80+ |
| KVM (80+), (60-79) e outras faixas | `bat_c01`, `bat_c02`, `bat_c03` | Mata-mata em equipe | 5 por time |

- Entrada: **fila pela janela do cliente** (`feature.bgqueue: on`, padrão do rAthena). Os NPCs "Maroll Battle Recruiter"
  levam à sala `bat_room` (Prontera 123,83, Geffen, Payon, Al De Baran, Ruínas de Morroc, Lighthalzen e Rachel).
- Prêmios: Tierra dá Bravery Badge (3 vitória / 1 derrota), Flavius dá Valor Badge (9 / 3), KVM dá pontos KVM.
  Na `bat_room` há NPCs que trocam medalhas e pontos por equipamentos de BG. Os 62 itens de troca existem na pré-renovação.
- Os NPCs estão em inglês (são os oficiais do rAthena).

**Problema:** com 6 por time, a partida só começa com 12 jogadores na fila. Com vocês dois, nunca começa.

## Instalar (VPS, PowerShell como Administrador)

```powershell
cd C:\Users\Administrator\siteRagv3
.\ragnarok-vps\install-bg.ps1                    # 1 jogador por time, nível oficial (80+)
# ou, para testar com personagem mais baixo:
.\ragnarok-vps\install-bg.ps1 -NivelMinimo 50
```

O script:
1. confere se a fila está ligada, se os scripts de BG estão carregados e se os mapas `bat_*` estão ativos;
2. grava `C:\rathena\db\import\battleground_db.yml` mudando **só** o mínimo por time (e o nível, se pedido), com backup.

Depois, **reinicie o map-server** (avise antes, derruba quem estiver online): `Restart-Service RagnaVerse-RA-map`.
Para voltar ao oficial: `.\ragnarok-vps\install-bg.ps1 -Restaurar` e reiniciar o map-server de novo.
Quando houver público: `-MinPorTime 3` (ou 5/6, o oficial).

## Testar em dupla

1. Dois personagens em contas diferentes, nível 80+ (ou o nível de `-NivelMinimo`). Para teste, um GM pode usar
   `@blvl` / `@jlvl` num personagem de teste.
2. Cada um abre a **janela de fila de Campo de Batalha** do cliente, escolhe a mesma BG (ex.: Flavius) e entra **solo**.
   O botão muda conforme o cliente: se não achar, mande um print do menu do jogo.
3. Com 1 em cada time, a fila fecha e aparece o aviso para entrar; os dois são levados ao mapa.
4. Jogar até o fim e falar com o NPC do time para receber as medalhas.

### O que conferir / se der errado

| Sintoma | Causa provável | O que fazer |
|---|---|---|
| A janela de fila abre vazia ou sem "Flavius"/"Tierra Gorge" | O cliente lista as BGs pelo arquivo `entryqueuelist.lub` (normalmente em `data\luafiles514\lua files\entryqueue\`) e os nomes precisam ser **iguais** aos do `battleground_db.yml` | Mandar o arquivo (ou um print da janela) para ajustar os nomes |
| Não há botão de fila no cliente | Cliente sem a interface | Plano B: desligar a fila (`feature.bgqueue: off`) e usar as salas de espera da `bat_room`; elas têm 10 por time fixos nos scripts e exigem cópia ajustada (posso preparar) |
| "Mapa não encontrado" ao entrar | Cliente sem os mapas `bat_*` | Conferir os mapas no GRF do cliente |
| Entra na fila e nada acontece | Outra BG/time ainda ocupado, ou o outro jogador escolheu outra BG | Os dois saem da fila e entram de novo na mesma BG |
| Erro no console do map-server ao iniciar | Arquivo de import com problema | `-Restaurar`, reiniciar e mandar o log (`C:\rathena\logs`) |

## Depois que funcionar

- Atualizar `data/roadmap.json` (item "Battleground" para `concluido`) e criar a página da wiki explicando como entrar.
- Ideias para a fase seguinte: NPCs traduzidos, horário fixo de BG com anúncio, ranking de BG no site.
  O rAthena nativo **não guarda estatísticas de BG** (vitórias/derrotas por jogador); para ranking será preciso um
  script que grave isso (ou a BG do servidor antigo, se ela já tiver).
