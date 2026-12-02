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
# --- Passada logada: conta, ticket, personagem, loja de itens ---
function Add-Subs($rel, $pairs) { if (-not $Subs.Contains($rel)) { $Subs[$rel] = @() }; $Subs[$rel] = @($Subs[$rel]) + $pairs }
# Submenus (config\application.php, SubMenuItems): chave => valor antigo => novo
$SubMenu = @(
  @('gamelogin','Game Logins','Logins no jogo'), @('cplogin','CP Logins','Logins no painel'), @('emailchange','E-Mail Changes','Trocas de e-mail'),
  @('passchange','Password Changes','Trocas de senha'), @('passreset','Password Resets','Redefinições de senha'),
  @('index','List Accounts','Listar contas'), @('view','View Account','Ver conta'), @('changepass','Change Password','Mudar senha'),
  @('changemail','Change E-mail','Mudar e-mail'), @('changesex','Change Gender','Mudar gênero'), @('transfer','Transfer Credits','Transferir créditos'),
  @('xferlog','Credit Transfer History','Histórico de transferências'), @('cart','Go to Shopping Cart','Ir para o carrinho'),
  @('login','Login','Entrar'), @('create','Register','Registrar'), @('resetpass','Reset Password','Redefinir senha'),
  @('resend','Resend E-mail Confirmation','Reenviar confirmação por e-mail'), @('index','List Guilds','Listar guildas'),
  @('export','Export Guild Emblems','Exportar emblemas'), @('status','View Status','Ver status'), @('status-xml','View Status as XML','Ver status em XML'),
  @('index','Shop','Loja'), @('cart','Go to Cart','Ir para o carrinho'), @('checkout','Checkout','Finalizar compra'), @('clear','Empty Cart','Esvaziar carrinho'),
  @('pending','Pending Redemption','Resgates pendentes'), @('index','Make a Donation','Fazer uma doação'), @('history','Donation History','Histórico de doações'),
  @('trusted','Trusted PayPal E-mails','E-mails PayPal confiáveis'), @('index','IP Ban List','Lista de IPs banidos'), @('add','Add IP Ban','Banir IP'),
  @('staffindex','View Active','Ativos'), @('staffviewclosed','View Closed','Fechados'), @('staffsettings','Staff Settings','Configurações'), @('catcontrol','Category Control','Categorias'),
  @('index','Manage Pages','Gerenciar páginas'), @('add','Add New Page','Nova página'), @('index','Latest News','Últimas notícias'), @('manage','Manage','Gerenciar'), @('add','Add News','Adicionar notícia'),
  @('index','Vendors','Lojas abertas'), @('index','Buyers','Compradores'), @('index','List Items','Listar itens')
)
# Texto entre tags (exato) em paginas de jogador logado
$Exact = [ordered]@{
  'Account'='Conta'; 'Account ID'='ID da conta'; 'Amount'='Quantidade'; 'B. Experience'='EXP de base'; 'J. Experience'='EXP de classe'; 'Base Level'='Nível de base'
  'Broken'='Quebrado'; 'Character'='Personagem'; 'Character ID'='ID do personagem'; 'Character Name'='Nome do personagem'; 'Character Slot'='Slot do personagem'
  'Character Stats'='Atributos do personagem'; 'Child'='Filho(a)'; 'Current HP'='HP atual'; 'Current SP'='SP atual'; 'Death Count'='Mortes'; 'Father'='Pai'; 'Mother'='Mãe'
  'Guild'='Guilda'; 'Guild Name'='Nome da guilda'; 'Guild Position'='Cargo na guilda'; 'Homunculus'='Homúnculo'; 'Identified'='Identificado'; 'Item ID'='ID do item'
  'Job Class'='Classe'; 'Job Level'='Nível de classe'; 'Max HP'='HP máx.'; 'Max SP'='SP máx.'; 'Name'='Nome'; 'None'='Nenhum'; 'Not Applicable'='Não aplicável'
  'Online Status'='Status online'; 'Partner'='Parceiro(a)'; 'Party Leader'='Líder do grupo'; 'Party Name'='Nome do grupo'; 'Skill Points'='Pontos de habilidade'
  'Status Points'='Pontos de atributo'; 'Tax Level'='Nível de imposto'; 'Unknown'='Desconhecido'; 'Unknown Item'='Item desconhecido'; 'Viewing Character'='Personagem'
  'Yes'='Sim'; 'No'='Não'; 'There are no cart inventory items on this character.'='Este personagem não tem itens no carrinho.'
  'There are no inventory items on this character.'='Este personagem não tem itens no inventário.'; 'There are no other members in this party.'='Não há outros membros neste grupo.'
  'No such character was found.'='Personagem não encontrado.'; 'No such character found.'='Personagem não encontrado.'; 'Preferences'='Preferências'; 'Total Zeny:'='Zeny total:'
  'Required Information'='Informações obrigatórias'; 'Optional Additional Information'='Informações adicionais (opcional)'; 'Subject'='Assunto'; 'Category'='Categoria'
  'Tell us what happened'='Conte o que aconteceu'; 'Chatlog'='Log do chat'; 'Screenshot Proof'='Print como prova'; 'Video Capture'='Vídeo'
  'Characters Affected'='Personagens afetados'; 'All Characters'='Todos os personagens'; 'None on account'='Nenhum na conta'; 'Current Status'='Status atual'
  'Date/Time Submitted'='Data/hora do envio'; 'Team'='Equipe'; 'Chat Logs'='Logs do chat'; 'Screenshots'='Prints'; 'Reply By'='Resposta de'; 'Response'='Resposta'
  'Action'='Ação'; 'Actions'='Ações'; 'Timestamp'='Data/hora'; 'There are no replies to this ticket.'='Ainda não há respostas neste ticket.'
  'Purchase'='Comprar'; 'View Cart'='Ver carrinho'; 'Pending Redemption'='Resgates pendentes'; 'Item Name'='Item'; 'Quantity'='Quantidade'; 'Cost'='Custo'
  'Balance (Before)'='Saldo (antes)'; 'Balance (After)'='Saldo (depois)'; 'Purchase Date'='Data da compra'; 'Checkout'='Finalizar compra'
  'Purchase Information'='Informações da compra'; 'Purchase Items'='Comprar itens'; 'Items Currently in Your Cart:'='Itens no seu carrinho:'; 'Delete'='Excluir'
  'Donation Credits'='Créditos de doação'; 'Donate'='Doar'; 'Add to Cart'='Adicionar ao carrinho'; 'Remove from Cart'='Remover do carrinho'
}
$ExactFiles = @('themes\default\character\view.php','themes\default\character\prefs.php','themes\default\account\view.php','themes\default\servicedesk\create.php',
  'themes\default\servicedesk\view.php','themes\default\main\balance.php','themes\default\donate\index.php') +
  (Get-ChildItem (Join-Path $FluxDir 'themes\default\purchase') -Filter *.php | ForEach-Object { 'themes\default\purchase\' + $_.Name })
Add-Subs 'themes\default\character\view.php' @('<h3>Character Information for ','<h3>Informações de ','Other Party Members of ','Outros membros do grupo de ','Friends of ','Amigos de ','Cart Inventory Items of ','Itens do carrinho de ','Inventory Items of ','Itens do inventário de ','Account Bound','Vinculado à conta','Guild Bound','Vinculado à guilda','Party Bound','Vinculado ao grupo','Character Bound','Vinculado ao personagem')
Add-Subs 'themes\default\account\view.php' @('There is no pincode set! Please login via the game client now to secure your account.','Você ainda não definiu um PIN! Entre pelo cliente do jogo agora para proteger sua conta.','Account Bound','Vinculado à conta','Guild Bound','Vinculado à guilda','Party Bound','Vinculado ao grupo','Character Bound','Vinculado ao personagem')
Add-Subs 'modules\account\view.php' @("'Standard Account'", "'Conta padrão'")
Add-Subs 'themes\default\character\prefs.php' @('Viewing character preferences for “','Preferências do personagem “','” on <?php','” em <?php','Hide Character From "Who''s Online"','Ocultar personagem de "Quem está online"','Hide Current Map From "Who''s Online"','Ocultar mapa atual de "Quem está online"','Hide Character From "Zeny Ranking"','Ocultar personagem do "Ranking de zeny"','This will hide <?php echo $charName ?> altogether from the "Who''s Online" page.','Isto oculta <?php echo $charName ?> da página "Quem está online".','This will hide <?php echo $charName ?>''s current location from the "Who''s Online" page.','Isto oculta o mapa atual de <?php echo $charName ?> na página "Quem está online".','This will hide <?php echo $charName ?> from the "Zeny Ranking" page.','Isto oculta <?php echo $charName ?> da página "Ranking de zeny".','value="Modify Preferences"','value="Salvar preferências"')
Add-Subs 'themes\default\servicedesk\create.php' @('Type a very brief description about the ticket.','Descreva em poucas palavras o assunto do ticket.')
Add-Subs 'modules\servicedesk\create.php' @('No Chars Available','Nenhum personagem disponível')
Add-Subs 'modules\purchase\index.php' @("`$title = 'Item Shop';","`$title = 'Loja de itens';")
Add-Subs 'modules\purchase\cart.php' @('Your cart is currently empty.','Seu carrinho está vazio.')
Add-Subs 'modules\purchase\checkout.php' @('Your cart is currently empty.','Seu carrinho está vazio.')
Add-Subs 'themes\default\purchase\index.php' @('Items in this shop are purchased using <span class="keyword">donation credits</span> and not real money.  Donation Credits are rewarded to players who <a href="<?php echo $this->url(''donate'') ?>">make a donation to our server</a>, helping us cover the costs of maintaining and running the server.','Os itens desta loja são comprados com <span class="keyword">créditos de doação</span>, e não com dinheiro. Os créditos são dados a quem faz uma <a href="<?php echo $this->url(''donate'') ?>">doação ao servidor</a>, ajudando a cobrir os custos de mantê-lo no ar.',' Item Shop</h2>',' Loja de itens</h2>','There are currently no items for sale.','Não há itens à venda no momento.','Are you sure you want to remove this item from the item shop?','Tem certeza de que quer remover este item da loja?')
Add-Subs 'themes\default\purchase\pending.php' @('item(s) pending redemption.','item(ns) aguardando resgate.','You have <?php','Você tem <?php','You currently have no items pending redemption.','Você não tem itens aguardando resgate.','If you would like to make a purchase, please go to the','Para comprar, acesse a','>shop</a>','>loja</a>')
Add-Subs 'themes\default\purchase\checkout.php' @('The checkout process is fairly simple, and when you''re done you''ll be ready to redeem your items in-game through our <span class="keyword">Redemption NPC</span>.','O processo é simples e, ao terminar, você poderá resgatar seus itens no jogo com o <span class="keyword">NPC de Resgate</span>.','Your current subtotal is','Seu subtotal atual é de','credit(s).','crédito(s).','Your remaining balance after this purchase will be','Seu saldo após esta compra será de','After reviewing the below item information, you can proceed with your checkout by clicking the “Purchase Items” button.','Confira os itens abaixo e finalize clicando em “Comprar itens”.','Note: These items are for redemption on the','Obs.: estes itens são para resgate no servidor','server ONLY.','somente.')
Add-Subs 'themes\default\purchase\cart.php' @('value="Remove Selected Items from Cart"','value="Remover itens selecionados do carrinho"')
Add-Subs 'themes\default\main\balance.php' @('Donation Credits','Créditos de doação')
Add-Subs 'config\shopcategories.php' @("'Headgears'","'Chapéus'","'Wings'","'Asas'","'Armors'","'Armaduras'","'Weapons'","'Armas'","'Healing Items'","'Itens de cura'","'Miscellaneous'","'Diversos'","'Cards'","'Cartas'")
Add-Subs 'themes\default\purchase\index.php' @('<h3>Category: ','<h3>Categoria: ')
Add-Subs 'modules\donate\index.php' @("'Make a Donation'","'Fazer uma doação'")
Add-Subs 'modules\donate\trusted.php' @("'Trusted PayPal E-mails'","'E-mails PayPal confiáveis'")
Add-Subs 'modules\purchase\cart.php' @("'Shopping Cart'","'Carrinho'")
Add-Subs 'modules\purchase\checkout.php' @("'Checkout Area'","'Finalizar compra'")
Add-Subs 'modules\purchase\pending.php' @("'Pending Redemption'","'Resgates pendentes'")
# "Go back" -> "Voltar" nas paginas de jogador
$goBackDirs = 'character','castle','guild','item','monster','vending','buyingstore','ranking'
foreach ($d in $goBackDirs) { Get-ChildItem (Join-Path $FluxDir "themes\default\$d") -Filter *.php | ForEach-Object {
  $r = "themes\default\$d\" + $_.Name; if (-not $Subs.Contains($r)) { $Subs[$r] = @() }; $Subs[$r] = @($Subs[$r]) + @('>Go back</a>', '>Voltar</a>') } }
$files = @($files) + @($Subs.Keys + $ExactFiles | Where-Object { $files -notcontains $_ } | Select-Object -Unique)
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
        ServerStatusLoginLabel = 'Servidor de login'; ServerStatusCharLabel = 'Servidor de personagens'; ServerStatusMapLabel = 'Servidor de mapas'; MVPLogNotFound = 'Nenhum registro de MVP encontrado.'; VIPStateLabel = 'Status VIP' }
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

    # 8b) Texto exato entre tags
    foreach ($rel in $ExactFiles) {
        $x = Read-F $rel; $o = $x
        foreach ($k in $Exact.Keys) { $x = [regex]::Replace($x, '(>\s*)' + [regex]::Escape($k) + '(\s*<)', { param($m) $m.Groups[1].Value + $Exact[$k] + $m.Groups[2].Value }) }
        if ($x -ne $o) { Write-F $rel $x }
    }
    # 8c) Submenus do painel e rotulo do menu de tickets da equipe
    $c = Read-F 'config\application.php'
    foreach ($m in $SubMenu) { $c = [regex]::Replace($c, "('" + [regex]::Escape($m[0]) + "'\s*=>\s*)'" + [regex]::Escape($m[1]) + "'", { param($x) $x.Groups[1].Value + "'" + $m[2] + "'" }) }
    $c = $c -replace "(?s)('Service Desk'\s*=>\s*array\(\s*)'ServiceDeskLabel'", "`$1'StaffServiceDeskLabel'"
    Write-F 'config\application.php' $c
    foreach ($l in Get-ChildItem (Join-Path $FluxDir 'lang') -Filter *.php) {
        $rel = 'lang\' + $l.Name; $lt = Read-F $rel
        if ($lt -notmatch "'StaffServiceDeskLabel'") {
            $v = if ($l.Name -eq 'pt_br.php') { 'Tickets (equipe)' } else { 'Tickets (staff)' }
            $lt = ([regex]'(return\s+array\(\s*)').Replace($lt, { param($x) $x.Groups[1].Value + "`n`t'StaffServiceDeskLabel' => '$v',`n" }, 1)
            Write-F $rel $lt
        }
    }
    # 8d) Creditos de doacao escondidos (menus da conta/loja, saldo na conta e no cabecalho) enquanto as doacoes nao abrem.
    #     Para reativar: procure "REATIVAR creditos" em application.php, account\view.php e header.php.
    $c = Read-F 'config\application.php'
    if ($c -notmatch 'REATIVAR creditos') {
        $i = $c.IndexOf("'SubMenuItems'")
        $head = $c.Substring(0, $i); $tail = $c.Substring($i)
        foreach ($k in 'transfer', 'xferlog') { $tail = [regex]::Replace($tail, "(?m)^([ \t]*)('$k'\s*=>\s*'[^']*',?)[ \t]*\r?$", '$1//$2', 1) }
        $tail = [regex]::Replace($tail, "(?s)('account'\s*=>\s*array\(.*?)(\r?\n[ \t]*)('cart'\s*=>\s*'[^']*',)", '$1$2//$3', 1)
        foreach ($blkName in 'purchase', 'donate') {
            $tail = [regex]::Replace($tail, "(?s)(\r?\n)([ \t]*)('$blkName'\s*=>\s*array\(.*?\r?\n[ \t]*\),)", { param($m)
                $lines = ($m.Groups[2].Value + $m.Groups[3].Value) -split "\r?\n"
                $m.Groups[1].Value + (($lines | ForEach-Object { '//' + $_ }) -join "`n") }, 1)
        }
        $c = $head + $tail
        $c = $c.Replace("'SubMenuItems'", "// REATIVAR creditos: remova as barras // dos itens transfer/xferlog/cart (account) e dos blocos purchase/donate.`n`t'SubMenuItems'")
        Write-F 'config\application.php' $c
    }
    $av = Read-F 'themes\default\account\view.php'
    if ($av -notmatch 'REATIVAR creditos') {
        $av = [regex]::Replace($av, "(?s)([ \t]*)(<th><\?php echo htmlspecialchars\(Flux::message\('CreditBalanceLabel'\)\) \?></th>.*?</td>)",
            { param($m) $m.Groups[1].Value + "<?php if (false): /* REATIVAR creditos de doacao: troque false por true */ ?>`n" + $m.Value + "`n" + $m.Groups[1].Value + "<?php endif ?>" }, 1)
        Write-F 'themes\default\account\view.php' $av
    }
    $hd = Read-F 'themes\default\header.php'
    if ($hd -notmatch 'REATIVAR creditos') {
        $hd = $hd.Replace("<?php if (in_array(`$params->get('module'), array('donate', 'purchase'))) include", "<?php /* REATIVAR creditos de doacao: remova o 'false &&' */ if (false && in_array(`$params->get('module'), array('donate', 'purchase'))) include")
        Write-F 'themes\default\header.php' $hd
    }
    Write-Host 'Fase 3 aplicada. Recarregue o painel com Ctrl+F5.'
}
catch {
    Write-Warning "ERRO: $($_.Exception.Message) - restaurando backup..."
    foreach ($r in $files) { $b = Get-Bk $r; if (Test-Path $b) { Copy-Item $b (Join-Path $FluxDir $r) -Force } }
    throw
}
