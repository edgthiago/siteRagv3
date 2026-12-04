<#
.SYNOPSIS
  Instala a BG do servidor antigo (Extended Battleground, pacote de terceiros) no rAthena do RagnaVerse.
  Com backup em C:\backups e -Restaurar. NAO reinicia nada, a nao ser com -TrocarExecutaveis.

.DESCRIPTION
  O pacote eBG NAO fica no repositorio (o repo e publico e o pacote e de terceiros). Este script le tudo de
  $Origem (padrao C:\ragnaverse\ebg\ragnaverse: arquivos ja adaptados ao RagnaVerse) e aplica em C:\rathena:
    - conf\battle\battleground.conf ............ opcoes do eBG (bloco entre marcadores)
    - conf\msg_conf\import\map_msg_eng_conf.txt  mensagens 2000-2041 em portugues (bloco entre marcadores)
    - conf\maps_athena.conf .................... mapas dos modos escolhidos (bloco entre marcadores)
    - db\import\map_index.txt / map_cache.dat .. mapas do eBG (copias de mapas oficiais com poucas celulas mudadas)
    - db\import\battleground_db.yml ............ filas dos modos escolhidos (o arquivo e reescrito)
    - db\emblems\bg_1..3.ebm ................... emblemas dos times
    - npc\custom\eBG\ .......................... scripts; bg_core.txt recebe a lista de modos (rodizio)
    - npc\scripts_athena.conf .................. comenta a BG nativa (Tierra/Flavius/KVM), que conflita
    - npc\scripts_custom.conf .................. carrega os scripts do eBG (bloco entre marcadores)
    - banco: tabelas char_bg e char_wstats (CREATE TABLE IF NOT EXISTS; nada e apagado)
  O codigo C++ do eBG e compilado a parte em C:\rathena-ebg (branch git local "ebg"). -TrocarExecutaveis
  para o char-server e o map-server, guarda os .exe atuais no backup, copia os novos e liga de novo.
  SEM os .exe novos o map-server nao entende os comandos bg_* e da erro ao carregar os scripts.

  Modos (ordem = ordem do rodizio): TDM (Team DeathMatch), CTF (Capture the Flag), DOM (Domination),
  CQ (Conquest).

.EXAMPLE
  .\install-bg-antiga.ps1 -Modos TDM                       # arquivos + banco; nao reinicia
  .\install-bg-antiga.ps1 -Modos TDM -TrocarExecutaveis    # idem + troca os .exe (DERRUBA quem estiver online)
  .\install-bg-antiga.ps1 -Restaurar                       # volta os arquivos do ultimo backup
  .\install-bg-antiga.ps1 -Restaurar -TrocarExecutaveis    # idem + volta os .exe antigos (DERRUBA quem estiver online)
#>
[CmdletBinding()]
param(
    [ValidateSet('TDM', 'CTF', 'DOM', 'CQ', 'SC', 'BOSS', 'RUSH', 'TI')][string[]]$Modos = @('TDM'),
    [string]$Origem     = 'C:\ragnaverse\ebg\ragnaverse',
    [string]$RathenaDir = 'C:\rathena',
    [string]$Compilado  = 'C:\rathena-ebg',
    [string]$BackupDir  = 'C:\backups',
    [string]$Mysql      = 'C:\Program Files\MariaDB 13.1\bin\mysql.exe',
    [string]$DbHost     = '127.0.0.1',
    [string]$DbUser     = 'rathena',
    [string]$DbName     = 'ragnarok',
    [switch]$TrocarExecutaveis,
    [switch]$Restaurar
)
$ErrorActionPreference = 'Stop'
$Ini = '// BEGIN ragnaverse-ebg (gerado por ragnarok-vps/install-bg-antiga.ps1; nao edite aqui)'
$Fim = '// END ragnaverse-ebg'
$MarcaNativa = '//ebg-desligou// '

