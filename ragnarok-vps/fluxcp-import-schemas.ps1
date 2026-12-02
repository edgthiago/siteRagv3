<#
.SYNOPSIS
  Importa as tabelas do FluxCP (cp_*) direto no banco e marca como instaladas, sem o instalador web.
  Porta de fluxcp-import-schemas.sh para Windows. Sem segredos (senha lida de inter_conf.txt ou
  da variavel RA_DB_PASSWORD, nunca impressa). Pode rodar de novo: schemas ja marcados sao pulados.
#>
[CmdletBinding()]
param(
    [string]$FluxDir    = 'C:\fluxcp',
    [string]$RathenaDir = 'C:\rathena',
    [string]$Mysql      = 'C:\Program Files\MariaDB 13.1\bin\mysql.exe',
    [string]$DbHost     = '127.0.0.1',
    [string]$DbUser     = 'rathena',
    [string]$DbName     = 'ragnarok',
    [string]$Server     = 'FluxRO'
)
$ErrorActionPreference = 'Stop'
$pw = $env:RA_DB_PASSWORD
if (-not $pw) {
    $l = Get-Content (Join-Path $RathenaDir 'conf\import\inter_conf.txt') | Where-Object { $_ -match '^login_server_pw:' } | Select-Object -First 1
    if (-not $l) { throw 'Defina RA_DB_PASSWORD ou login_server_pw em conf\import\inter_conf.txt' }
    $pw = ($l -split ':\s*', 2)[1].Trim()
}
$env:MYSQL_PWD = $pw
try {
    function Import-Dir([string]$sqlDir, [string]$markDir) {
        New-Item -ItemType Directory -Force $markDir | Out-Null
        # ordem pela data no nome (cp_banlog.20131213174201.sql), como no script Linux
        $arqs = Get-ChildItem $sqlDir -Filter *.sql | Sort-Object { [int64](($_.BaseName -split '\.')[-1]) }
        foreach ($f in $arqs) {
            $marker = Join-Path $markDir ($f.BaseName + '.txt')
            if (Test-Path $marker) { continue }
            cmd /c "`"$Mysql`" --force --host=$DbHost --user=$DbUser --default-character-set=utf8mb4 --database=$DbName < `"$($f.FullName)`"" 2>&1 | Out-Null
            if ($LASTEXITCODE -eq 0) { New-Item -ItemType File $marker | Out-Null; Write-Host "ok   $($f.BaseName)" }
            else { Write-Host "ERRO $($f.BaseName)" }
        }
    }
    Import-Dir (Join-Path $FluxDir 'data\schemas\logindb')   (Join-Path $FluxDir "data\logs\schemas\logindb\$Server")
    Import-Dir (Join-Path $FluxDir 'data\schemas\charmapdb') (Join-Path $FluxDir "data\logs\schemas\charmapdb\$Server\$Server")
    Write-Host 'Pronto. Abra o site e recarregue com Ctrl+F5.'
}
finally { Remove-Item Env:MYSQL_PWD -ErrorAction SilentlyContinue }
