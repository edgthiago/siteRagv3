<#
.SYNOPSIS
  Cria as tabelas do Ranking PvP (pvp_ranking, pvp_ranking_meta, pvp_ranking_historico) no banco ragnarok.
  Usadas por server\npc\pvp_ranking.txt (Arena PvP) e pelo site (/api/?endpoint=pvp, ranking-pvp.html).
  NAO reinicia nada. Idempotente (CREATE TABLE IF NOT EXISTS). Com -Restaurar grava um dump em
  C:\backups e apaga as 3 tabelas.

.EXAMPLE
  .\install-pvp-ranking.ps1
  .\install-pvp-ranking.ps1 -Restaurar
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
$tabelas = 'pvp_ranking', 'pvp_ranking_meta', 'pvp_ranking_historico'
$esquema = @'
CREATE TABLE IF NOT EXISTS pvp_ranking (      -- uma linha por personagem no periodo (mes)
  char_id INT UNSIGNED NOT NULL,
  kills   INT UNSIGNED NOT NULL DEFAULT 0,      -- vitorias que contaram (anti-abuso no script)
  mortes  INT UNSIGNED NOT NULL DEFAULT 0,
  seq_max INT UNSIGNED NOT NULL DEFAULT 0,      -- maior sequencia de vitorias sem morrer
  ultima  DATETIME NULL,                        -- ultima vitoria (desempate: quem chegou primeiro ganha)
  PRIMARY KEY (char_id),
  KEY idx_kills (kills)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS pvp_ranking_meta (
  chave VARCHAR(20) NOT NULL,
  valor VARCHAR(40) NOT NULL,
  PRIMARY KEY (chave)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS pvp_ranking_historico (   -- Hall da Fama: top 3 de cada periodo, com o visual na epoca
  periodo    VARCHAR(24) NOT NULL,
  posicao    TINYINT UNSIGNED NOT NULL,
  char_id    INT UNSIGNED NOT NULL,
  nome       VARCHAR(30) NOT NULL,
  classe     SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  sexo       CHAR(1) NOT NULL DEFAULT 'M',
  cabelo     SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  cor_cabelo SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  cor_roupa  SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  corpo      SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  topo       SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  meio       SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  baixo      SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  robe       SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  kills      INT UNSIGNED NOT NULL DEFAULT 0,
  mortes     INT UNSIGNED NOT NULL DEFAULT 0,
  premio     VARCHAR(120) NOT NULL DEFAULT '',
  data       DATETIME NOT NULL,
  PRIMARY KEY (periodo, posicao)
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
        $arq = Join-Path $BackupDir ("pvp_ranking_{0:yyyyMMdd_HHmmss}.sql" -f (Get-Date))
        cmd /c "`"$dump`" --host=$DbHost --user=$DbUser --no-tablespaces $DbName $($tabelas -join ' ') > `"$arq`"" 2>&1 | Out-Null
        if ($LASTEXITCODE -ne 0) { throw 'Falha no dump; nada foi apagado.' }
        Write-Host "dump: $arq"
        foreach ($t in $tabelas) { & $mysql --host=$DbHost --user=$DbUser --database=$DbName -e "DROP TABLE IF EXISTS $t" }
        Write-Host 'tabelas removidas'
        return
    }
    $tmp = Join-Path $env:TEMP 'pvp_ranking_esquema.sql'
    Set-Content -Path $tmp -Value $esquema -Encoding ASCII
    cmd /c "`"$mysql`" --host=$DbHost --user=$DbUser --default-character-set=utf8mb4 --database=$DbName < `"$tmp`"" 2>&1 | Out-Null
    $rc = $LASTEXITCODE
    Remove-Item $tmp -ErrorAction SilentlyContinue
    if ($rc -ne 0) { throw 'Falha ao criar as tabelas do Ranking PvP' }
    Write-Host 'banco: tabelas do Ranking PvP prontas'
} finally { Remove-Item Env:MYSQL_PWD -ErrorAction SilentlyContinue }
