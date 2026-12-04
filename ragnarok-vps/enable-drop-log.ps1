<#
.SYNOPSIS
  Reduz o log do rAthena ao necessario para a pagina "Drops raros": so cartas (picklog) e itens de MVP (mvplog).
  NAO reinicia nada: o map-server so le o arquivo ao reiniciar (faca isso quando quiser). Com backup e -Restaurar.

.DESCRIPTION
  Hoje conf\log_athena.conf tem enable_logs=0xFFFFFFFF e log_filter=1 (LOG_FILTER_ALL): o servidor grava TODA
  movimentacao de item em picklog. Este script cria conf\import\log_conf.txt com:
    enable_logs: 12    (0x4 PICKDROP_PLAYER + 0x8 PICKDROP_MONSTER: jogador pegou / monstro soltou)
    log_filter: 64     (0x40 LOG_FILTER_CARD: so cartas)
    log_mvpdrop: yes   (mvplog: quem matou o MVP, qual MVP e o item)
    log_zeny: 1        (zenylog: toda movimentacao de zeny a partir de 1z; pagina Logs > Zeny do painel; -LogZeny 0 desliga)
  Efeito: picklog deixa de gravar poções, equipamentos, trocas, NPCs etc.; ficam so as cartas. Comandos de GM (log_commands)
  e NPCs (log_npc) continuam como estao.
#>
[CmdletBinding()]
param([string]$RathenaDir = 'C:\rathena', [int]$LogZeny = 1, [switch]$Restaurar)
$f = Join-Path $RathenaDir 'conf\import\log_conf.txt'
$bk = "$f.pre-droplog"
if ($Restaurar) { if (Test-Path $bk) { Copy-Item $bk $f -Force; Write-Host "restaurado: $f" } return }
if (-not (Test-Path $bk)) { Copy-Item $f $bk; Write-Host "backup: $bk" }
@"
// RagnaVerse: log so de cartas e itens de MVP (pagina Drops raros) e de zeny (Logs > Zeny). Ver ragnarok-vps/enable-drop-log.ps1
enable_logs: 12
log_filter: 64
log_mvpdrop: yes
log_zeny: $LogZeny
"@ | Set-Content -Path $f -Encoding ASCII
Write-Host 'Pronto. Vale no proximo restart do map-server, ou na hora com o comando de GM  @reloadlogconf'
