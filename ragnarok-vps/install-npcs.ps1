<#
.SYNOPSIS
  Versao Windows do install-npcs.sh: liga os NPCs do repositorio (server\npc) ao rAthena.
  NAO reinicia nada. Depois de rodar, no jogo como GM: @reloadscript

.DESCRIPTION
  1) Garante a junction C:\rathena\npc\ragnaverse -> <repo>\server\npc
  2) Reescreve, em C:\rathena\npc\scripts_custom.conf, SO o bloco entre
     "// BEGIN ragnaverse-npcs" e "// END ragnaverse-npcs" com os arquivos listados em server\npc\ativos.txt
     (linha com # = desligado). O resto do arquivo (npc\custom do jeito tradicional) nao e tocado.
  Backup unico: scripts_custom.conf.ragnaverse.bak. Seguro para repetir. -Restaurar volta o backup.
#>
[CmdletBinding()]
param(
    [string]$RathenaDir = 'C:\rathena',
    [string]$RepoDir    = 'C:\Users\Administrator\siteRagv3',
    [switch]$Restaurar
)
$ErrorActionPreference = 'Stop'
$src    = Join-Path $RepoDir 'server\npc'
$link   = Join-Path $RathenaDir 'npc\ragnaverse'
$conf   = Join-Path $RathenaDir 'npc\scripts_custom.conf'
$ativos = Join-Path $src 'ativos.txt'
$bk     = "$conf.ragnaverse.bak"

if ($Restaurar) { if (Test-Path -LiteralPath $bk) { Copy-Item -LiteralPath $bk -Destination $conf -Force; Write-Host "restaurado: $conf (use @reloadscript)" } else { Write-Host 'sem backup' }; return }
foreach ($p in @((Join-Path $RathenaDir 'npc'), $src)) { if (-not (Test-Path -LiteralPath $p)) { throw "Nao encontrei: $p" } }

# 1) junction
if (Test-Path -LiteralPath $link) {
    $it = Get-Item -LiteralPath $link -Force
    if (-not ($it.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw "$link existe e nao e um link. Mova-o antes de continuar." }
    Write-Host "link ok: $link"
} else {
    New-Item -ItemType Junction -Path $link -Target $src | Out-Null
    Write-Host "link criado: $link -> $src"
}

# 2) bloco gerenciado
if (-not (Test-Path -LiteralPath $conf)) { New-Item -ItemType File -Path $conf | Out-Null }
if (-not (Test-Path -LiteralPath $bk)) { Copy-Item -LiteralPath $conf -Destination $bk; Write-Host "backup: $bk" }
$antigo = [IO.File]::ReadAllText($conf)
$fora = New-Object System.Collections.Generic.List[string]
$pular = $false
foreach ($l in ($antigo -split "`r?`n")) {
    if ($l -match '^// BEGIN ragnaverse-npcs') { $pular = $true; continue }
    if ($l -match '^// END ragnaverse-npcs')   { $pular = $false; continue }
    if (-not $pular) { $fora.Add($l) }
}
while ($fora.Count -gt 0 -and $fora[$fora.Count - 1] -eq '') { $fora.RemoveAt($fora.Count - 1) }
foreach ($l in $fora) { if ($l -match '^\s*npc:\s*npc/ragnaverse/') { Write-Host "AVISO: linha fora do bloco carrega o mesmo NPC duas vezes, apague-a: $l" -ForegroundColor Yellow } }

$bloco = New-Object System.Collections.Generic.List[string]
$bloco.Add('// BEGIN ragnaverse-npcs (gerenciado por ragnarok-vps/install-npcs.ps1; edite server/npc/ativos.txt)')
if (Test-Path -LiteralPath $ativos) {
    foreach ($l in (Get-Content -LiteralPath $ativos)) {
        $f = ($l -split '#', 2)[0].Trim()
        if (-not $f) { continue }
        if ($f -match '[\\/]' -or $f.StartsWith('.')) { Write-Host "ignorado (nome invalido): $f" -ForegroundColor Yellow; continue }
        if (-not (Test-Path -LiteralPath (Join-Path $src $f))) { Write-Host "ignorado (arquivo nao existe): $f" -ForegroundColor Yellow; continue }
        $bloco.Add("npc: npc/ragnaverse/$f")
        Write-Host "ativo: $f"
    }
}
$bloco.Add('// END ragnaverse-npcs')

$novo = ((@($fora) + @('') + @($bloco)) -join "`r`n") + "`r`n"
if ($novo -eq $antigo) { Write-Host 'scripts_custom.conf: sem mudancas' }
else { [IO.File]::WriteAllText($conf, $novo, (New-Object System.Text.UTF8Encoding($false))); Write-Host 'scripts_custom.conf atualizado.' -ForegroundColor Green }
Write-Host 'Pronto. No jogo, como GM: @reloadscript'
