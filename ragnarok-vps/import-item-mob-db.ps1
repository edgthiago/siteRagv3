<#
.SYNOPSIS
  Preenche o Banco de itens e de monstros do FluxCP (tabelas item_db / mob_db) no Windows.
  Porta de import-item-mob-db.sh. Sem segredos: a senha do banco e lida de conf\import\inter_conf.txt
  em tempo de execucao (ou da variavel de ambiente RA_DB_PASSWORD) e nunca e impressa.

.DESCRIPTION
  1) Detecta o modo (PRERE em src\custom\defines_pre.hpp => tabelas sem sufixo; senao *_re).
  2) Faz backup de sql-files\ em <RathenaDir>\backup-yaml2sql-<data>.
  3) Converte db\pre-re\*.yml em SQL com o yaml2sql. O yaml2sql original pergunta Y/N lendo o
     teclado do console, entao compila-se uma copia temporaria com CONVERT_ALL (sem perguntas),
     fora do repositorio, sem tocar no yaml2sql.exe original.
  4) Importa: cria a estrutura so se a tabela NAO existir (nunca faz DROP de dados existentes) e
     importa os dados com REPLACE INTO (pode rodar de novo).

.EXAMPLE
  .\import-item-mob-db.ps1
  .\import-item-mob-db.ps1 -SkipConvert    # so reimporta os .sql ja gerados
#>
[CmdletBinding()]
param(
    [string]$RathenaDir = 'C:\rathena',
    [string]$Mysql      = 'C:\Program Files\MariaDB 13.1\bin\mysql.exe',
    [string]$MSBuild    = 'C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\MSBuild\Current\Bin\MSBuild.exe',
    [string]$DbHost     = '127.0.0.1',
    [string]$DbUser     = 'rathena',
    [string]$DbName     = 'ragnarok',
    [switch]$SkipConvert
)
$ErrorActionPreference = 'Stop'
foreach ($p in @($RathenaDir, $Mysql)) { if (-not (Test-Path $p)) { throw "Nao encontrei: $p" } }

# --- senha: variavel de ambiente ou inter_conf.txt (nunca impressa) ---
$pw = $env:RA_DB_PASSWORD
if (-not $pw) {
    $linha = Get-Content (Join-Path $RathenaDir 'conf\import\inter_conf.txt') | Where-Object { $_ -match '^login_server_pw:' } | Select-Object -First 1
    if (-not $linha) { throw 'Defina RA_DB_PASSWORD ou login_server_pw em conf\import\inter_conf.txt' }
    $pw = ($linha -split ':\s*', 2)[1].Trim()
}
$env:MYSQL_PWD = $pw
function Sql([string]$query) { & $Mysql "--host=$DbHost" "--user=$DbUser" "--database=$DbName" --skip-column-names "--execute=$query"; if ($LASTEXITCODE -ne 0) { throw "Falha SQL: $query" } }
function SqlFile([string]$file) {
    cmd /c "`"$Mysql`" --host=$DbHost --user=$DbUser --default-character-set=utf8mb4 --database=$DbName < `"$file`"" 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Falha ao importar $file" }
}

