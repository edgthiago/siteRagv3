<#
.SYNOPSIS
  Coloca os rankings do FluxCP (jogadores, guildas, zeny, mortes, MVP) no menu, em portugues, e
  remove os links sociais de modelo (facebook.com/<change_me>). Sem segredos. Com backup e -Restaurar.

.DESCRIPTION
  Altera (backup em <FluxDir>\backup-wiki\config, arquivos *.pre-rankings): config\application.php e lang\*.php.
  A traducao do texto das paginas de ranking vem de js/flux-pt.js (site), carregado pelo footer do tema.
  O FluxCP desta versao nao tem ranking de PvP; "Mortes" (death) e o mais proximo.
#>
[CmdletBinding()]
param([string]$FluxDir = 'C:\fluxcp', [switch]$Restaurar)
$ErrorActionPreference = 'Stop'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$bk = Join-Path $FluxDir 'backup-wiki\config'
$app = Join-Path $FluxDir 'config\application.php'
$langs = Get-ChildItem (Join-Path $FluxDir 'lang') -Filter *.php
$alvos = @($app) + ($langs | ForEach-Object FullName)

if ($Restaurar) {
    foreach ($a in $alvos) { $b = Join-Path $bk ((Split-Path $a -Leaf) + '.pre-rankings'); if (Test-Path $b) { Copy-Item $b $a -Force; Write-Host "restaurado: $a" } }
    Remove-Item (Join-Path $FluxDir 'modules\ranking\index.php') -Force -ErrorAction SilentlyContinue
    return
}

foreach ($a in $alvos) {   # backup (nao sobrescreve um backup anterior)
    $b = Join-Path $bk ((Split-Path $a -Leaf) + '.pre-rankings')
    if (-not (Test-Path $b)) { New-Item -ItemType Directory -Force $bk | Out-Null; Copy-Item $a $b; Write-Host "backup: $b" }
}

try {
    $c = [IO.File]::ReadAllText($app, $utf8)

    # 1) menu "Rankings" (sai o item unico em Informacoes)
    if ($c -notmatch "'RankingLabel'") {
        $c = [regex]::Replace($c, "[ \t]*'RankingInfoLabel'\s*=>\s*array\('module' => 'ranking', 'action' => 'character'\),\r?\n", '')
        $menu = "`t`t'RankingLabel'`t`t=> array(`n" +
                "`t`t`t'RankingCharLabel'`t=> array('module' => 'ranking', 'action' => 'character'),`n" +
                "`t`t`t'RankingGuildLabel'`t=> array('module' => 'ranking', 'action' => 'guild'),`n" +
                "`t`t`t'RankingZenyLabel'`t=> array('module' => 'ranking', 'action' => 'zeny'),`n" +
                "`t`t`t'RankingDeathLabel'`t=> array('module' => 'ranking', 'action' => 'death'),`n" +
                "`t`t`t'RankingMVPLabel'`t=> array('module' => 'ranking', 'action' => 'mvp'),`n" +
                "`t`t),`n"
        $rx = [regex]"(\t+'DatabaseLabel'\s*=>\s*array\()"
        if (-not $rx.IsMatch($c)) { throw "Nao achei 'DatabaseLabel' no menu" }
        $c = $rx.Replace($c, { param($m) $menu + $m.Groups[1].Value }, 1)
    }

    # 2) links sociais de modelo (<change_me>, <link_to_RMS>) saem do menu
    $c = [regex]::Replace($c, "(?s)[ \t]*'SocialLabel'\s*=>\s*array\(.*?\),\r?\n\t\t\),\r?\n", '')
    $c = [regex]::Replace($c, "(?s)[ \t]*'SocialLabel'\s*=>\s*array\(\r?\n.*?<link_to_RMS>.*?\r?\n\t\t\),\r?\n", '')

    # 3) submenu lateral de ranking em portugues, com todos os rankings
    $sub = "'ranking'`t`t=> array(`n" +
           "`t`t`t'character'`t`t=> 'Jogadores',`n`t`t`t'guild'`t`t`t=> 'Guildas',`n`t`t`t'zeny'`t`t`t=> 'Zeny',`n" +
           "`t`t`t'death'`t`t`t=> 'Mortes',`n`t`t`t'mvp'`t`t`t=> 'MVPs',`n`t`t`t'alchemist'`t`t=> 'Alquimistas',`n" +
           "`t`t`t'blacksmith'`t=> 'Ferreiros',`n`t`t`t'homunculus'`t=> 'Homúnculos'`n`t`t),"
    $c = [regex]::Replace($c, "(?s)'ranking'\s*=>\s*array\(\s*'character'\s*=>\s*'[^']*',.*?\),", { param($m) $sub }, 1)
    # 3b) menu Donations (Purchase/Donate) oculto enquanto as doacoes nao estao abertas.
    #     Para reativar: restaure o bloco do backup (application.php.pre-rankings) ou rode -Restaurar.
    $c = [regex]::Replace($c, "(?s)[ \t]*'DonationsLabel'\s*=>\s*array\(.*?\),\r?\n\t\t\),\r?\n",
        "`t`t// Menu Donations oculto: as doacoes ainda nao estao abertas (bloco removido por install-flux-rankings.ps1).`n")
    [IO.File]::WriteAllText($app, $c, $utf8)

    # 4) rotulos nos arquivos de idioma (portugues no pt_br; ingles nos demais)
    $pt = [ordered]@{ RankingLabel = 'Rankings'; RankingCharLabel = 'Jogadores por nível'; RankingGuildLabel = 'Guildas'; RankingZenyLabel = 'Zeny'; RankingDeathLabel = 'Mortes'; RankingMVPLabel = 'MVPs' }
    $en = [ordered]@{ RankingLabel = 'Rankings'; RankingCharLabel = 'Players by level'; RankingGuildLabel = 'Guilds'; RankingZenyLabel = 'Zeny'; RankingDeathLabel = 'Deaths'; RankingMVPLabel = 'MVPs' }
    foreach ($l in $langs) {
        $t = [IO.File]::ReadAllText($l.FullName, $utf8)
        if ($t -match "'RankingLabel'") { continue }
        $set = if ($l.Name -eq 'pt_br.php') { $pt } else { $en }
        $add = ($set.GetEnumerator() | ForEach-Object { "`t'$($_.Key)' => '$($_.Value)'," }) -join "`n"
        $rx = [regex]'(return\s+array\(\s*)'
        if (-not $rx.IsMatch($t)) { throw "Formato inesperado em $($l.Name)" }
        $t = $rx.Replace($t, { param($m) $m.Groups[1].Value + "`n" + $add + "`n" }, 1)
        [IO.File]::WriteAllText($l.FullName, $t, $utf8)
    }
    # 5) /?module=ranking (sem acao) abre o ranking de jogadores (antes dava 404)
    $src = Join-Path $PSScriptRoot 'fluxcp-rankings\modules\ranking\index.php'
    $dst = Join-Path $FluxDir 'modules\ranking\index.php'
    if (Test-Path $src) { Copy-Item $src $dst -Force; Write-Host 'copiado: modules\ranking\index.php' }

    Write-Host 'Rankings no menu. Recarregue o painel com Ctrl+F5.'
}
catch {
    Write-Warning "ERRO: $($_.Exception.Message) - restaurando backup..."
    foreach ($a in $alvos) { $b = Join-Path $bk ((Split-Path $a -Leaf) + '.pre-rankings'); if (Test-Path $b) { Copy-Item $b $a -Force } }
    throw
}
