# BG antiga (Extended Battleground): o que o cliente precisa

O servidor usa mapas com nomes novos (`bat_cc`, `bat_a04`, `schg_cas06`...). O cliente só abre um mapa se tiver
os arquivos com aquele nome. **Não é preciso baixar mapa novo:** medi célula por célula (`map_cache` do pacote
contra o oficial) e todos são cópias de mapas oficiais com pouquíssimas células mudadas. Basta o cliente
**redirecionar** o nome novo para o mapa oficial, pelo arquivo `data\resnametable.txt`.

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

As poucas células diferentes são paredes/obstáculos que o servidor mudou: o jogo funciona, no máximo o cliente
"acha" que um ponto é bloqueado e o servidor corrige a posição.

## Linhas para o `data\resnametable.txt` do cliente

Acrescentar no fim do arquivo (se o cliente não tiver a pasta `data\` solta, criar `data\resnametable.txt` copiando
o original de dentro do GRF e acrescentando estas linhas). Fase 1 precisa só das 3 primeiras.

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
```

Opcional (só visual): mini-mapa. Sem ele o mini-mapa fica vazio, o jogo não trava. Para ter, copiar
`data\texture\유저인터페이스\map\bat_c03.bmp` como `bat_cc.bmp` (e assim por diante).

## Outras coisas do cliente

- **Entrada na fila:** no RagnaVerse o eBG usa o **rodízio** (`bg_rotation_mode: on`) e a janela de fila do cliente
  fica desligada (`bg_queue_interface: no`). Entra-se com `@joinbg` ou falando com o NPC recrutador. Não precisa
  mexer no `entryqueuelist.lub`.
- **Monstros:** nenhum na fase 1. Nas fases seguintes os monstros novos usam sprites que o cliente já tem
  (`mob_avail.yml`).
- **Emblemas dos times:** vão pelo próprio jogo (pacote de emblema da guilda); nada a instalar no cliente.
- Itens Blue/Red Skull (8965/8966) só existem no modo Double Inferno, que não vamos usar.
