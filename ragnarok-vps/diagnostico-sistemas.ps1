<#
.SYNOPSIS
  Diagnostico dos sistemas nativos do rAthena (SO LE, nao muda nada e nao reinicia nada).
  Mostra o que esta ligado ou desligado, de onde veio o valor e o que testar no jogo.

.DESCRIPTION
  Le, na mesma ordem do rAthena (o ultimo vence):
    conf\battle\*.conf  ->  conf\import\battle_conf.txt   (feature.*, mvp_tomb_enabled, rare_drop_announce, rates...)
    conf\inter_athena.conf -> conf\import\inter_conf.txt   (party_share_level)
  E tambem:
    PACKETVER e ofuscacao de pacotes (C:\rathena-ebg e C:\rathena, src\custom e src\config)
    comandos do jogador comum (grupo 0) em conf\groups.yml e conf\import\groups.yml
    premios do check-in em db\import\attendance.yml (cobre o mes de hoje?)
  O relatorio vai para a tela e para C:\ragnaverse\diagnostico-sistemas-<data>.txt
  (pode mandar esse arquivo para o Claude do GitHub atualizar o site com o que esta ligado).

  Ligar/desligar um sistema = linha em conf\import\battle_conf.txt (ex.: feature.banking: on) + reiniciar o
  map-server (derruba os jogadores: decisao do dono). Este script NAO faz isso.

.EXAMPLE
  .\diagnostico-sistemas.ps1
  .\diagnostico-sistemas.ps1 -RathenaDir D:\rathena -SemArquivo
#>
[CmdletBinding()]
param(
    [string]$RathenaDir = 'C:\rathena',
    [string]$BuildDir   = 'C:\rathena-ebg',   # fonte que gerou os .exe (VIP/BG); PACKETVER vem daqui primeiro
    [string]$SaidaDir   = 'C:\ragnaverse',
    [switch]$SemArquivo
)
$ErrorActionPreference = 'Stop'
$linhas = New-Object System.Collections.Generic.List[string]
function Linha([string]$t = '', [string]$cor = 'Gray') { Write-Host $t -ForegroundColor $cor; $linhas.Add($t) }
function Titulo([string]$t) { Linha ''; Linha "== $t ==" 'Cyan' }

if (-not (Test-Path (Join-Path $RathenaDir 'conf'))) { throw "Nao encontrei $RathenaDir\conf. Use -RathenaDir <pasta do rAthena>." }

# ---------- leitura de conf (chave: valor), guardando de qual arquivo veio ----------
function Ler-Conf([string[]]$Arquivos) {
    $v = @{}
    foreach ($a in $Arquivos) {
        $p = Join-Path $RathenaDir $a
        if (-not (Test-Path $p)) { continue }
        foreach ($l in [IO.File]::ReadAllLines($p)) {
            $l = $l.Trim()
            if ($l -eq '' -or $l.StartsWith('//') -or $l -match '^import\s*:') { continue }
            if ($l -match '^([A-Za-z0-9_.]+)\s*:\s*(.*?)\s*(//.*)?$') {
                $v[$Matches[1].ToLower()] = [pscustomobject]@{ Valor = $Matches[2]; Origem = $a }
            }
        }
    }
    return $v
}

# mesma ordem do conf\battle_athena.conf
$battleArqs = 'battle','battleground','client','drops','exp','feature','gm','guild','homunc','instance','items','monster','misc','party','pet','player','skill','status' |
    ForEach-Object { "conf\battle\$_.conf" }
$battleArqs += 'conf\import\battle_conf.txt'
$bat   = Ler-Conf $battleArqs
$inter = Ler-Conf @('conf\inter_athena.conf', 'conf\import\inter_conf.txt')

function Ligado($valor) { return @('on', 'yes', 'true', '1') -contains ("$valor".Trim().ToLower()) }
function Origem($o) { if ($o -like 'conf\import\*') { return "$o (mudado pelo dono)" } return "$o (padrao)" }

Linha "Diagnostico dos sistemas - $(Get-Date -Format 'dd/MM/yyyy HH:mm') - $RathenaDir" 'White'
Linha 'Somente leitura: nada foi alterado.'
if (-not (Test-Path (Join-Path $RathenaDir 'conf\import\battle_conf.txt'))) { Linha 'AVISO: conf\import\battle_conf.txt nao existe (tudo esta no padrao).' 'Yellow' }