# Modo -> ID da fila (battleground_db), nome do script (bg_core), arquivo e mapas proprios do eBG
$Tabela = [ordered]@{
    TDM = @{ Id = 9;  Script = 'Flavius_TD';  Arquivo = 'bg_flavius_td.txt';  Mapas = @('bat_cc') }
    CTF = @{ Id = 7;  Script = 'Flavius_CTF'; Arquivo = 'bg_flavius_ctf.txt'; Mapas = @() }           # usa bat_b02 (oficial)
    DOM = @{ Id = 12; Script = 'Tierra_DOM';  Arquivo = 'bg_tierra_dom.txt';  Mapas = @('bat_a04') }
    CQ  = @{ Id = 6;  Script = 'Conquest';    Arquivo = 'bg_conquest.txt';    Mapas = @('schg_cas06', 'schg_cas07', 'schg_cas08', 'arug_cas06', 'arug_cas07', 'arug_cas08') }
    SC  = @{ Id = 8;  Script = 'Flavius_SC';  Arquivo = 'bg_flavius_sc.txt';  Mapas = @('bat_b04') }
    BOSS = @{ Id = 10; Script = 'Tierra_Boss'; Arquivo = 'bg_tierra_boss.txt'; Mapas = @('bat_cc2') }
    RUSH = @{ Id = 11; Script = 'Rush';        Arquivo = 'bg_rush.txt';        Mapas = @('rush_cas01', 'rush_cas02', 'rush_cas03', 'rush_cas04') }
    TI  = @{ Id = 13; Script = 'Tierra_TI';   Arquivo = 'bg_tierra_ti.txt';   Mapas = @('region_8') }
}
# Ordem fixa no map_index (os IDs de mapa nunca podem mudar depois de usados): so ACRESCENTE no fim
$TodosMapas = @('bat_cc', 'bat_a04', 'schg_cas06', 'schg_cas07', 'schg_cas08', 'arug_cas06', 'arug_cas07', 'arug_cas08',
                'bat_b04', 'bat_cc2', 'rush_cas01', 'rush_cas02', 'rush_cas03', 'rush_cas04', 'region_8')
# Bancos do eBG (monstros, sprites, itens, conquistas): ficam em db\import\ebg\ e entram por "Footer: Imports"
$BancosEbg = @('mob_db.yml', 'mob_avail.yml', 'item_db.yml', 'achievement_db.yml')

$Arquivos = @(
    'conf\battle\battleground.conf', 'conf\msg_conf\import\map_msg_eng_conf.txt', 'conf\maps_athena.conf',
    'db\import\map_index.txt', 'db\import\map_cache.dat', 'db\import\battleground_db.yml',
    'npc\scripts_athena.conf', 'npc\scripts_custom.conf', 'conf\import\groups.yml'
) + @($BancosEbg | ForEach-Object { "db\import\$_" })
# Comandos do eBG (C++) liberados para o grupo Player (Id 0; Super Player herda). @joinbg vem do script (bindatcmd).
# Fora: guildskill/guildskillinfo (fase 4) e woerank (WoE escondido no site por decisao do dono).
$ComandosJogador = @('leader', 'reportafk', 'order', 'listenbg', 'bgrank')
$Servicos = @('RagnaVerse-RA-map', 'RagnaVerse-RA-char')   # ordem para parar; para ligar e o inverso
$Exes = @('char-server.exe', 'map-server.exe')

