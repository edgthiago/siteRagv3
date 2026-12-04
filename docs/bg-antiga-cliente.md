# BG antiga (Extended Battleground): o que o cliente precisa

O servidor usa mapas com nomes novos (`bat_cc`, `bat_a04`, `rush_cas01`...). O cliente só abre um mapa se tiver os
arquivos com aquele nome. **Não é preciso baixar mapa novo.** Medi célula por célula o `map_cache` do pacote contra
o oficial do rAthena, e os 15 mapas novos são cópias de mapas oficiais: 9 idênticos e 6 com menos de 0,5% das
células diferentes. Basta o cliente **redirecionar** o nome novo para o mapa oficial, pelo arquivo
`data\resnametable.txt`.

| Mapa do eBG | Modo | Mapa oficial usado no cliente | Células diferentes no servidor |
|---|---|---|---|
| `bat_cc` | Team DeathMatch | `bat_c03` (KVM) | 156 de 36.000 (0,43%) |
| `bat_a04` | Domination | `bat_a01` (Tierra) | 20 de 160.000 (0,01%) |
| `bat_b02` | Capture the Flag | já é oficial (Flavius) | nenhuma |
| `schg_cas06` | Conquest | `schg_cas04` | 267 (0,17%) |
| `schg_cas07` | Conquest | `schg_cas02` | idêntico |
| `schg_cas08` | Conquest | `schg_cas03` | idêntico |
| `arug_cas06` | Conquest | `arug_cas01` | idêntico |
| `arug_cas07` | Conquest | `arug_cas02` | 312 (0,2%) |
| `arug_cas08` | Conquest | `arug_cas03` | idêntico |
| `bat_b04` | Stone Control | `bat_b01` (Flavius) | idêntico |
| `bat_cc2` | Bossnia | `bat_c03` (KVM) | 156 (0,43%), igual ao `bat_cc` |
| `rush_cas01` | Rush | `prtg_cas02` | idêntico |
| `rush_cas02` | Rush | `payg_cas04` | idêntico |
| `rush_cas03` | Rush | `aldeg_cas05` | 278 (0,48%) |
| `rush_cas04` | Rush | `gefg_cas03` | idêntico |
| `region_8` | Double Inferno | `guild_vs2` (arena de guilda) | idêntico |

As poucas células diferentes são paredes/obstáculos que o servidor mudou: o jogo funciona, no máximo o cliente
"acha" que um ponto é bloqueado e o servidor corrige a posição.

## 1. Conferir o cliente (cada um no seu PC)

Copie `ragnarok-vps/verificar-mapas-cliente.ps1` do repositório para o PC e rode no PowerShell (só lê, não muda nada):

```powershell
powershell -ExecutionPolicy Bypass -File .\verificar-mapas-cliente.ps1 -Cliente 'C:\caminho\do\cliente'
```

Ele lê o `data.grf`/`rdata.grf` (os que estiverem no `DATA.INI`) e a pasta `data\` e mostra, para cada mapa:
`EXISTE` (já tem), `REDIRECIONA` (tem o mapa oficial; diz se a linha já está no resnametable) ou `SEM SOLUCAO`
(o cliente não tem nem o mapa nem o oficial). No fim lista só as linhas que faltam. **Mande o resultado.**
Se aparecer "versao de GRF nao suportada", o cliente usa outro formato de GRF: aí confira com o GRF Editor.

## 2. Linhas para o `data\resnametable.txt` do cliente

Acrescente no fim do arquivo. Se o cliente não tiver a pasta `data\` solta, crie `data\resnametable.txt`
copiando o original de dentro do GRF (GRF Editor) e acrescentando estas linhas. Pode colar todas de uma vez:
mapas que o cliente não usar não atrapalham.

```
bat_cc.rsw#bat_c03.rsw#
bat_cc.gat#bat_c03.gat#
bat_cc.gnd#bat_c03.gnd#
bat_a04.rsw#bat_a01.rsw#
bat_a04.gat#bat_a01.gat#
bat_a04.gnd#bat_a01.gnd#
schg_cas06.rsw#schg_cas04.rsw#
schg_cas06.gat#schg_cas04.gat#
schg_cas06.gnd#schg_cas04.gnd#
schg_cas07.rsw#schg_cas02.rsw#
schg_cas07.gat#schg_cas02.gat#
schg_cas07.gnd#schg_cas02.gnd#
schg_cas08.rsw#schg_cas03.rsw#
schg_cas08.gat#schg_cas03.gat#
schg_cas08.gnd#schg_cas03.gnd#
arug_cas06.rsw#arug_cas01.rsw#
arug_cas06.gat#arug_cas01.gat#
arug_cas06.gnd#arug_cas01.gnd#
arug_cas07.rsw#arug_cas02.rsw#
arug_cas07.gat#arug_cas02.gat#
arug_cas07.gnd#arug_cas02.gnd#
arug_cas08.rsw#arug_cas03.rsw#
arug_cas08.gat#arug_cas03.gat#
arug_cas08.gnd#arug_cas03.gnd#
bat_b04.rsw#bat_b01.rsw#
bat_b04.gat#bat_b01.gat#
bat_b04.gnd#bat_b01.gnd#
bat_cc2.rsw#bat_c03.rsw#
bat_cc2.gat#bat_c03.gat#
bat_cc2.gnd#bat_c03.gnd#
rush_cas01.rsw#prtg_cas02.rsw#
rush_cas01.gat#prtg_cas02.gat#
rush_cas01.gnd#prtg_cas02.gnd#
rush_cas02.rsw#payg_cas04.rsw#
rush_cas02.gat#payg_cas04.gat#
rush_cas02.gnd#payg_cas04.gnd#
rush_cas03.rsw#aldeg_cas05.rsw#
rush_cas03.gat#aldeg_cas05.gat#
rush_cas03.gnd#aldeg_cas05.gnd#
rush_cas04.rsw#gefg_cas03.rsw#
rush_cas04.gat#gefg_cas03.gat#
rush_cas04.gnd#gefg_cas03.gnd#
region_8.rsw#guild_vs2.rsw#
region_8.gat#guild_vs2.gat#
region_8.gnd#guild_vs2.gnd#
```

Opcional (só visual): mini-mapa. Sem ele o mini-mapa fica vazio, o jogo não trava. Para ter, copie
`data\texture\유저인터페이스\map\<oficial>.bmp` com o nome do mapa do eBG (ex.: `bat_c03.bmp` como `bat_cc.bmp`).

## Outras coisas do cliente

- **Entrada na fila:** o RagnaVerse usa o **rodízio** do eBG (`bg_rotation_mode: on`) e a janela de fila do
  cliente fica desligada (`bg_queue_interface: no`). Entra-se com `@joinbg` ou pelo NPC recrutador. Não precisa
  mexer no `entryqueuelist.lub`.
- **Monstros** (Conquest, Rush e Bossnia): usam sprites que o cliente já tem (Emperium, Guardian Stone, bandeiras,
  Baphomet, Lord of Death, Thanatos), via `mob_avail`. Nada a instalar.
- **Emblemas dos times:** vão pelo próprio jogo (pacote de emblema da guilda).
- **Itens Blue/Red Skull** (8965/8966, Double Inferno): se o cliente não tiver esses IDs, o item aparece como
  "desconhecido", mas funciona. O verificador não checa itens.
