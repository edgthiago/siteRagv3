<#
.SYNOPSIS
  Cria as tabelas do Tesouro Perdido (tesouro_edicoes e tesouro_ranking) no banco ragnarok.
  NAO reinicia nada. Idempotente (CREATE TABLE IF NOT EXISTS). Com -Restaurar grava um dump em
  C:\backups e apaga as 2 tabelas.

.EXAMPLE
  .\install-tesouro-perdido.ps1
  .\install-tesouro-perdido.ps1 -Restaurar
#>
[CmdletBinding()]
param(
    [string]$RathenaDir = 'C:\rathena',
    [string]$BackupDir  = 'C:\backups',
    [string]$BinDir     = 'C:\Program Files\MariaDB 13.1\bin',
    [string]$DbHost     = '127.0.0.1',
    [string]$DbUser     = 'rathena',
    [string]$DbName     = 'ragnarok',
    [switch]$Restaurar
)
$ErrorActionPreference = 'Stop'
$mysql = Join-Path $BinDir 'mysql.exe'
$dump  = Join-Path $BinDir 'mysqldump.exe'
$tabelas = 'tesouro_edicoes', 'tesouro_ranking'
$esquema = @'
CREATE TABLE IF NOT EXISTS tesouro_edicoes (
  id           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  inicio       DATETIME NOT NULL,
  fim          DATETIME NULL,
  status       VARCHAR(16) NOT NULL DEFAULT 'andamento',   -- andamento | achado | ninguem
  mapa         VARCHAR(20) NOT NULL,
  x            SMALLINT UNSIGNED NULL,
  y            SMALLINT UNSIGNED NULL,
  tempo_s      INT UNSIGNED NULL,
  achado_por   VARCHAR(30) NULL,
  achadores    TINYINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS tesouro_ranking (
  account_id INT UNSIGNED NOT NULL,
  nome       VARCHAR(30) NOT NULL,
  tesouros   INT UNSIGNED NOT NULL DEFAULT 0,   -- vezes em 1o lugar
  premios    INT UNSIGNED NOT NULL DEFAULT 0,   -- vezes que pegou qualquer premio
  ultima     DATETIME NULL,
  PRIMARY KEY (account_id),
  KEY idx_tesouros (tesouros)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
'@

$pw = $env:RA_DB_PASSWORD
if (-not $pw) {
    $l = Get-Content (Join-Path $RathenaDir 'conf\import\inter_conf.txt') | Where-Object { $_ -match '^login_server_pw:' } | Select-Object -First 1
    if (-not $l) { throw 'Defina RA_DB_PASSWORD ou login_server_pw em conf\import\inter_conf.txt' }
    $pw = ($l -replace '^login_server_pw:\s*', '').Trim()
}
$env:MYSQL_PWD = $pw
try {
    if ($Restaurar) {
        $arq = Join-Path $BackupDir ("tesouro_{0:yyyyMMdd_HHmmss}.sql" -f (Get-Date))
        cmd /c "`"$dump`" --host=$DbHost --user=$DbUser --no-tablespaces $DbName $($tabelas -join ' ') > `"$arq`"" 2>&1 | Out-Null
        if ($LASTEXITCODE -ne 0) { throw 'Falha no dump; nada foi apagado.' }
        Write-Host "dump: $arq"
        foreach ($t in $tabelas) { & $mysql --host=$DbHost --user=$DbUser --database=$DbName -e "DROP TABLE IF EXISTS $t" }
        Write-Host 'tabelas removidas'
        return
    }
    $tmp = Join-Path $env:TEMP 'tesouro_esquema.sql'
    Set-Content -Path $tmp -Value $esquema -Encoding ASCII
    cmd /c "`"$mysql`" --host=$DbHost --user=$DbUser --default-character-set=utf8mb4 --database=$DbName < `"$tmp`"" 2>&1 | Out-Null
    $rc = $LASTEXITCODE
    Remove-Item $tmp -ErrorAction SilentlyContinue
    if ($rc -ne 0) { throw 'Falha ao criar as tabelas do Tesouro Perdido' }
    Write-Host 'banco: tabelas do Tesouro Perdido prontas'
} finally { Remove-Item Env:MYSQL_PWD -ErrorAction SilentlyContinue }