function Get-SemBloco([string]$arquivo, [string]$ini = $Ini, [string]$fim = $Fim) {
    # Linhas do arquivo sem o bloco entre $ini e $fim (e sem a linha vazia que o antecede)
    $saida = New-Object System.Collections.Generic.List[string]; $dentro = $false
    foreach ($ln in @(Get-Content $arquivo)) {
        if ($ln -eq $ini) { $dentro = $true; if ($saida.Count -and $saida[$saida.Count - 1] -eq '') { $saida.RemoveAt($saida.Count - 1) }; continue }
        if ($dentro) { if ($ln -eq $fim) { $dentro = $false }; continue }
        $saida.Add($ln)
    }
    $saida.ToArray()   # uma linha por item do pipeline (com "," na frente o PowerShell juntava tudo numa linha)
}
function Set-Bloco([string]$arquivo, [string[]]$linhas, [string]$ini = $Ini, [string]$fim = $Fim) {
    # Troca (ou acrescenta no fim) o bloco entre $ini e $fim, preservando o resto do arquivo
    $novo = @(Get-SemBloco $arquivo $ini $fim) + @('', $ini) + $linhas + @($fim)
    Set-Content -Path $arquivo -Value $novo -Encoding ASCII
}
# Em YAML o comentario e "#": marcadores proprios para os imports de banco
$IniYml = '# BEGIN ragnaverse-ebg (gerado por ragnarok-vps/install-bg-antiga.ps1; nao edite aqui)'
$FimYml = '# END ragnaverse-ebg'
function Stop-Jogo { foreach ($s in $Servicos) { Write-Host "parando $s"; Stop-Service $s -Force } }
function Start-Jogo { foreach ($s in ($Servicos[($Servicos.Count - 1)..0])) { Write-Host "ligando $s"; Start-Service $s; Start-Sleep -Seconds 5 } }

# ---------------------------------------------------------------- Restaurar
$Original = Join-Path $BackupDir 'bg-antiga-original'   # estado ANTES da primeira instalacao (feito uma vez so)
if ($Restaurar) {
    if (-not (Test-Path $Original)) { throw "Nao ha backup original em $Original" }
    $ult = Get-Item $Original
    Write-Host "restaurando de $($ult.FullName)"
    foreach ($r in $Arquivos) {
        $src = Join-Path $ult.FullName $r
        if (Test-Path $src) { Copy-Item $src (Join-Path $RathenaDir $r) -Force; Write-Host "  volta $r" }
    }
    $npcDir = Join-Path $RathenaDir 'npc\custom\eBG'
    if (Test-Path $npcDir) { Remove-Item $npcDir -Recurse -Force; Write-Host '  removido npc\custom\eBG' }
    Get-ChildItem (Join-Path $RathenaDir 'db\emblems') -Filter 'bg_*.ebm' -ErrorAction SilentlyContinue | Remove-Item -Force
    $dirEbg = Join-Path $RathenaDir 'db\import\ebg'
    if (Test-Path $dirEbg) { Remove-Item $dirEbg -Recurse -Force; Write-Host '  removido db\import\ebg' }
    if ($TrocarExecutaveis) {
        $exeBk = Join-Path $ult.FullName 'exe'
        if (-not (Test-Path $exeBk)) { throw "Esse backup nao tem .exe ($exeBk)" }
        Stop-Jogo
        foreach ($e in $Exes) { Copy-Item (Join-Path $exeBk $e) (Join-Path $RathenaDir $e) -Force; Write-Host "  volta $e" }
        Start-Jogo
    } else {
        Write-Host 'ATENCAO: os .exe NAO foram trocados. Se o servidor estiver com os .exe do eBG, use -Restaurar -TrocarExecutaveis.'
    }
    $usado = "$Original-usado-" + (Get-Date -Format 'yyyyMMdd-HHmmss')
    Rename-Item $Original (Split-Path $usado -Leaf)
    Write-Host "backup original guardado como $usado (a proxima instalacao cria outro)"
    Write-Host 'As tabelas char_bg e char_wstats ficaram no banco (com as estatisticas). Apagar so a mao, se quiser.'
    Write-Host 'Pronto. Reinicie o map-server (avise antes) para valer, se nao usou -TrocarExecutaveis.'
    return
}

