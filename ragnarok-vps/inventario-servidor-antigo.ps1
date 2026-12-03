<#
.SYNOPSIS
  Inventario de um servidor antigo (eAthena/rAthena/Hercules/brAthena/Cronus) para trazer os SISTEMAS,
  EVENTOS e MECANICAS para o RagnaVerse. SO LEITURA: nao altera nada na pasta de origem.

.DESCRIPTION
  Gera um relatorio em Markdown (fora do repositorio) com:
   1) emulador, data provavel, PACKETVER e modo (pre-renovacao/renovacao);
   2) scripts de NPC carregados que nao sao do pacote padrao (sistemas/eventos), com o que cada um usa
      (eventos de login/abate/horario, SQL, comandos @ proprios, instancias, BG...) e tabelas SQL proprias;
   3) itens/monstros/mapas customizados (db\import, db\*custom*);
   4) configuracoes de batalha alteradas (conf\import\battle_conf.txt e rates);
   5) mudancas no codigo-fonte (git, se existir; senao arquivos .c/.cpp/.h mais novos que o resto).
  Tambem copia os scripts de NPC encontrados para a pasta de saida (scripts\), para analise.

  SEGURANCA:
   - NAO le conf\import\inter_conf, char_conf, login_conf, map_conf (tem usuario/senha do banco).
   - NAO le nem copia dumps .sql com dados (so lista nomes de arquivos .sql).
   - Linhas de script com cara de segredo (senha, token, webhook, passwd) sao mascaradas na copia e listadas.
   - A saida fica em C:\ragnaverse\inventario-antigo (fora do repo). NAO commitar a pasta inteira sem revisar.

