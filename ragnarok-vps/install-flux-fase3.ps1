<#
.SYNOPSIS
  Fase 3 do FluxCP: nome RagnaVerse, textos em portugues (login e menu admin), esconde Re-Install
  e Doacoes (menu do topo). Sem segredos. Com backup e -Restaurar.

.DESCRIPTION
  Altera (backup em <FluxDir>\backup-wiki\fase3, arquivos *.pre-fase3):
    config\servers.php        ServerName 'FluxRO' -> 'RagnaVerse' (so o valor; senhas nao sao tocadas)
    config\application.php    itens do menu admin com chaves proprias (AdminAccountLabel/AdminCharacterLabel,
                              para nao colidir com o menu do jogador); Re-Install comentado; SiteTitle conferido
    lang\*.php                rotulos do menu admin (portugues no pt_br)
    themes\default\main\loginbox.php   "You are currently logged in as..." em portugues
    themes\default\header.php          link Doacoes do menu do topo comentado
  Para reativar Doacoes/Re-Install: procure "REATIVAR" nos arquivos acima ou rode -Restaurar.
#>
[CmdletBinding()]
param([string]$FluxDir = 'C:\fluxcp', [switch]$Restaurar)
$ErrorActionPreference = 'Stop'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$bk = Join-Path $FluxDir 'backup-wiki\fase3'
$files = @(
    'config\servers.php', 'config\application.php',
    'themes\default\main\loginbox.php', 'themes\default\header.php', 'themes\default\footer.php'
) + (Get-ChildItem (Join-Path $FluxDir 'lang') -Filter *.php | ForEach-Object { 'lang\' + $_.Name })


# Textos fixos em ingles de paginas de jogador (arquivo => pares antigo/novo, troca literal e idempotente)
$Subs = [ordered]@{
  'modules\character\online.php'   = @("`$title = ""Who's Online"";", "`$title = 'Quem está online';")
  'modules\character\mapstats.php' = @("`$title = 'Map Statistics';", "`$title = 'Estatísticas de mapa';")
  'modules\ranking\alchemist.php'  = @("'Alchemist Ranking'", "'Ranking de alquimistas'")
  'modules\ranking\blacksmith.php' = @("'Blacksmith Ranking'", "'Ranking de ferreiros'")
  'modules\ranking\character.php'  = @("'Character Ranking'", "'Ranking de personagens'")
  'modules\ranking\death.php'      = @("'Death Ranking'", "'Ranking de mortes'")
  'modules\ranking\guild.php'      = @("'Guild Ranking'", "'Ranking de guildas'")
  'modules\ranking\homunculus.php' = @("'Homunculus Ranking'", "'Ranking de homúnculos'")
  'modules\ranking\mvp.php'        = @("'MVP Ranking'", "'Ranking de MVPs'")
  'modules\ranking\zeny.php'       = @("'Zeny Ranking'", "'Ranking de zeny'")
  'modules\castle\index.php'       = @("`$title = 'Castles';", "`$title = 'Castelos';")
  'modules\vending\index.php'      = @("`$title = 'Vendors';", "`$title = 'Lojas abertas';")
  'modules\buyingstore\index.php'  = @("`$title = 'Buyers';", "`$title = 'Compradores';")
  'modules\monster\index.php'      = @("'List Monsters'", "'Listar monstros'")
  'modules\monster\view.php'       = @("'Viewing Monster'", "'Monstro'", '"Viewing Monster (', '"Monstro (')
  'modules\item\index.php'         = @("'List Items'", "'Listar itens'")
  'modules\item\iteminfo.php'      = @("'Item Info'", "'Informações do item'")
  'modules\item\view.php'          = @("'Viewing Item'", "'Item'", '"Viewing Item (', '"Item (')
  'themes\default\character\online.php'   = @("Who's Online?</h2>", 'Quem está online?</h2>', 'Showing players on-line ', 'Jogadores conectados em ', 'No characters found on ', 'Nenhum personagem online em ')
  'themes\default\character\mapstats.php' = @('<h2>Map Statistics</h2>', '<h2>Estatísticas de mapa</h2>', 'No players found on any maps.', 'Nenhum jogador em nenhum mapa.')
  'themes\default\character\index.php'    = @('No characters found.', 'Nenhum personagem encontrado.')
  'themes\default\castle\index.php'       = @('This page shows what castles are activated and which guilds own them.', 'Esta página mostra quais castelos estão ativos e quais guildas os dominam.', 'No castles found.', 'Nenhum castelo encontrado.')
  'themes\default\guild\index.php'        = @('No guilds found.', 'Nenhuma guilda encontrada.')
  'themes\default\item\index.php'         = @('No items found.', 'Nenhum item encontrado.')
  'themes\default\buyingstore\index.php'  = @('No Buyers found.', 'Nenhum comprador encontrado.')
  'themes\default\item\view.php'          = @('Not For Sale', 'Não está à venda', 'Both (Male and Female)', 'Ambos (masculino e feminino)')
  'themes\default\monster\view.php'       = @('Monster Skills for “', 'Habilidades de “', 'No skills found for ', 'Nenhuma habilidade encontrada para ')
  'themes\default\footer.php'             = @('Page generated in', 'Página gerada em', 'second(s).', 'segundo(s).', 'Number of queries executed:', 'Consultas executadas:', 'Gzip Compression: <strong>Enabled</strong>', 'Compressão Gzip: <strong>ativada</strong>')
}
foreach ($rk in 'ranking\alchemist','ranking\blacksmith','ranking\character','ranking\death','ranking\guild','ranking\homunculus','ranking\mvp','ranking\zeny') {
  $nm = @{ alchemist='Alchemist Ranking|Ranking de alquimistas'; blacksmith='Blacksmith Ranking|Ranking de ferreiros'; character='Character Ranking|Ranking de personagens'; death='Death Ranking|Ranking de mortes'; guild='Guild Ranking|Ranking de guildas'; homunculus='Homunculus Ranking|Ranking de homúnculos'; mvp='MVP Ranking|Ranking de MVPs'; zeny='Zeny Ranking|Ranking de zeny' }[$rk.Split('\')[1]].Split('|')
  $Subs["themes\default\$rk.php"] = @("<h2>$($nm[0])</h2>", "<h2>$($nm[1])</h2>")
}
foreach ($r in 'themes\default\item\index.php', 'themes\default\item\view.php', 'themes\default\monster\view.php', 'themes\default\monster\index.php') {
  if (-not $Subs.Contains($r)) { $Subs[$r] = @() }
  $Subs[$r] = @($Subs[$r]) + @('>Yes</', '>Sim</', '>No</', '>Não</', 'Go to Item Shop', 'Ir para a loja de itens')
}
$Subs['themes\default\castle\index.php'] = @($Subs['themes\default\castle\index.php']) + @('<h2>Castles</h2>', '<h2>Castelos</h2>')
# "Go back" -> "Voltar" nas paginas de jogador
$goBackDirs = 'character','castle','guild','item','monster','vending','buyingstore','ranking'
foreach ($d in $goBackDirs) { Get-ChildItem (Join-Path $FluxDir "themes\default\$d") -Filter *.php | ForEach-Object {
  $r = "themes\default\$d\" + $_.Name; if (-not $Subs.Contains($r)) { $Subs[$r] = @() }; $Subs[$r] = @($Subs[$r]) + @('>Go back</a>', '>Voltar</a>') } }
$files = @($files) + @($Subs.Keys | Where-Object { $files -notcontains $_ })
function Get-Bk($rel) { Join-Path $bk (($rel -replace '[\\/]', '__') + '.pre-fase3') }

if ($Restaurar) {
    foreach ($r in $files) { $b = Get-Bk $r; if (Test-Path $b) { Copy-Item $b (Join-Path $FluxDir $r) -Force; Write-Host "restaurado: $r" } }
    return
}

New-Item -ItemType Directory -Force $bk | Out-Null
foreach ($r in $files) {   # backup (nao sobrescreve um backup anterior)
    $b = Get-Bk $r
    if (-not (Test-Path $b)) { Copy-Item (Join-Path $FluxDir $r) $b; Write-Host "backup: $b" }
}
function Read-F($rel) { [IO.File]::ReadAllText((Join-Path $FluxDir $rel), $utf8) }
function Write-F($rel, $txt) { [IO.File]::WriteAllText((Join-Path $FluxDir $rel), $txt, $utf8) }

try {
    # 1) Nome do servidor
    $s = Read-F 'config\servers.php'
    $s = $s -replace "('ServerName'\s*=>\s*)'FluxRO'", "`$1'RagnaVerse'"
    Write-F 'config\servers.php' $s

    # 1b) Marcadores de schema do FluxCP ficam em data\logs\schemas\<db>\<ServerName>\. Sem copia para o nome novo,
    #     o FluxCP acha que faltam migracoes e manda todas as paginas para o instalador (modules/install).
    foreach ($db in Get-ChildItem (Join-Path $FluxDir 'data\logs\schemas') -Directory) {
        $old = Join-Path $db.FullName 'FluxRO'; $new = Join-Path $db.FullName 'RagnaVerse'
        if (Test-Path $old) {
            New-Item -ItemType Directory -Force $new | Out-Null
            Get-ChildItem $old -Recurse -File | ForEach-Object {
                $rel = $_.FullName.Substring($old.Length + 1) -replace '^FluxRO(?=[\\/])', 'RagnaVerse'
                $dst = Join-Path $new $rel   # charmapdb: <db>\<servidor>\<char/map>\*
                if (-not (Test-Path $dst)) { New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null; Copy-Item $_.FullName $dst }
            }
        }
    }
    $c = Read-F 'config\application.php'
    $c = $c -replace "('SiteTitle'\s*=>\s*)'[^']*'", "`$1'RagnaVerse'"

    # 2) Menu admin: chaves proprias (AccountLabel/CharacterLabel tambem sao usados no menu do jogador)
    $c = $c -replace "'AccountLabel'(\s*)=> array\('module' => 'account'\)", "'AdminAccountLabel'`$1=> array('module' => 'account')"
    $c = $c -replace "'CharacterLabel'(\s*)=> array\('module' => 'character'\)", "'AdminCharacterLabel'`$1=> array('module' => 'character')"

    # 3) Re-Install escondido
    if ($c -notmatch 'REATIVAR Re-Install') {
        $c = [regex]::Replace($c, "[ \t]*('ReInstallLabel'\s*=>\s*array\('module' => 'install', 'action' => 'reinstall'\),)",
            "`t`t`t// REATIVAR Re-Install: remova as barras da linha abaixo.`n`t`t`t//`$1")
    }
    # 4) Doacoes: o bloco do menu ja esta comentado (install-flux-rankings.ps1); marca como REATIVAR
    $c = $c -replace '// Menu Donations oculto:', '// REATIVAR Doacoes (restaure o bloco DonationsLabel do backup e AcceptDonations=true). Menu Donations oculto:'
    Write-F 'config\application.php' $c

    # 5) Idiomas: rotulos do menu admin
    $pt = [ordered]@{ AccountLabel = 'Conta'; AdminAccountLabel = 'Contas'; AdminCharacterLabel = 'Personagens'; CPLogsLabel = 'Logs do painel'; PagesLabel = 'Páginas'
        GuildsLabel = 'Guildas'; IPBanListLabel = 'Lista de IPs banidos'; rALogsLabel = 'Logs do rAthena'; SendMailLabel = 'Enviar e-mail'
        WCTitleLabel = 'Comandos web'; FluxAdminLabel = 'Administração'
        MainMenuLabel = 'Menu principal'; HomeLabel = 'Início'; RulesLabel = 'Regras'; InformationLabel = 'Informações'; DatabaseLabel = 'Banco de dados'
        ItemDatabaseLabel = 'Banco de itens'; MobDatabaseLabel = 'Banco de monstros'; MapStaticsLabel = 'Estatísticas de mapa'; WhosOnlineLabel = 'Quem está online'
        AccountCreateHeading = 'Registrar'; ResetPassTitle = 'Redefinir senha'; ResetPwTitle = 'Redefinir senha'; EmailConfirmTitle = 'Confirmar e-mail'
        ServerStatusLoginLabel = 'Servidor de login'; ServerStatusCharLabel = 'Servidor de personagens'; ServerStatusMapLabel = 'Servidor de mapas'; MVPLogNotFound = 'Nenhum registro de MVP encontrado.' }
    $en = [ordered]@{ AdminAccountLabel = 'Accounts'; AdminCharacterLabel = 'Characters' }
    foreach ($l in Get-ChildItem (Join-Path $FluxDir 'lang') -Filter *.php) {
        $rel = 'lang\' + $l.Name; $t = Read-F $rel
        $isPt = $l.Name -eq 'pt_br.php'
        $set = if ($isPt) { $pt } else { $en }
        foreach ($k in $set.Keys) {
            $v = $set[$k]
            $rx = [regex]("(?m)^(\s*'" + [regex]::Escape($k) + "'\s*=>\s*)'[^']*'")
            if ($rx.IsMatch($t)) { $t = $rx.Replace($t, { param($m) $m.Groups[1].Value + "'" + $v + "'" }) }
            elseif ($t -notmatch "'$k'") {
                $t = ([regex]'(return\s+array\(\s*)').Replace($t, { param($m) $m.Groups[1].Value + "`n`t'$k' => '$v',`n" }, 1)
            }
        }
        Write-F $rel $t
    }

    # 6) Caixa de login em portugues
    $lb = Read-F 'themes\default\main\loginbox.php'
    $lb = $lb.Replace('You are currently logged in as', 'Você está conectado como').Replace('title="View account"', 'title="Ver conta"')
    $lb = $lb.Replace("`n				on <?php echo htmlspecialchars(`$session->serverName) ?>.", "`n				em <?php echo htmlspecialchars(`$session->serverName) ?>.")
    $lb = $lb.Replace('Your preferred server is:', 'Seu servidor preferido:').Replace('<strong>Admin</strong>:', '<strong>Administração</strong>:')
    Write-F 'themes\default\main\loginbox.php' $lb

    # 6b) Rodape: Tema/Idioma/Powered by em portugues
    $f = Read-F 'themes\default\footer.php'
    $f = $f.Replace('<span>Theme:', '<span>Tema:').Replace('<span>Language:', '<span>Idioma:').Replace('<strong>Powered by <a', '<strong>Feito com <a')
    Write-F 'themes\default\footer.php' $f

    # 7) Header: Doacoes sai do menu do topo (comentado, com aviso para reativar)
    $h = Read-F 'themes\default\header.php'
    if ($h -notmatch 'REATIVAR Doa') {
        $h = $h.Replace('<a href="/doacoes.html">Doações</a></nav>', '<?php /* REATIVAR Doações quando abertas: <a href="/doacoes.html">Doações</a> */ ?></nav>')
    }
    Write-F 'themes\default\header.php' $h

    # 8) Textos fixos de paginas de jogador
    foreach ($rel in $Subs.Keys) {
        $pairs = @($Subs[$rel]); if (-not $pairs.Count) { continue }
        $x = Read-F $rel; $o = $x
        for ($i = 0; $i -lt $pairs.Count; $i += 2) { $x = $x.Replace($pairs[$i], $pairs[$i + 1]) }
        if ($rel -match 'item\\(index|view)\.php$') { $x = [regex]::Replace($x, '(?m)^(\s*)No(\s*)$', '${1}Não${2}'); $x = [regex]::Replace($x, '(?m)^(\s*)Yes(\s*)$', '${1}Sim${2}') }
        if ($x -ne $o) { Write-F $rel $x }
    }

    Write-Host 'Fase 3 aplicada. Recarregue o painel com Ctrl+F5.'
}
catch {
    Write-Warning "ERRO: $($_.Exception.Message) - restaurando backup..."
    foreach ($r in $files) { $b = Get-Bk $r; if (Test-Path $b) { Copy-Item $b (Join-Path $FluxDir $r) -Force } }
    throw
}
