<#
.SYNOPSIS
  Fase 2 do FluxCP no Windows: modulos Mapas, Mercado (busca de itens a venda) e Drops raros, mais os menus
  (Banco de dados > Mapas, Mercado, Rankings > Drops raros, Roadmap) e a traducao dos rotulos.
  Sem segredos. Faz backup antes de alterar e tem -Restaurar.

.DESCRIPTION
  Copia ragnarok-vps\fluxcp-fase2\{modules,themes}  ->  <FluxDir>\{modules,themes}   (map, mercado, drops).
  Altera (backup em <FluxDir>\backup-wiki\config, arquivos *.pre-fase2):
    config\application.php (menus), config\access.php (acesso publico as 3 paginas), lang\*.php (rotulos).
  A pagina Roadmap e estatica no site (/roadmap.html); o FluxCP so ganha um link no menu.
  O modulo Mapas le os spawns de C:\rathena (variavel RATHENA_DIR muda o caminho).

.EXAMPLE
  .\install-flux-fase2.ps1
  .\install-flux-fase2.ps1 -Restaurar
#>
[CmdletBinding()]
param([string]$FluxDir = 'C:\fluxcp', [switch]$Restaurar)
$ErrorActionPreference = 'Stop'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$src  = Join-Path $PSScriptRoot 'fluxcp-fase2'
$bk   = Join-Path $FluxDir 'backup-wiki\config'
$app  = Join-Path $FluxDir 'config\application.php'
$acc  = Join-Path $FluxDir 'config\access.php'
$langs = Get-ChildItem (Join-Path $FluxDir 'lang') -Filter *.php
$alvos = @($app, $acc) + ($langs | ForEach-Object FullName)
$novos = @('modules\map', 'modules\mercado', 'modules\drops', 'themes\default\map', 'themes\default\mercado', 'themes\default\drops')

if ($Restaurar) {
    foreach ($a in $alvos) { $b = Join-Path $bk ((Split-Path $a -Leaf) + '.pre-fase2'); if (Test-Path $b) { Copy-Item $b $a -Force; Write-Host "restaurado: $a" } }
    foreach ($n in $novos)  { $d = Join-Path $FluxDir $n; if (Test-Path $d) { Remove-Item $d -Recurse -Force; Write-Host "removido: $n" } }
    return
}
if (-not (Test-Path $src)) { throw "Nao encontrei $src" }

foreach ($a in $alvos) {   # backup (nao sobrescreve um backup anterior)
    $b = Join-Path $bk ((Split-Path $a -Leaf) + '.pre-fase2')
    if (-not (Test-Path $b)) { New-Item -ItemType Directory -Force $bk | Out-Null; Copy-Item $a $b; Write-Host "backup: $b" }
}