.EXAMPLE
  .\inventario-servidor-antigo.ps1 -Origem 'C:\servidor-antigo'
  .\inventario-servidor-antigo.ps1 -Origem 'D:\meu-ro\trunk' -Saida 'C:\ragnaverse\inventario-antigo'
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$Origem,
    [string]$Saida = 'C:\ragnaverse\inventario-antigo'
)
$ErrorActionPreference = 'Stop'
if (-not (Test-Path $Origem)) { throw "Nao encontrei: $Origem" }
$Origem = (Resolve-Path $Origem).Path
New-Item -ItemType Directory -Force -Path $Saida | Out-Null
$scriptsOut = Join-Path $Saida 'scripts'
New-Item -ItemType Directory -Force -Path $scriptsOut | Out-Null
$rel = New-Object System.Collections.Generic.List[string]
function L([string]$t = '') { $rel.Add($t) }
function Rel([string]$p) { $p.Substring($Origem.Length).TrimStart('\', '/') }
function Achar([string]$rx, [string[]]$arquivos) {
    foreach ($a in $arquivos) { if (Test-Path $a) { $m = Select-String -Path $a -Pattern $rx | Select-Object -First 1; if ($m) { return $m } } }
    return $null
}
$segredoRx = '(?i)(passw(or)?d|passwd|senha|token|secret|webhook|api[_-]?key)\s*[:=,]'

L "# Inventario do servidor antigo"
L ""
L ("Origem: ``{0}``  |  Gerado em {1:dd/MM/yyyy HH:mm}" -f $Origem, (Get-Date))
L ""

# ---------- 1) Emulador ----------
L "## 1. Emulador"
$src = Join-Path $Origem 'src'
$emu = 'desconhecido'
$readmes = Get-ChildItem $Origem -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '(?i)^(readme|changelog|license)' }
$txtTopo = ($readmes | ForEach-Object { Get-Content $_.FullName -TotalCount 60 -ErrorAction SilentlyContinue }) -join "`n"
foreach ($n in 'Hercules', 'brAthena', 'Cronus', 'rAthena', 'eAthena') { if ($txtTopo -match "(?i)\b$n\b") { $emu = $n; break } }
$cpp = @(Get-ChildItem $src -Recurse -Include *.cpp -ErrorAction SilentlyContinue).Count
$c   = @(Get-ChildItem $src -Recurse -Include *.c   -ErrorAction SilentlyContinue).Count
L ("- Nome provavel: **{0}**  (arquivos .cpp: {1}, .c: {2}; rAthena virou C++ em 2018-2019)" -f $emu, $cpp, $c)
if (Test-Path (Join-Path $Origem '.git')) {
    try {
        $ult = & git -C $Origem log -1 --format='%ci %h %s' 2>$null
        $remoto = & git -C $Origem remote get-url origin 2>$null
        L "- Git: ultimo commit ``$ult``; remoto ``$remoto``"
    } catch { L "- Git: pasta .git existe, mas o git nao rodou" }
}
$pv = Achar '^\s*#define\s+PACKETVER\s+\d+' @(
    (Join-Path $src 'custom\defines_pre.hpp'), (Join-Path $src 'custom\defines_pre.h'),
    (Join-Path $src 'config\packets.hpp'), (Join-Path $src 'config\packets.h'),
    (Join-Path $src 'common\mmo.hpp'), (Join-Path $src 'common\mmo.h'))
L ("- PACKETVER: {0}" -f $(if ($pv) { "``$($pv.Line.Trim())`` em $(Rel $pv.Path)" } else { 'nao encontrado (pode vir do configure/projeto do Visual Studio)' }))
$pre = Achar '^\s*#define\s+PRERE\b' @((Join-Path $src 'custom\defines_pre.hpp'), (Join-Path $src 'custom\defines_pre.h'))
$ren = Achar '^\s*#define\s+RENEWAL\b' @((Join-Path $src 'config\renewal.hpp'), (Join-Path $src 'config\renewal.h'))
L ("- Modo: {0}" -f $(if ($pre) { 'pre-renovacao (PRERE)' } elseif ($ren) { 'renovacao (RENEWAL ativo em config\renewal)' } else { 'nao identificado' }))
$dbFmt = if (Get-ChildItem (Join-Path $Origem 'db') -Recurse -Filter 'item_db*.yml' -ErrorAction SilentlyContinue) { 'YAML (rAthena 2020+)' }
         elseif (Get-ChildItem (Join-Path $Origem 'db') -Recurse -Filter 'item_db*.conf' -ErrorAction SilentlyContinue) { 'libconfig .conf (Hercules / rAthena ~2014-2019)' }
         elseif (Get-ChildItem (Join-Path $Origem 'db') -Recurse -Filter 'item_db*.txt' -ErrorAction SilentlyContinue) { 'TXT (eAthena / rAthena antigo)' } else { 'nao identificado' }
L "- Formato do banco de itens: $dbFmt"
L ""

# ---------- 2) Scripts de NPC carregados ----------
L "## 2. Scripts de NPC carregados (sistemas e eventos)"
L ""
$npcDir = Join-Path $Origem 'npc'
$confs = @(Get-ChildItem $npcDir -Recurse -Include *.conf -ErrorAction SilentlyContinue)
$carregados = New-Object System.Collections.Generic.List[string]
foreach ($cf in $confs) {
    foreach ($ln in Get-Content $cf.FullName -ErrorAction SilentlyContinue) {
        if ($ln -match '^\s*npc:\s*(\S+)') { $carregados.Add(($Matches[1] -replace '/', '\')) }
    }
}
# Padrao do pacote: pastas oficiais. Tudo fora delas (ou em custom) e candidato a sistema proprio.
$oficialRx = '^npc\\(airports|battleground|cities|events|guild|guild2|instances|jobs|kafras|merchants|mobs|other|quests|re|pre-re|test|warps|woe-fe|woe-se|kafras|instances|airports)\\'
$proprios = $carregados | Where-Object { $_ -notmatch $oficialRx -or $_ -match '\\custom\\' } | Sort-Object -Unique
$naoListados = @(Get-ChildItem $npcDir -Recurse -Include *.txt -ErrorAction SilentlyContinue | Where-Object {
    $r = (Rel $_.FullName); ($r -notmatch $oficialRx -or $r -match '\\custom\\') -and ($proprios -notcontains $r) })
L ("Arquivos ``npc:`` carregados nos .conf: {0}. Fora das pastas oficiais (ou em custom): **{1}**." -f $carregados.Count, @($proprios).Count)
L ""
L "| Script | Linhas | NPCs | Usa | Tabelas SQL | Comandos @ proprios |"
L "|---|---|---|---|---|---|"
$tabelas = @{}
$segredos = New-Object System.Collections.Generic.List[string]
foreach ($r in $proprios) {
    $f = Join-Path $Origem $r
    if (-not (Test-Path $f)) { L "| $r | (nao existe) | | | | |"; continue }
    $txt = Get-Content $f -Raw -ErrorAction SilentlyContinue
    if ($null -eq $txt) { $txt = '' }
    $linhas = ($txt -split "`n").Count
    $npcs = ([regex]::Matches($txt, '(?m)^[^/\t]*\t(script|shop|cashshop|itemshop|pointshop|trader|duplicate\([^)]*\))\t')).Count
    $usa = @()
    $mapa = [ordered]@{
        'login' = 'OnPCLoginEvent'; 'abate' = 'OnNPCKillEvent'; 'PvP/morte' = 'OnPCKillEvent|OnPCDieEvent'
        'horario' = 'OnClock\d|OnHour\d|OnMinute\d|OnDay\d|On(Mon|Tue|Wed|Thu|Fri|Sat|Sun)\d'; 'timer' = 'initnpctimer|OnTimer\d|addtimer'
        'SQL' = 'query_sql|query_logsql'; 'instancia' = 'instance_create|instance_enter'; 'BG' = '\bbg_[a-z_]+\('
        'WoE' = 'agitstart|OnAgitStart|agitcheck'; 'rates' = 'setbattleflag'; 'anuncio' = '\bannounce\b'
        'itens/loja' = 'callshop|npcshop|OnBuyItem'; 'monstros' = '\bmonster\s|areamonster'; 'quest' = 'setquest|completequest'
    }
    foreach ($k in $mapa.Keys) { if ($txt -match $mapa[$k]) { $usa += $k } }
    $tbs = @([regex]::Matches($txt, '(?i)(?:FROM|INTO|UPDATE|JOIN|TABLE(?:\s+IF\s+NOT\s+EXISTS)?)\s+`?([a-z0-9_]+)`?') | ForEach-Object { $_.Groups[1].Value.ToLower() } | Sort-Object -Unique)
    foreach ($t in $tbs) { $tabelas[$t] = 1 }
    $cmds = @([regex]::Matches($txt, '(?i)bindatcmd\s*\(?\s*"([^"]+)"') | ForEach-Object { '@' + $_.Groups[1].Value.TrimStart('@') } | Sort-Object -Unique)
    L ("| {0} | {1} | {2} | {3} | {4} | {5} |" -f $r, $linhas, $npcs, ($usa -join ', '), ($tbs -join ', '), ($cmds -join ', '))
    # copia mascarando linhas com cara de segredo
    $dest = Join-Path $scriptsOut $r
    New-Item -ItemType Directory -Force -Path (Split-Path $dest) | Out-Null
    $i = 0
    $limpo = foreach ($ln in ($txt -split "`r?`n")) {
        $i++
        if ($ln -match $segredoRx) { $segredos.Add("$r linha $i"); '// [MASCARADO pelo inventario: linha com senha/token]' } else { $ln }
    }
    Set-Content -Path $dest -Value $limpo -Encoding UTF8
}
L ""
if ($naoListados.Count) {
    L ("Scripts que existem fora das pastas oficiais mas NAO estao em nenhum .conf (talvez desligados): {0}" -f $naoListados.Count)
    $naoListados | Select-Object -First 80 | ForEach-Object { L ("- {0}" -f (Rel $_.FullName)) }
    L ""
}
$padrao = 'char|login|inventory|cart_inventory|storage|guild|guild_member|guild_castle|party|global_acc_reg_num|global_acc_reg_str|acc_reg_num|acc_reg_str|char_reg_num|char_reg_str|mapreg|item_db|item_db2|item_db_re|mob_db|mob_db2|mob_db_re|picklog|zenylog|mvplog|chatlog|atcommandlog|npclog|branchlog|cashlog|loginlog|vendings|vending_items|buyingstores|buyingstore_items|skill|memo|hotkey|quest|achievement|sc_data|mail|mail_attachments|ipbanlist|pet|homunculus|mercenary|elemental|friends|bonus_script|clan|market|sales|barter|db_roulette|interlog|charlog|guild_storage|guild_skill|guild_position|guild_alliance|guild_expulsion|auction|rodex|feelinfo|questlog'
$proprias = @($tabelas.Keys | Where-Object { $_ -notmatch "^($padrao)$" } | Sort-Object)
L ("Tabelas SQL usadas pelos scripts que NAO sao do padrao (provavelmente criadas pelo servidor antigo): {0}" -f $(if ($proprias.Count) { ($proprias -join ', ') } else { 'nenhuma' }))
L ""

# ---------- 3) Itens / monstros / mapas customizados ----------
L "## 3. Itens, monstros e mapas customizados"
$dbImp = @(Get-ChildItem (Join-Path $Origem 'db') -Recurse -File -ErrorAction SilentlyContinue | Where-Object { $_.FullName -match '\\(import|custom)\\|custom' })
foreach ($d in $dbImp) {
    $n = @(Get-Content $d.FullName -ErrorAction SilentlyContinue | Where-Object { $_ -match '\S' -and $_ -notmatch '^\s*(//|#)' }).Count
    if ($n) { L ("- {0}: {1} linhas uteis" -f (Rel $d.FullName), $n) }
}
$mapIdx = Join-Path $Origem 'db\map_index.txt'
if (Test-Path $mapIdx) { L ("- db\map_index.txt: {0} mapas" -f @(Get-Content $mapIdx | Where-Object { $_ -match '^\w' }).Count) }
L ""

# ---------- 4) Configuracao de batalha ----------
L "## 4. Configuracoes de jogo alteradas"
foreach ($b in 'conf\import\battle_conf.txt', 'conf\import\battle_conf.conf') {
    $bf = Join-Path $Origem $b
    if (Test-Path $bf) {
        L "``$b`` (sem comentarios):"; L '```'
        Get-Content $bf | Where-Object { $_ -match '\S' -and $_ -notmatch '^\s*//' } | ForEach-Object { L $_ }
        L '```'
    }
}
$rates = @(Get-ChildItem (Join-Path $Origem 'conf\battle') -Include exp.conf, drops.conf -Recurse -ErrorAction SilentlyContinue |
    Select-String -Pattern '^\s*(base_exp_rate|job_exp_rate|item_rate_\w+|max_aspd|max_parameter)\s*:')
foreach ($m in $rates) { L ("- {0}: ``{1}``" -f (Split-Path $m.Path -Leaf), $m.Line.Trim()) }
foreach ($g in 'conf\groups.yml', 'conf\groups.conf') { if (Test-Path (Join-Path $Origem $g)) { L "- Grupos/comandos de jogador: ``$g`` (copiado para a saida)"; Copy-Item (Join-Path $Origem $g) $Saida -Force } }
L ""

# ---------- 5) Codigo-fonte ----------
L "## 5. Mudancas no codigo-fonte"
if (Test-Path (Join-Path $Origem '.git')) {
    try {
        $st = & git -C $Origem status --porcelain -- src 2>$null
        L ("Arquivos de src com mudanca nao commitada: {0}" -f @($st).Count)
        @($st) | Select-Object -First 60 | ForEach-Object { L "- ``$_``" }
    } catch { L "git nao rodou." }
}
if (Test-Path $src) {
    $todos = @(Get-ChildItem $src -Recurse -File -Include *.c, *.cpp, *.h, *.hpp -ErrorAction SilentlyContinue)
    if ($todos.Count) {
        $mediana = ($todos | Sort-Object LastWriteTime)[[int]($todos.Count / 2)].LastWriteTime
        $novos = @($todos | Where-Object { $_.LastWriteTime -gt $mediana.AddDays(2) } | Sort-Object LastWriteTime -Descending)
        L ("Arquivos de src alterados depois da data comum do pacote ({0:dd/MM/yyyy}): {1} (indicio de mudanca no codigo)" -f $mediana, $novos.Count)
        $novos | Select-Object -First 60 | ForEach-Object { L ("- {0} ({1:dd/MM/yyyy})" -f (Rel $_.FullName), $_.LastWriteTime) }
        $marcas = @(Select-String -Path ($todos | ForEach-Object FullName) -Pattern '(?i)//.*\b(custom|mod\b|edit|sistema|adicionado|added)' -ErrorAction SilentlyContinue | Select-Object -First 40)
        if ($marcas.Count) { L "Comentarios que parecem marcar mudancas proprias:"; $marcas | ForEach-Object { L ("- {0}:{1}  ``{2}``" -f (Rel $_.Path), $_.LineNumber, $_.Line.Trim().Substring(0, [Math]::Min(100, $_.Line.Trim().Length))) } }
    }
}
L ""

# ---------- 6) SQL e cliente ----------
L "## 6. Arquivos SQL (so nomes; nada e lido)"
Get-ChildItem $Origem -Recurse -Include *.sql -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch '\\sql-files\\(upgrades|tools)\\' } |
    Select-Object -First 60 | ForEach-Object { L ("- {0} ({1:N0} KB)" -f (Rel $_.FullName), ($_.Length / 1KB)) }
L ""
L "## 7. Linhas mascaradas na copia dos scripts"
if ($segredos.Count) { $segredos | ForEach-Object { L "- $_" } } else { L "Nenhuma." }

$out = Join-Path $Saida 'relatorio.md'
Set-Content -Path $out -Value $rel -Encoding UTF8
Write-Host "Relatorio: $out"
Write-Host "Scripts copiados (com segredos mascarados): $scriptsOut"
Write-Host 'Mande o relatorio.md para o Claude (cole o conteudo na conversa). Os scripts: so depois de revisar.'
