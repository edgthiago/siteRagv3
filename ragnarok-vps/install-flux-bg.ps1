<#
.SYNOPSIS
  Ranking de Battleground no FluxCP (modulo proprio "battleground": geral, por modo e por jogador).
  Sem segredos. Faz backup antes de alterar e tem -Restaurar. Nao reinicia o jogo (so o site muda).

.DESCRIPTION
  Copia ragnarok-vps\fluxcp-bg\{modules,themes}\...\battleground  ->  <FluxDir>\{modules,themes\default}.
  Grava modules\battleground\modos-ativos.inc com os modos de -Modos (so os testados aparecem no site).
  Altera (backup em <FluxDir>\backup-wiki\config, arquivos *.pre-bg):
    config\application.php (Rankings > Battleground), config\access.php (acesso publico), lang\*.php (rotulo).

  O modulo foi escrito para o RagnaVerse e le a tabela char_bg (estatisticas do Extended Battleground).
  NAO usa o addon "bgstats" do pacote antigo (licenca proibe redistribuir; tinha links quebrados, filtros e
  ordenacao errados e dependia do ROChargenPHP + GRF do cliente para imagens). Sem imagens de personagem e
  sem paginas de WoE, por decisao do dono. Personagens da equipe (RankingHideGroupLevel) nao aparecem.

  Para mudar os modos divulgados: rode de novo com outra lista (so a lista muda; o resto fica igual).

.EXAMPLE
  .\install-flux-bg.ps1                                   # os 8 modos (todos testados em dupla em 03/12/2026)
  .\install-flux-bg.ps1 -Modos TDM,CTF                    # so alguns
  .\install-flux-bg.ps1 -Restaurar
#>
[CmdletBinding()]
param(
    [ValidateSet('TDM', 'DOM', 'CTF', 'CQ', 'SC', 'BOSS', 'RUSH', 'TI')][string[]]$Modos = @('TDM', 'DOM', 'CTF', 'CQ', 'SC', 'BOSS', 'RUSH', 'TI'),
    [string]$FluxDir = 'C:\fluxcp',
    [switch]$Restaurar
)
$ErrorActionPreference = 'Stop'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$src  = Join-Path $PSScriptRoot 'fluxcp-bg'
$bk   = Join-Path $FluxDir 'backup-wiki\config'
$app  = Join-Path $FluxDir 'config\application.php'
$acc  = Join-Path $FluxDir 'config\access.php'
$langs = Get-ChildItem (Join-Path $FluxDir 'lang') -Filter *.php
$alvos = @($app, $acc) + ($langs | ForEach-Object FullName)
$novos = @('modules\battleground', 'themes\default\battleground')
# Sigla do instalador do jogo -> chave do modulo (modos.inc)
$Chaves = @{ TDM = 'td'; DOM = 'dom'; CTF = 'ctf'; CQ = 'cq'; SC = 'sc'; BOSS = 'boss'; RUSH = 'ru'; TI = 'ti' }

if ($Restaurar) {
    foreach ($a in $alvos) { $b = Join-Path $bk ((Split-Path $a -Leaf) + '.pre-bg'); if (Test-Path $b) { Copy-Item $b $a -Force; Write-Host "restaurado: $a" } }
    foreach ($n in $novos)  { $d = Join-Path $FluxDir $n; if (Test-Path $d) { Remove-Item $d -Recurse -Force; Write-Host "removido: $n" } }
    return
}
if (-not (Test-Path $src)) { throw "Nao encontrei $src" }

foreach ($a in $alvos) {   # backup (nao sobrescreve um backup anterior)
    $b = Join-Path $bk ((Split-Path $a -Leaf) + '.pre-bg')
    if (-not (Test-Path $b)) { New-Item -ItemType Directory -Force $bk | Out-Null; Copy-Item $a $b; Write-Host "backup: $b" }
}

try {
    foreach ($n in $novos) {
        $orig = if ($n -like 'themes*') { Join-Path $src 'themes\default\battleground' } else { Join-Path $src 'modules\battleground' }
        $dest = Join-Path $FluxDir $n
        New-Item -ItemType Directory -Force $dest | Out-Null
        Copy-Item (Join-Path $orig '*') $dest -Recurse -Force
        Write-Host "copiado: $n"
    }

    # --- modos divulgados no site ---
    $lista = ($Modos | ForEach-Object { "'" + $Chaves[$_] + "'" }) -join ', '
    $inc = "<?php`n// RagnaVerse: modos da Battleground mostrados no site. Gerado por ragnarok-vps/install-flux-bg.ps1 (-Modos).`n" +
           "if (!defined('FLUX_ROOT')) exit;`nreturn array($lista);`n"
    [IO.File]::WriteAllText((Join-Path $FluxDir 'modules\battleground\modos-ativos.inc'), $inc, $utf8)
    Write-Host ("modos no site: {0}" -f ($Modos -join ', '))

    # --- menu: Rankings > Battleground (depois de Drops raros, ou de MVPs) ---
    $c = [IO.File]::ReadAllText($app, $utf8)
    if ($c -notmatch "'BattlegroundLabel'") {
        $rx = [regex]"('DropsLabel'\s*=>\s*array\('module'\s*=>\s*'drops'\),)"
        if (-not $rx.IsMatch($c)) { $rx = [regex]"('RankingMVPLabel'\s*=>\s*array\('module'\s*=>\s*'ranking',\s*'action'\s*=>\s*'mvp'\),)" }
        if (-not $rx.IsMatch($c)) { throw "Nao achei o menu de Rankings (rode install-flux-rankings.ps1 antes)" }
        $c = $rx.Replace($c, { param($m) $m.Groups[1].Value + "`r`n`t`t`t'BattlegroundLabel'`t=> array('module' => 'battleground')," }, 1)
        [IO.File]::WriteAllText($app, $c, $utf8)
    }

    # --- acesso publico (access.php) ---
    $t = [IO.File]::ReadAllText($acc, $utf8)
    if ($t -notmatch "'battleground'") {
        $rx = [regex]"('modules'\s*=>\s*array\()"
        if (-not $rx.IsMatch($t)) { throw "Formato inesperado em access.php" }
        $add = "`r`n`t`t'battleground'`t=> array('index' => AccountLevel::ANYONE, 'modo' => AccountLevel::ANYONE, 'jogador' => AccountLevel::ANYONE),"
        $t = $rx.Replace($t, { param($m) $m.Groups[1].Value + $add }, 1)
        [IO.File]::WriteAllText($acc, $t, $utf8)
    }

    # --- rotulo do menu ---
    foreach ($l in $langs) {
        $t = [IO.File]::ReadAllText($l.FullName, $utf8)
        if ($t -match "'BattlegroundLabel'") { continue }
        $rx = [regex]'(return\s+array\(\s*)'
        if (-not $rx.IsMatch($t)) { throw "Formato inesperado em $($l.Name)" }
        $t = $rx.Replace($t, { param($m) $m.Groups[1].Value + "`n`t'BattlegroundLabel' => 'Battleground',`n" }, 1)
        [IO.File]::WriteAllText($l.FullName, $t, $utf8)
    }
    Write-Host 'Battleground no FluxCP: Rankings > Battleground. Recarregue o painel com Ctrl+F5.'
}
catch {
    Write-Warning "ERRO: $($_.Exception.Message) - restaurando backup..."
    foreach ($a in $alvos) { $b = Join-Path $bk ((Split-Path $a -Leaf) + '.pre-bg'); if (Test-Path $b) { Copy-Item $b $a -Force } }
    throw
}
