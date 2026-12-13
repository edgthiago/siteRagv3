<#
.SYNOPSIS
  Instala o modulo "Wiki" (Guia do servidor, Comandos, VIP, Eventos) no FluxCP do Windows e o coloca nos menus.
  Sem segredos. Faz backup antes de alterar e tem -Restaurar.

.DESCRIPTION
  Copia ragnarok-vps\fluxcp-wiki\modules\wiki  -> <FluxDir>\modules\wiki
        ragnarok-vps\fluxcp-wiki\themes\default\wiki -> <FluxDir>\themes\default\wiki
  Altera config\application.php (menu principal e lateral) e lang\*.php (rotulo WikiLabel).
  A cada execucao guarda os arquivos como estavam em <FluxDir>\backup-wiki\antes-<data>; em caso de erro
  volta desta copia (nao da 1a instalacao, que apagaria menus de modulos instalados depois).
  -Restaurar tira so os itens da Wiki dos menus e as pastas da Wiki (os menus dos outros modulos ficam). O CSS vem de /css/flux-wiki.css (servido pelo Caddy, raiz do site).

.EXAMPLE
  .\install-flux-wiki.ps1
  .\install-flux-wiki.ps1 -Restaurar
#>
[CmdletBinding()]
param(
    [string]$FluxDir  = 'C:\fluxcp',
    [string]$SiteDir  = '',   # vazio = pasta acima deste script (calculada abaixo; no PS 5.1 $PSScriptRoot chega vazio aqui)
    [switch]$Restaurar
)
$ErrorActionPreference = 'Stop'
$aqui = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
if (-not $SiteDir) { $SiteDir = Split-Path -Parent $aqui }
$src     = Join-Path $aqui 'fluxcp-wiki'
$bk      = Join-Path $FluxDir 'backup-wiki'                                    # copia da 1a instalacao (referencia)
$bkAgora = Join-Path $FluxDir ('backup-wiki\antes-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))   # copia desta execucao: e daqui que o erro e o -Restaurar voltam
$utf8    = New-Object System.Text.UTF8Encoding($false)
$editar  = @('config\application.php') + (Get-ChildItem (Join-Path $FluxDir 'lang') -Filter *.php -ErrorAction SilentlyContinue | ForEach-Object { "lang\$($_.Name)" })
$novos   = @('modules\wiki', 'themes\default\wiki')

function Copia-Agora {   # foto dos arquivos editados como estao agora
    foreach ($e in $editar) { $o = Join-Path $FluxDir $e; if (Test-Path $o) { $b = Join-Path $bkAgora $e; New-Item -ItemType Directory -Force (Split-Path $b) | Out-Null; Copy-Item $o $b } }
    foreach ($n in $novos)  { $d = Join-Path $FluxDir $n; if (Test-Path $d) { $b = Join-Path $bkAgora $n; New-Item -ItemType Directory -Force (Split-Path $b) | Out-Null; Copy-Item $d $b -Recurse } }
    Write-Host "backup desta execucao: $bkAgora"
}

if ($Restaurar) {
    Copia-Agora
    $f = Join-Path $FluxDir 'config\application.php'
    $c = [IO.File]::ReadAllText($f, $utf8)
    $c = [regex]::Replace($c, "\r?\n[ \t]*'WikiLabel'\s*=>\s*array\('module'\s*=>\s*'wiki'\),", '')
    $c = [regex]::Replace($c, "\r?\n[ \t]*'wiki'\s*=>\s*array\([^)]*\),", '')
    [IO.File]::WriteAllText($f, $c, $utf8); Write-Host 'menus: itens da Wiki removidos'
    foreach ($e in $editar | Where-Object { $_ -like 'lang\*' }) {
        $lf = Join-Path $FluxDir $e; $t = [IO.File]::ReadAllText($lf, $utf8)
        $t2 = [regex]::Replace($t, "\r?\n[ \t]*'WikiLabel'\s*=>\s*'Wiki',", '')
        if ($t2 -ne $t) { [IO.File]::WriteAllText($lf, $t2, $utf8); Write-Host "rotulo removido: $e" }
    }
    foreach ($n in $novos)  { $d = Join-Path $FluxDir $n; if (Test-Path $d) { Remove-Item $d -Recurse -Force; Write-Host "removido: $n" } }
    Write-Host 'Wiki removida; os menus dos outros modulos ficaram.'; return
}

foreach ($p in @($src, (Join-Path $SiteDir 'css\flux-wiki.css'), (Join-Path $FluxDir 'config\application.php'))) {
    if (-not (Test-Path $p)) { throw "Nao encontrei: $p" }
}

# --- backup ---
# 1a instalacao: guarda o original em backup-wiki (nunca sobrescrito, so referencia)
foreach ($e in $editar) {
    $b = Join-Path $bk $e
    if (-not (Test-Path $b)) { New-Item -ItemType Directory -Force (Split-Path $b) | Out-Null; Copy-Item (Join-Path $FluxDir $e) $b; Write-Host "backup original: $b" }
}
# toda execucao: foto de agora (e dela que o erro volta)
Copia-Agora

try {
    # --- arquivos do modulo ---
    foreach ($n in $novos) {
        $dest = Join-Path $FluxDir $n
        New-Item -ItemType Directory -Force $dest | Out-Null
        Copy-Item (Join-Path $src "$n\*") $dest -Force
        Write-Host "copiado: $n"
    }

    # --- menus (application.php) ---
    $f = Join-Path $FluxDir 'config\application.php'
    $c = [IO.File]::ReadAllText($f, $utf8)
    if ($c -notmatch "'WikiLabel'") {
        $rx = [regex]"('HomeLabel'\s*=>\s*array\('module'\s*=>\s*'main'\),)"
        if (-not $rx.IsMatch($c)) { throw "Nao achei 'HomeLabel' no MenuItems de application.php" }
        $c = $rx.Replace($c, { param($m) $m.Groups[1].Value + "`r`n`t`t`t'WikiLabel'`t`t=> array('module' => 'wiki')," }, 1)
    }
    if ($c -notmatch "'wiki'\s*=>\s*array\(") {
        $rx = [regex]"('SubMenuItems'\s*=>\s*array\()"
        if (-not $rx.IsMatch($c)) { throw "Nao achei 'SubMenuItems' em application.php" }
        $sub = "`r`n`t`t'wiki'`t`t=> array(`r`n`t`t`t'index'`t`t=> 'Guia do servidor',`r`n`t`t`t'comandos'`t=> 'Comandos',`r`n`t`t`t'vip'`t`t`t=> 'VIP',`r`n`t`t`t'battleground'`t=> 'Battleground'`r`n`t`t),"
        $c = $rx.Replace($c, { param($m) $m.Groups[1].Value + $sub }, 1)
    }
    elseif ($c -notmatch "'battleground'\s*=>\s*'Battleground'") {   # instalacao anterior: acrescenta a pagina nova no submenu
        $rx = [regex]"('vip'\s*=>\s*'VIP')(\s*\r?\n)"
        if (-not $rx.IsMatch($c)) { throw "Nao achei 'vip' => 'VIP' no submenu da wiki" }
        $c = $rx.Replace($c, { param($m) $m.Groups[1].Value + ",`r`n`t`t`t'battleground'`t=> 'Battleground'" + $m.Groups[2].Value }, 1)
    }
    # submenu "Eventos" (instalacoes antigas da wiki nao tinham)
    if ($c -notmatch "'eventos'\s*=>\s*'Eventos'") {
        $rx = [regex]"('wiki'\s*=>\s*array\([^)]*?'vip'\s*=>\s*'VIP')"
        if (-not $rx.IsMatch($c)) { throw "Nao achei o item 'vip' do submenu da wiki em application.php" }
        $c = $rx.Replace($c, { param($m) $m.Groups[1].Value + ",`r`n`t`t`t'eventos'`t=> 'Eventos'" }, 1)
    }
    [IO.File]::WriteAllText($f, $c, $utf8)

    # --- rotulo "Wiki" em todos os idiomas ---
    foreach ($e in $editar | Where-Object { $_ -like 'lang\*' }) {
        $lf = Join-Path $FluxDir $e; $t = [IO.File]::ReadAllText($lf, $utf8)
        if ($t -notmatch "'WikiLabel'") {
            $rx = [regex]'(return\s+array\(\s*)'
            if (-not $rx.IsMatch($t)) { throw "Formato inesperado em $e" }
            $t = $rx.Replace($t, { param($m) $m.Groups[1].Value + "`r`n`t'WikiLabel' => 'Wiki'," }, 1)
            [IO.File]::WriteAllText($lf, $t, $utf8)
        }
    }
    Write-Host 'Wiki instalada. Abra /fluxcp/?module=wiki'
}
catch {
    Write-Warning "ERRO: $($_.Exception.Message) - voltando para como estava antes desta execucao ($bkAgora)..."
    foreach ($e in $editar) { $b = Join-Path $bkAgora $e; if (Test-Path $b) { Copy-Item $b (Join-Path $FluxDir $e) -Force } }
    foreach ($n in $novos)  { $d = Join-Path $FluxDir $n; $b = Join-Path $bkAgora $n; if (Test-Path $b) { Remove-Item $d -Recurse -Force -ErrorAction SilentlyContinue; Copy-Item $b $d -Recurse } elseif (Test-Path $d) { Remove-Item $d -Recurse -Force } }
    throw
}
