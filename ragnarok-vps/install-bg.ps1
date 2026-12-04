<#
.SYNOPSIS
  Deixa a Battleground (Tierra, Flavius e KVM, nativas do rAthena) jogavel com poucos jogadores e confere
  se tudo que ela precisa esta ligado. Com backup e -Restaurar.
  ATENCAO: o map-server so le a mudanca ao REINICIAR (derruba quem estiver online). O script NAO reinicia.

.DESCRIPTION
  O rAthena ja carrega as BGs (npc\scripts_athena.conf -> npc\battleground\...) e usa a fila do cliente
  (feature.bgqueue: on). Mas cada BG exige MinPlayers POR TIME (Tierra/Flavius 6, KVM 5) e nivel 80
  (KVM tem faixas). Com 2 jogadores a partida nunca comeca.

  1) Confere (so leitura): feature.bgqueue, scripts de BG carregados, mapas bat_* no maps_athena.conf.
  2) Grava db\import\battleground_db.yml sobrescrevendo SO MinPlayers (e, se pedir, o nivel minimo das BGs
     de nivel 80) de cada BG encontrada em db\battleground_db.yml. Nada mais muda (mapas, eventos, premios).

  Quando o servidor tiver publico, rode de novo com -MinPorTime 3 (ou 5/6 para o oficial) ou use -Restaurar.

.EXAMPLE
  .\install-bg.ps1                      # 1 jogador por time (teste em dupla), nivel oficial
  .\install-bg.ps1 -NivelMinimo 50      # tambem baixa o nivel minimo das BGs de nivel 80 para 50
  .\install-bg.ps1 -MinPorTime 5        # quando houver gente
  .\install-bg.ps1 -Restaurar           # volta ao arquivo anterior (oficial: 6/5 por time)
#>
[CmdletBinding()]
param(
    [string]$RathenaDir = 'C:\rathena',
    [ValidateRange(1, 15)][int]$MinPorTime = 1,
    [ValidateRange(0, 99)][int]$NivelMinimo = 0,
    [switch]$Restaurar
)
$ErrorActionPreference = 'Stop'
$imp = Join-Path $RathenaDir 'db\import\battleground_db.yml'
$bk  = "$imp.pre-bg"
$aviso = 'Vale a partir do proximo restart do map-server (derruba quem estiver online):  Restart-Service RagnaVerse-RA-map'

if ($Restaurar) {
    if (Test-Path $bk) { Copy-Item $bk $imp -Force; Write-Host "restaurado: $imp"; Write-Host $aviso }
    else { Write-Host "sem backup em $bk" }
    return
}
$base = Join-Path $RathenaDir 'db\battleground_db.yml'
foreach ($p in @($base, (Split-Path $imp))) { if (-not (Test-Path $p)) { throw "Nao encontrei: $p" } }

# ---------- 1) Conferencias (so leitura) ----------
Write-Host '== Conferencias'
function UltimoValor([string[]]$arquivos, [string]$chave) {
    $v = $null
    foreach ($a in $arquivos) {
        if (Test-Path $a) {
            foreach ($l in Get-Content $a) { if ($l -match "^\s*$([regex]::Escape($chave))\s*:\s*(\S+)") { $v = $Matches[1] } }
        }
    }
    return $v
}
$fila = UltimoValor @((Join-Path $RathenaDir 'conf\battle\feature.conf'), (Join-Path $RathenaDir 'conf\import\battle_conf.txt')) 'feature.bgqueue'
if ($fila -match '^(on|yes|1|true)$') { Write-Host "  ok   feature.bgqueue = $fila (fila pela janela do cliente)" }
else { Write-Warning "feature.bgqueue = '$fila'. Este script ajusta a FILA; com ela desligada as BGs usam salas de espera de 10 por time." }