try {
    foreach ($n in $novos) {
        $dest = Join-Path $FluxDir $n
        New-Item -ItemType Directory -Force $dest | Out-Null
        Copy-Item (Join-Path $src "$n\*") $dest -Recurse -Force
        Write-Host "copiado: $n"
    }

    # --- menus (application.php) ---
    $c = [IO.File]::ReadAllText($app, $utf8)
    if ($c -notmatch "'MarketLabel'") {
        # Roadmap no menu principal (apos Wiki)
        $rx = [regex]"('WikiLabel'\s*=>\s*array\('module'\s*=>\s*'wiki'\),)"
        if (-not $rx.IsMatch($c)) { throw "Nao achei 'WikiLabel' no menu" }
        $c = $rx.Replace($c, { param($m) $m.Groups[1].Value + "`r`n`t`t`t'RoadmapLabel'`t=> array('exturl' => '/roadmap.html')," }, 1)

        # Vending/Buyingstore saem de Informacoes e vao para o grupo Mercado
        $c = [regex]::Replace($c, "[ \t]*'VendingInfoLabel'[^\r\n]*\r?\n", '')
        $c = [regex]::Replace($c, "[ \t]*'BuyingstoreInfoLabel'[^\r\n]*\r?\n", '')
        $menu = "`t`t'MarketLabel'`t`t=> array(`r`n" +
                "`t`t`t'MarketSearchLabel'`t=> array('module' => 'mercado'),`r`n" +
                "`t`t`t'VendingInfoLabel'`t=> array('module' => 'vending'),`r`n" +
                "`t`t`t'BuyingstoreInfoLabel'`t=> array('module' => 'buyingstore'),`r`n" +
                "`t`t),`r`n"
        $rx = [regex]"(\t+'DatabaseLabel'\s*=>\s*array\()"
        if (-not $rx.IsMatch($c)) { throw "Nao achei 'DatabaseLabel' no menu" }
        $c = $rx.Replace($c, { param($m) $menu + $m.Groups[1].Value }, 1)

        # Mapas no Banco de dados
        $rx = [regex]"('MobDatabaseLabel'\s*=>\s*array\('module'\s*=>\s*'monster'\),)"
        if (-not $rx.IsMatch($c)) { throw "Nao achei 'MobDatabaseLabel' no menu" }
        $c = $rx.Replace($c, { param($m) $m.Groups[1].Value + "`r`n`t`t`t'MapDatabaseLabel'`t=> array('module' => 'map')," }, 1)

        # Drops raros junto dos Rankings
        $rx = [regex]"('RankingMVPLabel'\s*=>\s*array\('module'\s*=>\s*'ranking',\s*'action'\s*=>\s*'mvp'\),)"
        if (-not $rx.IsMatch($c)) { throw "Nao achei 'RankingMVPLabel' no menu (rode install-flux-rankings.ps1 antes)" }
        $c = $rx.Replace($c, { param($m) $m.Groups[1].Value + "`r`n`t`t`t'DropsLabel'`t`t=> array('module' => 'drops')," }, 1)
        [IO.File]::WriteAllText($app, $c, $utf8)
    }

    # --- acesso publico (access.php) ---
    $t = [IO.File]::ReadAllText($acc, $utf8)
    if ($t -notmatch "'mercado'") {
        $rx = [regex]"('modules'\s*=>\s*array\()"
        if (-not $rx.IsMatch($t)) { throw "Formato inesperado em access.php" }
        $add = "`r`n`t`t'map'`t`t=> array('index' => AccountLevel::ANYONE, 'view' => AccountLevel::ANYONE)," +
               "`r`n`t`t'mercado'`t=> array('index' => AccountLevel::ANYONE)," +
               "`r`n`t`t'drops'`t`t=> array('index' => AccountLevel::ANYONE),"
        $t = $rx.Replace($t, { param($m) $m.Groups[1].Value + $add }, 1)
        [IO.File]::WriteAllText($acc, $t, $utf8)
    }

    # --- rotulos (portugues no pt_br; ingles nos demais) ---
    $pt = [ordered]@{ MapDatabaseLabel = 'Mapas'; MarketLabel = 'Mercado'; MarketSearchLabel = 'Procurar itens'; DropsLabel = 'Drops raros'; RoadmapLabel = 'Roadmap'; BuyingstoreInfoLabel = 'Compradores' }
    $en = [ordered]@{ MapDatabaseLabel = 'Maps'; MarketLabel = 'Market'; MarketSearchLabel = 'Find items'; DropsLabel = 'Rare drops'; RoadmapLabel = 'Roadmap' }
    foreach ($l in $langs) {
        $t = [IO.File]::ReadAllText($l.FullName, $utf8)
        if ($t -match "'MarketLabel'") { continue }
        $set = if ($l.Name -eq 'pt_br.php') { $pt } else { $en }
        $add = ($set.GetEnumerator() | ForEach-Object { "`t'$($_.Key)' => '$($_.Value)'," }) -join "`n"
        if ($l.Name -eq 'pt_br.php') { $t = [regex]::Replace($t, "[ \t]*'BuyingstoreInfoLabel'[^\r\n]*\r?\n", '') }   # evita chave duplicada
        $rx = [regex]'(return\s+array\(\s*)'
        if (-not $rx.IsMatch($t)) { throw "Formato inesperado em $($l.Name)" }
        $t = $rx.Replace($t, { param($m) $m.Groups[1].Value + "`n" + $add + "`n" }, 1)
        [IO.File]::WriteAllText($l.FullName, $t, $utf8)
    }
    Write-Host 'Fase 2 instalada: Mapas, Mercado, Drops raros e Roadmap nos menus. Recarregue o painel com Ctrl+F5.'
}
catch {
    Write-Warning "ERRO: $($_.Exception.Message) - restaurando backup..."
    foreach ($a in $alvos) { $b = Join-Path $bk ((Split-Path $a -Leaf) + '.pre-fase2'); if (Test-Path $b) { Copy-Item $b $a -Force } }
    throw
}