# ---------------------------------------------------------------- Conferencias
foreach ($p in @($Origem, $RathenaDir)) { if (-not (Test-Path $p)) { throw "Nao encontrei: $p" } }
foreach ($r in @('conf\battleground_ebg.conf', 'conf\map_msg_ebg.conf', 'db\import\map_cache.dat',
                 'db\import\battleground_db_ex.yml', 'sql\ebg.sql', 'npc\eBG\bg_core.txt', 'npc\eBG\bg_common.txt')) {
    if (-not (Test-Path (Join-Path $Origem $r))) { throw "Falta $r em $Origem" }
}
foreach ($m in $Modos) { if (-not (Test-Path (Join-Path $Origem "npc\eBG\$($Tabela[$m].Arquivo)"))) { throw "Falta o script do modo $m" } }
if ((Resolve-Path $Origem).Path -like '*siteRagv3*') { throw 'A origem do eBG nao pode ficar dentro do repositorio (repo publico).' }

# ---------------------------------------------------------------- Backup
$bk = Join-Path $BackupDir ('bg-antiga-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
$destinos = @($bk)
$jaInstalado = (Get-Content (Join-Path $RathenaDir 'npc\scripts_custom.conf')) -contains $Ini
if (-not (Test-Path $Original)) {
    if ($jaInstalado) { throw "O eBG ja parece instalado, mas falta $Original. Restaure a mao antes de continuar." }
    $destinos += $Original
}
foreach ($d in $destinos) {
    foreach ($r in $Arquivos) {
        $src = Join-Path $RathenaDir $r
        if (Test-Path $src) { $dst = Join-Path $d $r; New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null; Copy-Item $src $dst }
    }
}
# Arquivos que entraram na lista depois do backup original: completa o original se ainda estao intactos
if ($destinos -notcontains $Original) {
    foreach ($r in $Arquivos) {
        $src = Join-Path $RathenaDir $r; $dst = Join-Path $Original $r
        if ((Test-Path $src) -and -not (Test-Path $dst)) {
            $txt = Get-Content $src -Raw -ErrorAction SilentlyContinue
            if ($txt -and ($txt.Contains($Ini) -or $txt.Contains($IniYml))) { throw "$r ja tem bloco do eBG e falta no backup original: confira a mao" }
            New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null; Copy-Item $src $dst
            Write-Host "  backup original completado com $r"
        }
    }
}
Write-Host ("backup: {0}" -f ($destinos -join ' e '))

# ---------------------------------------------------------------- Configuracao
Set-Bloco (Join-Path $RathenaDir 'conf\battle\battleground.conf') (Get-Content (Join-Path $Origem 'conf\battleground_ebg.conf'))
Set-Bloco (Join-Path $RathenaDir 'conf\msg_conf\import\map_msg_eng_conf.txt') (Get-Content (Join-Path $Origem 'conf\map_msg_ebg.conf'))
$mapasAtivos = @($Modos | ForEach-Object { $Tabela[$_].Mapas } | Where-Object { $_ })
Set-Bloco (Join-Path $RathenaDir 'conf\maps_athena.conf') (@('// Mapas do Extended Battleground') + @($mapasAtivos | ForEach-Object { "map: $_" }))
Write-Host ("conf: opcoes, mensagens e mapas ({0})" -f ($mapasAtivos -join ', '))

# ---------------------------------------------------------------- Banco do jogo (db)
Set-Bloco (Join-Path $RathenaDir 'db\import\map_index.txt') (@('// Mapas do Extended Battleground (ordem fixa: nao mude nem remova)') + $TodosMapas)
Copy-Item (Join-Path $Origem 'db\import\map_cache.dat') (Join-Path $RathenaDir 'db\import\map_cache.dat') -Force
$emb = Join-Path $RathenaDir 'db\emblems'; New-Item -ItemType Directory -Force $emb | Out-Null
Copy-Item (Join-Path $Origem 'db\emblems\bg_*.ebm') $emb -Force

# Monstros, sprites, itens e conquistas do eBG: arquivos proprios + "Footer: Imports" no import correspondente
$dirEbg = Join-Path $RathenaDir 'db\import\ebg'; New-Item -ItemType Directory -Force $dirEbg | Out-Null
foreach ($b in $BancosEbg) {
    Copy-Item (Join-Path $Origem "db\import\ebg\$b") $dirEbg -Force
    $imp = Join-Path $RathenaDir "db\import\$b"
    if (-not (Test-Path $imp)) { throw "Nao encontrei $imp" }
    $resto = @(Get-SemBloco $imp $IniYml $FimYml)
    if ($resto -match '^Footer:') { throw "$imp ja tem um Footer proprio: junte o import do eBG a mao (db/import/ebg/$b)" }
    Set-Bloco $imp @('Footer:', '  Imports:', "  - Path: db/import/ebg/$b") $IniYml $FimYml
}

# Filas: copia so os blocos "  - Id: N" dos modos escolhidos
$ex = Get-Content (Join-Path $Origem 'db\import\battleground_db_ex.yml')
$blocos = @{}; $atual = $null
foreach ($ln in $ex) {
    if ($ln -match '^  - Id: (\d+)\s*$') { $atual = [int]$Matches[1]; $blocos[$atual] = New-Object System.Collections.Generic.List[string] }
    elseif ($ln -match '^\S') { $atual = $null }
    if ($null -ne $atual) { $blocos[$atual].Add($ln) }
}
$yml = @('# RagnaVerse: filas do Extended Battleground. Gerado por ragnarok-vps/install-bg-antiga.ps1 (nao edite aqui).',
         'Header:', '  Type: BATTLEGROUND_DB', '  Version: 1', '', 'Body:')
foreach ($m in $Modos) {
    $id = $Tabela[$m].Id
    if (-not $blocos.ContainsKey($id)) { throw "Fila $id ($m) nao existe em battleground_db_ex.yml" }
    $yml += $blocos[$id]
}
Set-Content -Path (Join-Path $RathenaDir 'db\import\battleground_db.yml') -Value $yml -Encoding ASCII
Write-Host ("db: map_index, map_cache, emblemas e filas ({0})" -f (($Modos | ForEach-Object { "$_=$($Tabela[$_].Id)" }) -join ', '))

# Comandos de jogador do eBG (vale com @reloadatcommand, sem reiniciar)
$grp = Join-Path $RathenaDir 'conf\import\groups.yml'
if (-not (Test-Path $grp)) { throw "Nao encontrei $grp" }
if (@(Get-SemBloco $grp $IniYml $FimYml) -match '^Body:') { throw "$grp ja tem um Body proprio: acrescente a mao os comandos $($ComandosJogador -join ', ') no grupo Id 0" }
Set-Bloco $grp (@('Body:', '  - Id: 0   # Player (Super Player herda)', '    Commands:') + @($ComandosJogador | ForEach-Object { "      ${_}: true" })) $IniYml $FimYml
Write-Host ("grupos: Player ganhou @{0}" -f ($ComandosJogador -join ', @'))

# ---------------------------------------------------------------- NPCs
$npcDir = Join-Path $RathenaDir 'npc\custom\eBG'
New-Item -ItemType Directory -Force $npcDir | Out-Null
Get-ChildItem $npcDir -Filter *.txt | Remove-Item -Force
$scripts = @('bg_core.txt', 'bg_common.txt') + @($Modos | ForEach-Object { $Tabela[$_].Arquivo })
foreach ($s in $scripts) { Copy-Item (Join-Path $Origem "npc\eBG\$s") $npcDir -Force }
# Lista do rodizio no bg_core.txt
$nomes = ($Modos | ForEach-Object { '"{0}","{1}"' -f $Tabela[$_].Script, $Tabela[$_].Id }) -join ','
$core = Join-Path $npcDir 'bg_core.txt'
$c = Get-Content $core
$i = -1; for ($k = 0; $k -lt $c.Count; $k++) { if ($c[$k] -match '^\s*setarray \$@BG_Names\$\[0\],') { $i = $k; break } }
if ($i -lt 0) { throw 'bg_core.txt sem a linha "setarray $@BG_Names$[0],..."' }
$c[$i] = "`tsetarray `$@BG_Names`$[0],$nomes;"
Set-Content -Path $core -Value $c -Encoding ASCII

# BG nativa: comenta as linhas npc/battleground/ (conflitam com o eBG: mesma sala bat_room e recrutadores)
$sa = Join-Path $RathenaDir 'npc\scripts_athena.conf'
$t = Get-Content $sa
$t = $t | ForEach-Object { if ($_ -match '^npc:\s*npc/battleground/') { $MarcaNativa + $_ } else { $_ } }
Set-Content -Path $sa -Value $t -Encoding ASCII
Set-Bloco (Join-Path $RathenaDir 'npc\scripts_custom.conf') (@('// Extended Battleground [Easycore/~R] (arquivos fora do repositorio)') + @($scripts | ForEach-Object { "npc: npc/custom/eBG/$_" }))
Write-Host ("npc: {0}; BG nativa comentada em scripts_athena.conf" -f ($scripts -join ', '))

# ---------------------------------------------------------------- Banco (tabelas vazias)
$pw = $env:RA_DB_PASSWORD
if (-not $pw) {
    $l = Get-Content (Join-Path $RathenaDir 'conf\import\inter_conf.txt') | Where-Object { $_ -match '^login_server_pw:' } | Select-Object -First 1
    if (-not $l) { throw 'Defina RA_DB_PASSWORD ou login_server_pw em conf\import\inter_conf.txt' }
    $pw = ($l -split ':\s*', 2)[1].Trim()
}
$env:MYSQL_PWD = $pw
try {
    $sql = Join-Path $Origem 'sql\ebg.sql'
    cmd /c "`"$Mysql`" --host=$DbHost --user=$DbUser --default-character-set=utf8mb4 --database=$DbName < `"$sql`"" 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'Falha ao criar as tabelas char_bg / char_wstats' }
    Write-Host 'banco: tabelas char_bg e char_wstats prontas (vazias se novas)'
} finally { Remove-Item Env:MYSQL_PWD -ErrorAction SilentlyContinue }

# ---------------------------------------------------------------- Executaveis
if ($TrocarExecutaveis) {
    # O .exe compilado tem de ser mais novo que o ultimo codigo-fonte mudado (evita trocar por um .exe velho)
    $fonteMaisNovo = (Get-ChildItem (Join-Path $Compilado 'src') -Recurse -File -Include *.cpp, *.hpp, *.inc | Sort-Object LastWriteTime -Descending | Select-Object -First 1).LastWriteTime
    foreach ($e in $Exes) {
        $ce = Join-Path $Compilado $e
        if (-not (Test-Path $ce)) { throw "Nao encontrei $ce (compile antes)" }
        if ((Get-Item $ce).LastWriteTime -lt $fonteMaisNovo) { throw "$ce e mais velho que o codigo-fonte ($fonteMaisNovo): compile de novo" }
    }
    # Os .exe anteriores ao eBG vao para o backup original (uma vez so) e para o backup desta execucao
    foreach ($d in @((Join-Path $Original 'exe'), (Join-Path $bk 'exe'))) {
        if ($d -like "$Original*" -and (Test-Path $d)) { continue }
        New-Item -ItemType Directory -Force $d | Out-Null
        foreach ($e in $Exes) { Copy-Item (Join-Path $RathenaDir $e) $d }
    }
    Stop-Jogo
    foreach ($e in $Exes) { Copy-Item (Join-Path $Compilado $e) (Join-Path $RathenaDir $e) -Force; Write-Host "  novo $e" }
    Start-Jogo
    Write-Host 'Servidor ligado com os .exe do eBG. Confira C:\rathena\logs (erros de script aparecem ao carregar).'
} else {
    Write-Host 'Arquivos prontos. Os .exe NAO foram trocados: rode de novo com -TrocarExecutaveis (derruba quem estiver online).'
}
Write-Host 'Para voltar: .\install-bg-antiga.ps1 -Restaurar [-TrocarExecutaveis]'