$sa = Join-Path $RathenaDir 'npc\scripts_athena.conf'
$bgLinhas = @(Get-Content $sa | Where-Object { $_ -match 'npc/battleground/' })
$bgAtivas = @($bgLinhas | Where-Object { $_ -match '^\s*npc:' })
if ($bgAtivas.Count -ge 10) { Write-Host "  ok   $($bgAtivas.Count) scripts de BG carregados em npc\scripts_athena.conf" }
else { Write-Warning "So $($bgAtivas.Count) de $($bgLinhas.Count) linhas de BG ativas em $sa (linhas com // estao desligadas)." }
if (-not ($bgAtivas -match 'bg_common')) { Write-Warning 'npc/battleground/bg_common.txt nao esta ativo: sem ele nao ha recrutador, generais nem troca de medalhas.' }

$mapsConf = Join-Path $RathenaDir 'conf\maps_athena.conf'
$mapas = 'bat_room', 'bat_a01', 'bat_a02', 'bat_b01', 'bat_b02', 'bat_c01', 'bat_c02', 'bat_c03'
$faltam = @($mapas | Where-Object { -not (Select-String -Path $mapsConf -Pattern "^\s*map:\s*$_\s*$" -Quiet) })
if ($faltam.Count) { Write-Warning ("Mapas sem linha ativa em maps_athena.conf: {0}" -f ($faltam -join ', ')) }
else { Write-Host '  ok   mapas bat_room, bat_a01/02, bat_b01/02, bat_c01/02/03 no maps_athena.conf' }

# ---------- 2) Override no db\import ----------
$bgs = New-Object System.Collections.Generic.List[object]
$atual = $null
foreach ($l in Get-Content $base) {
    if ($l -match '^\s*-\s*Id:\s*(\d+)') { $atual = [ordered]@{ Id = [int]$Matches[1]; Nome = ''; Min = 1; Nivel = 1 }; $bgs.Add($atual); continue }
    if (-not $atual) { continue }
    if ($l -match '^\s{4}Name:\s*(.+)$') { $atual.Nome = $Matches[1].Trim() }
    elseif ($l -match '^\s{4}MinPlayers:\s*(\d+)') { $atual.Min = [int]$Matches[1] }
    elseif ($l -match '^\s{4}MinLevel:\s*(\d+)') { $atual.Nivel = [int]$Matches[1] }
}
if (-not $bgs.Count) { throw "Nenhuma BG encontrada em $base" }

if ((Test-Path $imp) -and -not (Test-Path $bk)) { Copy-Item $imp $bk; Write-Host "backup: $bk" }
$sb = New-Object System.Text.StringBuilder
[void]$sb.AppendLine('# RagnaVerse: Battleground. Gerado por ragnarok-vps/install-bg.ps1 (edite la, nao aqui).')
[void]$sb.AppendLine('# So sobrescreve campos das BGs de db/battleground_db.yml; o resto continua o oficial.')
[void]$sb.AppendLine('Header:')
[void]$sb.AppendLine('  Type: BATTLEGROUND_DB')
[void]$sb.AppendLine('  Version: 1')
[void]$sb.AppendLine('')
[void]$sb.AppendLine('Body:')
Write-Host '== BGs'
foreach ($b in $bgs) {
    [void]$sb.AppendLine(('  - Id: {0}    # {1} (oficial: {2} por time, nivel {3}+)' -f $b.Id, $b.Nome, $b.Min, $b.Nivel))
    [void]$sb.AppendLine(('    MinPlayers: {0}' -f $MinPorTime))
    $nivelTxt = "nivel $($b.Nivel)+"
    if ($NivelMinimo -gt 0 -and $b.Nivel -eq 80) {
        [void]$sb.AppendLine(('    MinLevel: {0}' -f $NivelMinimo))
        $nivelTxt = "nivel $NivelMinimo+ (era 80)"
    }
    Write-Host ("  {0,-26} {1} por time (era {2}), {3}" -f $b.Nome, $MinPorTime, $b.Min, $nivelTxt)
}
Set-Content -Path $imp -Value $sb.ToString() -Encoding ASCII
Write-Host "gravado: $imp"
Write-Host $aviso
Write-Host 'Teste: ver docs\battleground.md (como entrar na fila pelo cliente e o que conferir).'
