<#
.SYNOPSIS
  Liga o Check-in diario (Attendance) do rAthena com premios modestos, pensados para rates 1x.
  NAO reinicia nada: depois de rodar, no jogo como GM use  @reloadattendancedb  (ninguem e desconectado).
  Com backup e -Restaurar.

.DESCRIPTION
  O sistema ja vem no rAthena (feature.attendance: on em conf\battle\feature.conf; o grupo Player tem a
  permissao "attendance" em conf\groups.yml), mas a tabela de premios da pre-renovacao vem VAZIA
  (db\pre-re\attendance.yml so tem cabecalho), entao a janela de check-in nunca aparece.

  Este script grava db\import\attendance.yml com um ciclo de 20 dias por mes, de dez/2026 a jun/2027.
  - O contador e por CONTA (variaveis #AttendanceDate/#AttendanceCounter), 1 check-in por dia.
  - O contador zera quando o mes (periodo) vira.
  - O premio chega pelo correio do jogo (RoDEX); o cliente 2022-04-06 tem RoDEX.
  - So consumiveis: nada de equipamento, carta ou visual (coerente com "sem pay-to-win" e drop 1x).
  Para mudar premios: edite a tabela $Premios abaixo e rode de novo. Para estender alem de jun/2027,
  aumente $Meses.

.EXAMPLE
  .\install-attendance.ps1
  .\install-attendance.ps1 -Restaurar
#>
[CmdletBinding()]
param(
    [string]$RathenaDir = 'C:\rathena',
    [datetime]$Inicio   = '2026-12-01',
    [int]$Meses         = 7,
    [switch]$Restaurar
)
$ErrorActionPreference = 'Stop'
$f  = Join-Path $RathenaDir 'db\import\attendance.yml'
$bk = "$f.pre-attendance"

if ($Restaurar) {
    if (Test-Path $bk) { Copy-Item $bk $f -Force; Write-Host "restaurado: $f  (no jogo: @reloadattendancedb)" }
    else { Write-Host "sem backup em $bk" }
    return
}
if (-not (Test-Path (Split-Path $f))) { throw "Nao encontrei: $(Split-Path $f)" }
if ((Test-Path $f) -and -not (Test-Path $bk)) { Copy-Item $f $bk; Write-Host "backup: $bk" }

# Dia, ID do item (pre-renovacao, conferido em db\pre-re\item_db_*.yml), quantidade, nome (so comentario)
$Premios = @(
    @(1,    601, 10, 'Asa de Mosca'),
    @(2,    501, 20, 'Pocao Vermelha'),
    @(3,    602,  3, 'Asa de Borboleta'),
    @(4,    502, 15, 'Pocao Laranja'),
    @(5,  12208,  1, 'Manual de Combate (+50% EXP, 30 min)'),
    @(6,    503, 10, 'Pocao Amarela'),
    @(7,    645,  2, 'Pocao de Concentracao'),
    @(8,    601, 20, 'Asa de Mosca'),
    @(9,    504,  5, 'Pocao Branca'),
    @(10, 12210,  1, 'Chiclete (+100% drop, 30 min)'),
    @(11,   505,  3, 'Pocao Azul'),
    @(12,   602,  5, 'Asa de Borboleta'),
    @(13,   656,  2, 'Pocao do Despertar'),
    @(14, 12208,  1, 'Manual de Combate'),
    @(15,   504, 10, 'Pocao Branca'),
    @(16,   601, 30, 'Asa de Mosca'),
    @(17,   657,  1, 'Pocao da Furia'),
    @(18,   505,  5, 'Pocao Azul'),
    @(19, 12210,  1, 'Chiclete'),
    @(20,   603,  1, 'Caixa Azul Antiga')
)

$sb = New-Object System.Text.StringBuilder
[void]$sb.AppendLine('# RagnaVerse: Check-in diario. Gerado por ragnarok-vps/install-attendance.ps1 (edite la, nao aqui).')
[void]$sb.AppendLine('Header:')
[void]$sb.AppendLine('  Type: ATTENDANCE_DB')
[void]$sb.AppendLine('  Version: 1')
[void]$sb.AppendLine('')
[void]$sb.AppendLine('Body:')
for ($m = 0; $m -lt $Meses; $m++) {
    $ini = (Get-Date -Year $Inicio.Year -Month $Inicio.Month -Day 1).AddMonths($m)
    $fim = $ini.AddMonths(1).AddDays(-1)
    [void]$sb.AppendLine(('  - Start: {0}' -f $ini.ToString('yyyyMMdd')))
    [void]$sb.AppendLine(('    End: {0}' -f $fim.ToString('yyyyMMdd')))
    [void]$sb.AppendLine('    Rewards:')
    foreach ($p in $Premios) {
        [void]$sb.AppendLine(('      - Day: {0}' -f $p[0]))
        [void]$sb.AppendLine(('        ItemId: {0}    # {1}' -f $p[1], $p[3]))
        [void]$sb.AppendLine(('        Amount: {0}' -f $p[2]))
    }
}
Set-Content -Path $f -Value $sb.ToString() -Encoding ASCII
Write-Host ("gravado: {0}  ({1} meses x {2} dias, a partir de {3:MM/yyyy})" -f $f, $Meses, $Premios.Count, $Inicio)
Write-Host 'Pronto. No jogo, como GM:  @reloadattendancedb   (sem reiniciar o servidor)'
Write-Host 'Teste: entre com uma conta comum; a janela de check-in deve abrir sozinha no login (ou pelo botao do menu).'