try {
    # --- 1) modo ---
    $defs = Get-Content (Join-Path $RathenaDir 'src\custom\defines_pre.hpp')
    $prere = [bool]($defs | Where-Object { $_ -match '^\s*#define\s+PRERE\b' })
    $SUF = if ($prere) { '' } else { '_re' }
    Write-Host ("==> Modo do servidor: {0} (tabelas item_db{1} e mob_db{1})" -f $(if ($prere) { 'pre-renovacao' } else { 'renovacao' }), $SUF)

    $sqlDir = Join-Path $RathenaDir 'sql-files'
    if (-not $SkipConvert) {
        # --- 2) backup ---
        $bk = Join-Path $RathenaDir ("backup-yaml2sql-{0}" -f (Get-Date -Format 'yyyyMMdd-HHmmss'))
        Copy-Item $sqlDir (Join-Path $bk 'sql-files') -Recurse
        Write-Host "==> Backup de sql-files em $bk"

        # --- 3) converter (copia sem perguntas) ---
        $tmp = Join-Path ([IO.Path]::GetTempPath()) 'ragnaverse-y2s'
        New-Item -ItemType Directory -Force "$tmp\out", "$tmp\obj" | Out-Null
        Write-Host '==> Compilando yaml2sql sem perguntas (copia temporaria)'
        $env:CL = '/DCONVERT_ALL'
        try {
            & $MSBuild (Join-Path $RathenaDir 'src\tool\yaml2sql.vcxproj') /p:Configuration=Release /p:Platform=x64 "/p:SolutionDir=$RathenaDir\" "/p:OutDir=$tmp\out\" "/p:IntDir=$tmp\obj\" /nologo /v:quiet | Out-Null
        } finally { Remove-Item Env:CL -ErrorAction SilentlyContinue }
        if (-not (Test-Path "$tmp\out\yaml2sql.exe")) { throw 'yaml2sql nao foi compilado' }
        $exe = Join-Path $RathenaDir 'yaml2sql-all.tmp.exe'   # precisa rodar de dentro de C:\rathena
        Copy-Item "$tmp\out\yaml2sql.exe" $exe -Force
        try {
            Push-Location $RathenaDir
            Write-Host '==> Convertendo YAML para SQL'
            & $exe | Where-Object { $_ -match 'Done converting|Error' } | ForEach-Object { Write-Host "   $_" }
        } finally { Pop-Location; Remove-Item $exe -Force -ErrorAction SilentlyContinue }
    }

    # --- 4) importar ---
    Write-Host "==> Importando no banco $DbName"
    $existentes = @((Sql "SELECT table_name FROM information_schema.tables WHERE table_schema='$DbName'") -split "`r?`n")
    $estrutura = "item_db$SUF", "item_db2$SUF", "mob_db2$SUF", "mob_skill_db$SUF", "mob_skill_db2$SUF"   # mob_db traz CREATE junto
    foreach ($t in $estrutura) {
        if ($existentes -contains $t) { Write-Host "   estrutura de $t ja existe (mantida)"; continue }
        SqlFile (Join-Path $sqlDir "$t.sql"); Write-Host "   criada $t"
    }
    foreach ($t in "item_db${SUF}_usable", "item_db${SUF}_equip", "item_db${SUF}_etc", "mob_db$SUF") {
        $f = Join-Path $sqlDir "$t.sql"
        if ($t -eq "mob_db$SUF" -and ($existentes -contains $t) -and (Test-Path $f)) {
            # mob_db.sql inclui DROP TABLE: se a tabela ja existe, importa so as linhas REPLACE INTO
            $so = Join-Path ([IO.Path]::GetTempPath()) 'mob_db_replace_only.sql'
            [IO.File]::WriteAllLines($so, [string[]](Get-Content $f | Where-Object { $_ -match '^REPLACE INTO' }), (New-Object System.Text.UTF8Encoding($false)))
            SqlFile $so; Remove-Item $so -Force; Write-Host "   atualizado $t (so dados)"; continue
        }
        if ((Test-Path $f) -and (Select-String $f -Pattern 'REPLACE INTO' -Quiet)) { SqlFile $f; Write-Host "   importado $t" }
        else { Write-Host "   sem dados em $t" }
    }
    Write-Host ''
    Write-Host ("Itens:    {0}" -f (Sql "SELECT COUNT(*) FROM item_db$SUF"))
    Write-Host ("Monstros: {0}" -f (Sql "SELECT COUNT(*) FROM mob_db$SUF"))
    Write-Host 'Pronto. Abra o painel: Database > Item/Mob (Ctrl+F5).'
}
finally { Remove-Item Env:MYSQL_PWD -ErrorAction SilentlyContinue }