# ---------- 1. sistemas (feature.* e afins) ----------
Titulo '1. Sistemas do jogo'
# chave, nome em portugues, o que testar com uma conta comum
$sistemas = @(
    @('mvp_tomb_enabled',           'Tumulo de MVP',                'Matar um MVP: aparece um tumulo com quem matou e a hora'),
    @('feature.banking',            'Banco de zeny',                'Abrir o banco pela janela de status (botao do banco) e depositar'),
    @('feature.buying_store',       'Lojas de compra',              'Mercador: habilidade/item de loja de compra (Bulk Buyer Shop License)'),
    @('feature.search_stores',      'Busca de lojas (catalogo)',    'Usar o Catalogo Universal e procurar um item a venda'),
    @('feature.refineui',           'Janela de refino',             'Falar com o refinador: abre a janela com chance e materiais'),
    @('feature.equipswitch',        'Troca de equipamento',         'Janela de equipamento: aba de troca rapida (Switch)'),
    @('feature.petevolution',       'Evolucao de pet',              'Janela do pet: opcao de evoluir (com os itens pedidos)'),
    @('feature.petautofeed',        'Pet se alimenta sozinho',      'Janela do pet: marcar alimentacao automatica'),
    @('feature.homunculus_autofeed','Homunculo se alimenta sozinho','Janela do homunculo: marcar alimentacao automatica'),
    @('feature.stylist',            'Estilista',                    'NPC/janela de estilista: mudar cabelo, cor e roupa'),
    @('feature.itemlink',           'Link de item no chat',         'Arrastar um item para o chat (Ctrl+clique) e outro jogador abrir'),
    @('feature.mesitemlink',        'Link de item em falas de NPC', 'Visto em falas de NPC que mostram itens'),
    @('feature.attendance',         'Check-in diario',              'Logar com conta comum: a janela de check-in abre (ver item 4)'),
    @('feature.achievement',        'Conquistas',                   'Abrir a janela de conquistas (Alt+H no cliente novo)'),
    @('feature.autotrade',          'Loja com vendedor ausente',    '@autotrade com loja aberta (comando so do grupo que tiver)'),
    @('feature.barter',             'Lojas de troca (barter)',      'Usada pela Loja de Eventos (Poring Coin): ja em uso'),
    @('feature.roulette',           'Roleta',                       'Botao da roleta no cliente (precisa de premios no db)'),
    @('feature.bgqueue',            'Fila de Battleground',         'Ja em uso pela BG'),
    @('feature.auction',            'Leilao',                       'Normalmente desligado em pre-renovacao'),
    @('feature.privateairship',     'Aeronave particular',          'Item de aeronave particular (renovacao)')
)
$conhecidas = @{}
foreach ($s in $sistemas) {
    $conhecidas[$s[0]] = $true
    $e = $bat[$s[0]]
    if (-not $e) { Linha ("  [ ?? ] {0,-30} chave {1} nao encontrada" -f $s[1], $s[0]) 'Yellow'; continue }
    $on = Ligado $e.Valor
    $marca = if ($on) { '[ LIGADO    ]' } else { '[ DESLIGADO ]' }
    Linha ("  $marca {0,-30} {1}: {2}  <- {3}" -f $s[1], $s[0], $e.Valor, (Origem $e.Origem)) $(if ($on) { 'Green' } else { 'DarkYellow' })
    if ($on) { Linha ("               testar: {0}" -f $s[2]) 'DarkGray' }
}
# anuncio de drop raro: numero (0 = desligado), em 0,01%
$r = $bat['rare_drop_announce']
if ($r) {
    $n = 0; [void][int]::TryParse($r.Valor, [ref]$n)
    if ($n -gt 0) { Linha ("  [ LIGADO    ] {0,-30} anuncia itens com chance de {1}% ou menos  <- {2}" -f 'Anuncio de drop raro', ($n / 100), (Origem $r.Origem)) 'Green' }
    else { Linha ("  [ DESLIGADO ] {0,-30} rare_drop_announce: 0  <- {1}" -f 'Anuncio de drop raro', (Origem $r.Origem)) 'DarkYellow' }
    Linha '               obs.: com drop muito alto (teste) quase nada conta como raro; ligar depois das rates definitivas.' 'DarkGray'
}
$outras = $bat.Keys | Where-Object { $_ -like 'feature.*' -and -not $conhecidas.ContainsKey($_) } | Sort-Object
if ($outras) {
    Linha ''
    Linha '  Outras opcoes feature.* (ajustes finos):'
    foreach ($k in $outras) { Linha ("    {0} = {1}  <- {2}" -f $k, $bat[$k].Valor, (Origem $bat[$k].Origem)) 'DarkGray' }
}

