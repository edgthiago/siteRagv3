<#
.SYNOPSIS
  Cria as tabelas da Guerra de MVPs (guerra_mvp_edicoes, _lutas, _ranking) no banco ragnarok.
  NAO reinicia nada. Idempotente (CREATE TABLE IF NOT EXISTS). Com -Restaurar apaga as 3 tabelas
  (antes grava um dump em C:\backups).

.EXAMPLE
  .\install-guerra-mvp.ps1
  .\install-guerra-mvp.ps1 -Restaurar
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
$esquema = @'
-- RagnaVerse: Guerra de MVPs (torneio semanal). So CREATE IF NOT EXISTS: nada e apagado.
CREATE TABLE IF NOT EXISTS guerra_mvp_edicoes (
  id        INT UNSIGNED NOT NULL AUTO_INCREMENT,
  inicio    DATETIME NOT NULL,
  fim       DATETIME NULL,
  status    VARCHAR(16) NOT NULL DEFAULT 'andamento',   -- andamento | concluida | cancelada
  campeao   VARCHAR(40) NULL,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS guerra_mvp_lutas (
  edicao    INT UNSIGNED NOT NULL,
  rodada    TINYINT UNSIGNED NOT NULL,                  -- 1 = quartas, 2 = semifinal, 3 = final (com 8 MVPs)
  luta      TINYINT UNSIGNED NOT NULL,
  nome_a    VARCHAR(40) NOT NULL,
  nome_b    VARCHAR(40) NOT NULL,
  apostas_a SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  apostas_b SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  vencedor  TINYINT UNSIGNED NOT NULL DEFAULT 0,        -- 0 = ainda nao decidida, 1 = A, 2 = B, 3 = empate (apostas devolvidas)
  PRIMARY KEY (edicao, rodada, luta)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS guerra_mvp_ranking (
  account_id INT UNSIGNED NOT NULL,
  nome       VARCHAR(30) NOT NULL,
  apostas    INT UNSIGNED NOT NULL DEFAULT 0,
  acertos    INT UNSIGNED NOT NULL DEFAULT 0,
  pontos     INT UNSIGNED NOT NULL DEFAULT 0,
  zeny_ganho BIGINT UNSIGNED NOT NULL DEFAULT 0,
  ultima     DATETIME NULL,
  PRIMARY KEY (account_id),
  KEY idx_pontos (pontos)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
'@
$tabelas = 'guerra_mvp_edicoes', 'guerra_mvp_lutas', 'guerra_mvp_ranking'

$pw = $env:RA_DB_PASSWORD
if (-not $pw) {
    $l = Get-Content (Join-Path $RathenaDir 'conf\import\inter_conf.txt') | Where-Object { $_ -match '^login_server_pw:' } | Select-Object -First 1
    if (-not $l) { throw 'Defina RA_DB_PASSWORD ou login_server_pw em conf\import\inter_conf.txt' }
    $pw = ($l -replace '^login_server_pw:\s*', '').Trim()
}
$env:MYSQL_PWD = $pw
try {
    if ($Restaurar) {
        $arq = Join-Path $BackupDir ("guerra_mvp_{0:yyyyMMdd_HHmmss}.sql" -f (Get-Date))
        cmd /c "`"$dump`" --host=$DbHost --user=$DbUser --no-tablespaces $DbName $($tabelas -join ' ') > `"$arq`"" 2>&1 | Out-Null
        if ($LASTEXITCODE -ne 0) { throw 'Falha no dump; nada foi apagado.' }
        Write-Host "dump: $arq"
        foreach ($t in $tabelas) { & $mysql --host=$DbHost --user=$DbUser --database=$DbName -e "DROP TABLE IF EXISTS $t" }
        Write-Host 'tabelas removidas'
        return
    }
    $tmp = Join-Path $env:TEMP "guerra_mvp_esquema.sql"; Set-Content -Path $tmp -Value $esquema -Encoding ASCII
    cmd /c "`"$mysql`" --host=$DbHost --user=$DbUser --default-character-set=utf8mb4 --database=$DbName < `"$tmp`"" 2>&1 | Out-Null; Remove-Item $tmp -ErrorAction SilentlyContinue
    if ($LASTEXITCODE -ne 0) { throw 'Falha ao criar as tabelas da Guerra de MVPs' }
    Write-Host 'banco: tabelas da Guerra de MVPs prontas'
} finally { Remove-Item Env:MYSQL_PWD -ErrorAction SilentlyContinue }
