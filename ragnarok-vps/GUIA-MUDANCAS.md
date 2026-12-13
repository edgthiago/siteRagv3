# Guia: como mexer no servidor e deixar tudo registrado

Este guia serve para **quem mexe no servidor sem usar Git/GitHub** (sistemas, eventos, NPCs, rates).
Você trabalha direto na VPS, como já está acostumado. Os atalhos tiram uma "foto" do servidor antes e
comparam depois, então **nada se perde, mesmo que você esqueça de anotar**.

---

## Resumo (cole perto do monitor)

1. Clique em **`1 - Antes de mexer no servidor`**. Ele faz o backup e abre o `MUDANCAS.txt`.
2. Faça as mudanças **nos lugares certos** (tabela abaixo) e anote no `MUDANCAS.txt` o que fez.
3. NPC novo? Coloque o nome dele no `ativos.txt`, clique em **`2 - Ativar NPCs`** e, no jogo, use `@reloadscript`.
4. Teste com uma **conta normal** (não GM).
5. Ao terminar, clique em **`3 - Terminei de mexer`**. Ele gera o relatório do que mudou.

Deu problema? Clique em **`Desfazer mudancas`**: os arquivos voltam a ficar como estavam no passo 1.

---

## Onde colocar cada coisa

| O que você vai fazer | Onde colocar | Para valer |
|---|---|---|
| **NPC, evento, sistema em script** (`.txt`) | `C:\Users\Administrator\siteRagv3\server\npc\` + uma linha com o nome do arquivo em `ativos.txt` (mesma pasta) | Atalho `2 - Ativar NPCs` e depois `@reloadscript` no jogo |
| NPC "do jeito tradicional" (também funciona) | `C:\rathena\npc\custom\` + linha `npc: npc/custom/arquivo.txt` em `C:\rathena\npc\scripts_custom.conf` | `@reloadscript` |
| **Rates e configurações** (EXP, drop, regras de batalha) | **Só** em `C:\rathena\conf\import\` (ex.: `battle_conf.txt`). Não edite os arquivos de `conf\battle\` | Reiniciar o serviço `RagnaVerse-RA-map` |
| **Itens, monstros e drops customizados** | **Só** em `C:\rathena\db\import\` | Reiniciar `RagnaVerse-RA-map` |
| **Grupos de GM e comandos** | `C:\rathena\conf\import\` (ou `conf\groups.yml`, se não houver import) | Reiniciar `RagnaVerse-RA-map` |
| **Código-fonte** (sistemas em C++) | Evite. Se precisar, `C:\rathena\src\custom\` | Recompilar e reiniciar os 3 serviços |
| **Tabelas novas no banco** | Guarde o arquivo `.sql` que você rodou em `C:\ragnaverse\sql\` | — |

**Por que usar as pastas `import` e `custom`?** Elas existem para isso: o que está nelas sobrepõe o
original. Se você edita o arquivo original, a mudança some (ou dá conflito) quando o rAthena for
atualizado, e fica difícil saber o que foi customizado. O relatório avisa quando um original foi mexido.

### Exemplo de `ativos.txt`
```
# Um arquivo por linha. Linha com # na frente = desligado.
evento_caca_poring.txt
npc_buffer.txt
#evento_pvp.txt    # desligado
```

---

## Reiniciar serviços (cuidado)

Reiniciar o map-server **derruba quem estiver jogando**. Avise antes. Reinicie só o necessário:

```powershell
Restart-Service RagnaVerse-RA-map     # rates, itens, monstros, battle_conf, groups
Restart-Service RagnaVerse-RA-char    # configuracoes de personagem (char_conf)
Restart-Service RagnaVerse-RA-login   # configuracoes de login
```

Para NPCs e scripts, prefira `@reloadscript` no jogo: ele não derruba ninguém.
Depois de reiniciar, confira o log em `C:\rathena\logs` para ver se apareceu algum erro de script.

---

## Como anotar no `MUDANCAS.txt`

O arquivo fica em `C:\ragnaverse\MUDANCAS.txt` e abre sozinho no passo 1. Escreva o **porquê** e
**como funciona**, porque os arquivos o script já descobre sozinho. Exemplo:

```
=== Sessao 03/12/2026 19:30 ===
- Evento Caça ao Poring: todo sábado às 20h, prêmio 1 Old Card Album. Arquivo: evento_caca_poring.txt
- NPC Buffer em Prontera (Bênção + Agi), só nas cidades.
- EXP de 1x para 10x (conf\import\battle_conf.txt).
- Testado com conta normal: sim.
```

Isso é o que vai para o site depois (wiki, eventos, ficha do servidor), então capriche nos detalhes
que o jogador precisa saber: horário, prêmio, onde fica o NPC.

---

## O relatório

O passo 3 cria a pasta `C:\backups\mudancas\<data_hora>\` com:

| Arquivo/pasta | O que tem |
|---|---|
| `relatorio.txt` | Lista de arquivos **criados, alterados e apagados**, avisos e o que fazer para valer |
| `antes\` | Cópia de tudo como estava antes (para comparar ou desfazer) |
| `depois\` | Só os arquivos que mudaram, na versão nova |
| `banco-antes-completo.sql` | Cópia completa do banco antes de mexer |
| `banco-estrutura-*.sql` | Estrutura das tabelas antes/depois (o relatório lista tabelas novas ou alteradas) |
| `MUDANCAS.txt` | Cópia das suas anotações |

O que o relatório **não** pega: mudanças só de **dados** no banco (ex.: itens dados a um jogador com
comando de GM). Para isso existe o log de comandos de GM do rAthena e o dump completo de antes.

Pode rodar o passo 3 quantas vezes quiser no meio do trabalho: ele sempre compara com a foto do passo 1.

---

## Desfazer

- **Tudo**: atalho `Desfazer mudancas`. Mostra a lista, pede confirmação (S/N) e volta os arquivos.
  Arquivos criados depois da foto não são apagados de vez: vão para `removidos-na-restauracao\`.
- **Só um arquivo**, no PowerShell:
  ```powershell
  C:\Users\Administrator\siteRagv3\ragnarok-vps\registrar-mudancas.ps1 -Restaurar -Somente 'rathena\conf\import\battle_conf.txt'
  ```
  (o caminho é o mesmo que aparece no `relatorio.txt`).
- Depois de desfazer: `@reloadscript` ou reiniciar o serviço, como na tabela.
- **O banco não é desfeito automaticamente** (isso apagaria o progresso dos jogadores). Se precisar,
  peça ajuda ao dono: o dump de antes está na pasta da foto.

---

## Cuidados

- **Scripts baixados da internet ou de outros servidores**: leia antes de ativar. Podem ter comandos de
  GM escondidos, dar itens demais ou ter falhas que deixam duplicar itens.
- **Prêmios de evento**: evite itens muito fortes ou muito zeny, porque isso estraga a economia desde o começo.
- **Senhas**: não copie senhas para o `MUDANCAS.txt` nem para scripts dentro de `server\npc\`
  (essa pasta vai para o GitHub, que é público).
- Não ligue vários sistemas de uma vez: um por vez, testando, para saber qual causou o problema se algo falhar.
- O site só pode anunciar o que existe de verdade. Avise o dono do que ficou pronto para ele atualizar o site.

---

## Para o dono: instalação (uma vez só)

1. Atualize o repositório na VPS (`git pull` na pasta `C:\Users\Administrator\siteRagv3`, depois que este PR entrar na `main`).
2. Copie os 4 atalhos de `ragnarok-vps\atalhos\` para a Área de Trabalho.
3. Clique em `2 - Ativar NPCs` uma vez para conferir se a ligação `C:\rathena\npc\ragnaverse` está ok
   (ele não reinicia nada e faz backup do `scripts_custom.conf`).
4. Se o Windows bloquear os scripts por terem vindo da internet:
   `Get-ChildItem C:\Users\Administrator\siteRagv3\ragnarok-vps\*.ps1 | Unblock-File`

Espaço em disco: cada foto ocupa algumas centenas de MB (cópia de `conf`, `npc`, `db`, `src` e do banco).
Apague as pastas antigas de `C:\backups\mudancas\` de vez em quando (guarde as últimas).

## Para o dono: levar as mudanças para o GitHub

Abra o Claude Code na pasta do repositório na VPS e peça, por exemplo:

> Leia `C:\backups\mudancas\<pasta>\relatorio.txt` e o `MUDANCAS.txt` da mesma pasta.
> Registre as mudanças conforme o `ragnarok-vps/GUIA-MUDANCAS.md`: crie uma branch a partir da `main`,
> commite o que estiver em `server\`, acrescente um resumo em `server/MUDANCAS.md`, atualize o site/wiki/roadmap
> com o que ficou pronto e faça push da branch `vps/AAAA-MM-DD` (o Claude do GitHub abre o PR e faz o merge). Não commite nada de `conf\import` nem senhas.

Depois gere um novo backup em `C:\backups` e copie o zip para o seu PC.