# ---------- 2. rates e mecanicas (o que o site mostra) ----------
Titulo '2. Rates e mecanicas (o site le estes mesmos valores)'
function Mostra([string]$k, [string]$nome, $tab = $bat) {
    $e = $tab[$k]
    if ($e) { Linha ("  {0,-34} {1,-8} ({2})  <- {3}" -f $nome, $e.Valor, $k, (Origem $e.Origem)) }
    else { Linha ("  {0,-34} nao encontrado ({1})" -f $nome, $k) 'Yellow' }
}
Mostra 'base_exp_rate' 'EXP de base (100 = 1x)'
Mostra 'job_exp_rate' 'EXP de classe (100 = 1x)'
Mostra 'item_rate_common' 'Drop comum (100 = 1x)'
Mostra 'item_rate_equip' 'Drop de equipamento'
Mostra 'item_rate_card' 'Drop de carta'
Mostra 'item_rate_common_mvp' 'Drop dos MVPs (comum)'
Mostra 'item_rate_card_mvp' 'Drop dos MVPs (carta)'
Mostra 'item_rate_mvp' 'Premio de MVP (item direto)'
Mostra 'mvp_exp_rate' 'EXP de MVP'
Mostra 'quest_exp_rate' 'EXP de quests'
Mostra 'max_parameter' 'Status maximo'
Mostra 'max_aspd' 'ASPD maxima'
Mostra 'castrate_dex_scale' 'DES p/ conjuracao instantanea'
Mostra 'death_penalty_base' 'Perda ao morrer (100 = 1%)'
Mostra 'exp_bonus_attacker' 'Bonus por atacante (%)'
Mostra 'party_even_share_bonus' 'Bonus de grupo (%)'
Mostra 'party_share_level' 'Grupo: diferenca de nivel' $inter
Mostra 'pet_friendly_rate' 'Lealdade do pet (100 = 1x)'
Mostra 'homunculus_friendly_rate' 'Lealdade do homunculo'

# ---------- 3. cliente: PACKETVER e ofuscacao ----------
Titulo '3. Versao de pacotes (cliente)'
$pv = $null; $ob = $null
foreach ($dir in $BuildDir, $RathenaDir) {
    if (-not $pv) {
        foreach ($f in 'src\custom\defines_pre.hpp', 'src\config\packets.hpp') {
            $p = Join-Path $dir $f
            if ((Test-Path $p) -and -not $pv) {
                $m = Select-String -Path $p -Pattern '^\s*#define\s+PACKETVER\s+(\d{8})' | Select-Object -First 1
                if ($m) { $pv = [pscustomobject]@{ Valor = $m.Matches[0].Groups[1].Value; Onde = $p } }
            }
        }
    }
    if (-not $ob) {
        $p = Join-Path $dir 'src\config\packets.hpp'
        if (Test-Path $p) {
            $lig = [bool](Select-String -Path $p -Pattern '^\s*#define\s+PACKET_OBFUSCATION\s*$' -Quiet)
            $post = Join-Path $dir 'src\custom\defines_post.hpp'
            if ($lig -and (Test-Path $post) -and (Select-String -Path $post -Pattern '^\s*#undef\s+PACKET_OBFUSCATION\b' -Quiet)) { $lig = $false; $p = $post }
            $ob = [pscustomobject]@{ Ligada = $lig; Onde = $p }
        }
    }
}
if ($pv) {
    Linha "  PACKETVER $($pv.Valor)  <- $($pv.Onde)" 'Green'
    if ([int]$pv.Valor -ge 20180307) { Linha '  Os sistemas da lista 1 existem em clientes desta data (o mais novo deles, o check-in, e de 2018).' 'DarkGray' }
    else { Linha '  PACKETVER antigo: alguns sistemas da lista 1 (check-in, troca de equipamento, janela de refino) podem nao aparecer.' 'Yellow' }
} else { Linha "  Nao achei '#define PACKETVER' em $BuildDir nem em $RathenaDir (o padrao do rAthena vale)." 'Yellow' }
if ($ob) { Linha ("  Ofuscacao de pacotes: {0}  <- {1}" -f $(if ($ob.Ligada) { 'LIGADA' } else { 'desligada' }), $ob.Onde) }
Linha '  Lembrete: o .exe que roda e o compilado; se o fonte mudou depois, so vale apos recompilar.' 'DarkGray'

