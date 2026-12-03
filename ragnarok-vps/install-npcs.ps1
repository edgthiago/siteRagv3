<#
.SYNOPSIS
  Liga os NPCs proprios do repositorio (server\npc\) ao rAthena no Windows. Porta de install-npcs.sh.
  NAO reinicia nada: depois de rodar, use @reloadscript no jogo (como GM). Seguro para repetir. Com -Restaurar.

.DESCRIPTION
  1) Garante a junction  C:\rathena\npc\ragnaverse -> <repo>\server\npc  (cria se faltar; nao mexe se ja existir).
  2) Reescreve, em C:\rathena\npc\scripts_custom.conf, SO o bloco entre
     "// BEGIN ragnaverse-npcs" e "// END ragnaverse-npcs", com os arquivos listados em server\npc\ativos.txt
     (linhas com # ficam desligadas). O resto do arquivo nao e tocado.
  Backup unico do scripts_custom.conf original em scripts_custom.conf.pre-ragnaverse-npcs.

.EXAMPLE
  .\install-npcs.ps1
  .\install-npcs.ps1 -Restaurar     # volta o scripts_custom.conf do backup
#>
[CmdletBinding()]
param(
    [string]$RathenaDir = 'C:\rathena',
    [string]$RepoDir    = (Split-Path -Parent $PSScriptRoot),
    [switch]$Restaurar
)
$ErrorActionPreference = 'Stop'
$src    = Join-Path $RepoDir 'server\npc'
$link   = Join-Path $RathenaDir 'npc\ragnaverse'
$conf   = Join-Path $RathenaDir 'npc\scripts_custom.conf'
$ativos = Join-Path $src 'ativos.txt'
$bk     = "$conf.pre-ragnaverse-npcs"

if ($Restaurar) {
    if (Test-Path $bk) { Copy-Item $bk $conf -Force; Write-Host "restaurado: $conf  (use @reloadscript no jogo)" }
    else { Write-Host "sem backup em $bk" }
    return
}
foreach ($p in @((Join-Path $RathenaDir 'npc'), $src)) { if (-not (Test-Path $p)) { throw "Nao encontrei: $p" } }

# 1) junction
if (Test-Path $link) {
    $item = Get-Item $link -Force
    if ($item.LinkType -ne 'Junction' -and $item.LinkType -ne 'SymbolicLink') { throw "$link existe e nao e um link. Mova-o antes." }
    Write-Host "link ok: $link -> $($item.Target)"
} else {
    New-Item -ItemType Junction -Path $link -Target $src | Out-Null
    Write-Host "link criado: $link -> $src"
}

# 2) bloco gerenciado
if (-not (Test-Path $conf)) { New-Item -ItemType File -Path $conf | Out-Null }
if (-not (Test-Path $bk)) { Copy-Item $conf $bk; Write-Host "backup: $bk" }

$linhas = @()
if (Test-Path $ativos) {
    foreach ($l in Get-Content $ativos -Encoding UTF8) {
        $f = ($l -split '#', 2)[0].Trim()
        if (-not $f) { continue }
        if ($f -match '[\\/]' -or $f.StartsWith('.')) { Write-Warning "ignorado (nome invalido): $f"; continue }
        if (-not (Test-Path (Join-Path $src $f))) { Write-Warning "ignorado (nao existe): $f"; continue }
        $linhas += "npc: npc/ragnaverse/$f"
    }
}
$bloco = @('// BEGIN ragnaverse-npcs (gerenciado por ragnarok-vps/install-npcs.ps1; edite server/npc/ativos.txt)') + $linhas + @('// END ragnaverse-npcs')

$atual = @(Get-Content $conf)
$novo = New-Object System.Collections.Generic.List[string]
$pula = $false
foreach ($l in $atual) {
    if ($l -like '// BEGIN ragnaverse-npcs*') { $pula = $true; continue }
    if ($l -like '// END ragnaverse-npcs*')   { $pula = $false; continue }
    if (-not $pula) { $novo.Add($l) }
}
foreach ($l in $bloco) { $novo.Add($l) }

if (($atual -join "`n") -eq ($novo -join "`n")) { Write-Host 'scripts_custom.conf: sem mudancas' }
else {
    Set-Content -Path $conf -Value $novo -Encoding ASCII
    Write-Host 'scripts_custom.conf atualizado:'; $bloco | ForEach-Object { Write-Host "  $_" }
}
Write-Host 'Pronto. No jogo, como GM: @reloadscript  (recarrega os scripts sem derrubar ninguem)'
