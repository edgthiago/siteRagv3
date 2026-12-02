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
        AccountCreateHeading = 'Registrar'; ResetPassTitle = 'Redefinir senha'; ResetPwTitle = 'Redefinir senha'; EmailConfirmTitle = 'Confirmar e-mail' }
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

    Write-Host 'Fase 3 aplicada. Recarregue o painel com Ctrl+F5.'
}
catch {
    Write-Warning "ERRO: $($_.Exception.Message) - restaurando backup..."
    foreach ($r in $files) { $b = Get-Bk $r; if (Test-Path $b) { Copy-Item $b (Join-Path $FluxDir $r) -Force } }
    throw
}