# ---------- 4. check-in: premios cobrem o mes de hoje? ----------
Titulo '4. Check-in diario (premios)'
$att = Join-Path $RathenaDir 'db\import\attendance.yml'
if (Test-Path $att) {
    $hoje = [int](Get-Date -Format 'yyyyMMdd')
    $txt = [IO.File]::ReadAllText($att)
    $per = [regex]::Matches($txt, 'Start:\s*(\d{8})\s*[\r\n]+\s*End:\s*(\d{8})')
    $cobre = $per | Where-Object { [int]$_.Groups[1].Value -le $hoje -and $hoje -le [int]$_.Groups[2].Value }
    Linha "  $($per.Count) periodo(s) em db\import\attendance.yml"
    if ($cobre) { Linha "  Hoje esta coberto (periodo $($cobre[0].Groups[1].Value) a $($cobre[0].Groups[2].Value))." 'Green' }
    else { Linha '  Nenhum periodo cobre hoje: a janela de check-in nao abre. Rodar install-attendance.ps1 com meses novos.' 'Yellow' }
} else { Linha '  db\import\attendance.yml nao existe: o check-in nao tem premios (rodar ragnarok-vps\install-attendance.ps1).' 'Yellow' }

# ---------- 5. comandos do jogador comum ----------
Titulo '5. Comandos do jogador comum (grupo 0)'
foreach ($g in 'conf\groups.yml', 'conf\import\groups.yml') {
    $p = Join-Path $RathenaDir $g
    if (-not (Test-Path $p)) { continue }
    $dentro = $false; $cmds = @(); $achou = $false
    foreach ($l in [IO.File]::ReadAllLines($p)) {
        if ($l -match '^\s*-\s*Id:\s*(\d+)') { $dentro = ($Matches[1] -eq '0'); if ($dentro) { $achou = $true }; $sec = ''; continue }
        if (-not $dentro) { continue }
        if ($l -match '^\s{4}(\w+):\s*$') { $sec = $Matches[1]; continue }
        if ($sec -eq 'Commands' -and $l -match '^\s+([a-z0-9_]+):\s*(true|false)') { $cmds += "@$($Matches[1])$(if ($Matches[2] -eq 'false') { ' (desligado)' })" }
    }
    if ($achou) { Linha ("  {0}: {1}" -f $g, $(if ($cmds) { $cmds -join ', ' } else { 'nenhum comando' })) }
}
Linha '  Comandos de conforto sugeridos no plano: @autoloot @alootid @noks @showexp @whodrops @mi @time (mudar exige restart).' 'DarkGray'

# ---------- relatorio ----------
Linha ''
Linha 'Fim. Para ligar algo: conf\import\battle_conf.txt (com backup) + restart do map-server, com aviso aos jogadores.'
if (-not $SemArquivo) {
    if (-not (Test-Path $SaidaDir)) { New-Item -ItemType Directory -Force $SaidaDir | Out-Null }
    $arq = Join-Path $SaidaDir ("diagnostico-sistemas-{0}.txt" -f (Get-Date -Format 'yyyyMMdd-HHmm'))
    [IO.File]::WriteAllLines($arq, $linhas, (New-Object Text.UTF8Encoding $false))
    Write-Host "Relatorio salvo em $arq" -ForegroundColor White
}
