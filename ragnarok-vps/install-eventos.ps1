<#
.SYNOPSIS
  Liga os eventos automaticos do RagnaVerse, a Sala de Eventos e a Loja de Eventos. Com backup e -Restaurar.

.DESCRIPTION
  Os scripts (adaptados de terceiros, pasta "npcs") ficam FORA do repositorio, em C:\ragnaverse\npcs\eventos,
  gerados por C:\ragnaverse\npcs\gerar-eventos.ps1. Este instalador:
    - copia para <rAthena>\npc\custom\ragnaverse-eventos e liga no npc\scripts_custom.conf;
    - poe a Loja de Eventos (Shop_Eventos: Poring Coin -> itens) em npc\custom\barters.yml;
    - carrega o mapa poring_c01 (Poring Premiado) em conf\maps_athena.conf;
  Tudo entre "BEGIN ragnaverse-eventos" / "END ragnaverse-eventos".
  Mapa novo e barter so valem com o map-server reiniciado: use -ReiniciarMapa (derruba quem estiver jogando).

  Eventos (horarios em eventos_agenda.txt): Poring Premiado, Dice, Corrida dos Porings, Sortudo, Corrida Maluca,
  Poring Bomba, Evento Taro, Arena de Caca, Devil Square. No jogo: @eventos (agenda), @eventos ir,
  GM: @eventos iniciar <nome>.

.EXAMPLE
  .\install-eventos.ps1 -ReiniciarMapa
  .\install-eventos.ps1 -Restaurar C:\backups\eventos-20261203-230000 -ReiniciarMapa
#>
[CmdletBinding()]
param(
    [string]$RathenaDir = 'C:\rathena',
    [string]$ScriptsDir = 'C:\ragnaverse\npcs\eventos',
    [switch]$ReiniciarMapa,
    [string]$Restaurar
)
$ErrorActionPreference = 'Stop'
$Arquivos = 'npc\scripts_custom.conf', 'npc\custom\barters.yml', 'conf\maps_athena.conf'

function Set-Bloco([string]$Arquivo, [string]$Conteudo) {
    $linhas = [System.Collections.Generic.List[string]](Get-Content $Arquivo)
    $ini = $linhas.FindIndex({ param($l) $l -match 'BEGIN ragnaverse-eventos' })
    if ($ini -ge 0) {
        $fim = $linhas.FindIndex($ini, { param($l) $l -match 'END ragnaverse-eventos' })
        $linhas.RemoveRange($ini, $fim - $ini + 1)
    }
    $linhas.AddRange([string[]]($Conteudo -split "`r?`n"))
    [IO.File]::WriteAllLines($Arquivo, $linhas, (New-Object Text.UTF8Encoding $false))
}
function Restart-Mapa {
    Write-Host 'Reiniciando o map-server (1 a 2 minutos)...'
    Restart-Service RagnaVerse-RA-map
    $t0 = Get-Date; $log = Join-Path $RathenaDir 'logs\map-server.out.log'
    while (((Get-Date) - $t0).TotalSeconds -lt 180 -and -not (Select-String $log -Pattern 'Map Server is now online' -Quiet -ErrorAction SilentlyContinue)) { Start-Sleep 3 }
    $err = Join-Path $RathenaDir 'logs\map-server.err.log'
    if ((Test-Path $err) -and (Get-Item $err).Length -gt 0) { Write-Warning "map-server.err.log NAO esta vazio:"; Get-Content $err | Select-Object -Last 30 }
    else { Write-Host 'map-server no ar, sem erros no map-server.err.log.' }
}

if ($Restaurar) {
    foreach ($a in $Arquivos) { $b = Join-Path $Restaurar $a; if (Test-Path $b) { Copy-Item $b (Join-Path $RathenaDir $a) -Force; Write-Host "restaurado: $a" } }
    $d = Join-Path $RathenaDir 'npc\custom\ragnaverse-eventos'
    if (Test-Path $d) { Remove-Item $d -Recurse -Force; Write-Host 'removido: npc\custom\ragnaverse-eventos' }
    if ($ReiniciarMapa) { Restart-Mapa } else { Write-Host 'Reinicie o map-server para valer.' }
    return
}

if (-not (Test-Path "$ScriptsDir\eventos_agenda.txt")) { throw "Nao achei os scripts em $ScriptsDir (rode C:\ragnaverse\npcs\gerar-eventos.ps1)" }
$bk = Join-Path 'C:\backups' ('eventos-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
foreach ($a in $Arquivos) {
    $d = Join-Path $bk (Split-Path $a); New-Item -ItemType Directory -Force $d | Out-Null
    Copy-Item (Join-Path $RathenaDir $a) $d
}
Write-Host "backup: $bk"

# 1) scripts
$dst = Join-Path $RathenaDir 'npc\custom\ragnaverse-eventos'
if (Test-Path $dst) { Remove-Item $dst -Recurse -Force }
New-Item -ItemType Directory -Force $dst | Out-Null
Copy-Item "$ScriptsDir\*.txt" $dst
$npcs = (Get-ChildItem $dst -Filter *.txt | Sort-Object Name | ForEach-Object { "npc: npc/custom/ragnaverse-eventos/$($_.Name)" }) -join "`r`n"
Set-Bloco (Join-Path $RathenaDir 'npc\scripts_custom.conf') @"
// BEGIN ragnaverse-eventos (gerado por ragnarok-vps/install-eventos.ps1; nao edite aqui)
// Eventos automaticos, Sala de Eventos e Loja de Eventos (arquivos fora do repositorio: C:\ragnaverse\npcs\eventos)
$npcs
// END ragnaverse-eventos
"@

# 2) Loja de Eventos (barter)
$barters = Join-Path $RathenaDir 'npc\custom\barters.yml'
$semBloco = (Get-Content $barters) -join "`n" -replace '(?s)# BEGIN ragnaverse-eventos.*?# END ragnaverse-eventos', ''
if ($semBloco -match '(?m)^Body:') { throw "$barters ja tem um Body fora do bloco ragnaverse-eventos: junte a mao." }
$loja = (Get-Content "$ScriptsDir\barters_eventos.yml" -Encoding UTF8) -join "`r`n"
Set-Bloco $barters @"
# BEGIN ragnaverse-eventos (gerado por ragnarok-vps/install-eventos.ps1; nao edite aqui)
Body:
$loja
# END ragnaverse-eventos
"@

# 3) mapa do Poring Premiado
Set-Bloco (Join-Path $RathenaDir 'conf\maps_athena.conf') @"
// BEGIN ragnaverse-eventos (gerado por ragnarok-vps/install-eventos.ps1; nao edite aqui)
map: poring_c01
// END ragnaverse-eventos
"@
Write-Host 'Arquivos prontos.'
if ($ReiniciarMapa) { Restart-Mapa } else { Write-Host 'Vale no proximo restart do map-server (Restart-Service RagnaVerse-RA-map).' }
Write-Host "Para voltar: .\install-eventos.ps1 -Restaurar $bk -ReiniciarMapa"
