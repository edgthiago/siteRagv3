# Diagnostico (somente leitura): o cliente serve para o PACKETVER do servidor?
# Uso:  .\check-client-packetver.ps1 -Zip C:\caminho\iRO-Client-Oct-10-2026.zip
# Nao altera nada: extrai o zip numa pasta temporaria e le a data de compilacao dos .exe.
param(
    [Parameter(Mandatory)][string]$Zip,
    [string]$RathenaDir = 'C:\rathena'
)
$ErrorActionPreference = 'Stop'

# 1) PACKETVER configurado no servidor e o maximo que o codigo conhece
$pre = Join-Path $RathenaDir 'src\custom\defines_pre.hpp'
Write-Host "== Servidor =="
Select-String -Path $pre -Pattern 'PACKETVER|PRERE' | ForEach-Object { $_.Line.Trim() }
$maxPv = Select-String -Path (Join-Path $RathenaDir 'src\map\packets.hpp'),(Join-Path $RathenaDir 'src\common\mmo.hpp') `
    -Pattern 'PACKETVER\s*(>=|==)\s*(\d{8})' -AllMatches |
    ForEach-Object { $_.Matches } | ForEach-Object { [int]$_.Groups[2].Value } | Sort-Object -Descending | Select-Object -First 1
Write-Host "Maior PACKETVER referenciado em packets.hpp/mmo.hpp: $maxPv"

# 2) Extrair e ler a data de compilacao (PE TimeDateStamp) de cada .exe
$tmp = Join-Path $env:TEMP ('cliente-' + [guid]::NewGuid().ToString('N'))
Expand-Archive -Path $Zip -DestinationPath $tmp
Write-Host "`n== Cliente (extraido em $tmp) =="
Get-ChildItem $tmp -Recurse -Filter *.exe | ForEach-Object {
    $b = [IO.File]::ReadAllBytes($_.FullName)
    $pe = [BitConverter]::ToInt32($b, 0x3C)
    $ts = [BitConverter]::ToUInt32($b, $pe + 8)
    $d  = [DateTimeOffset]::FromUnixTimeSeconds($ts).UtcDateTime
    '{0,-40} compilado em {1:yyyy-MM-dd}  (PACKETVER ~ {1:yyyyMMdd})' -f $_.Name, $d
}
Write-Host "`nRegra: o PACKETVER do servidor precisa ser igual ao do .exe (ou o .exe precisa ser compativel/ajustado)."
Write-Host "Se a data do .exe for maior que o PACKETVER maximo acima, o rAthena atual nao o suporta."
Write-Host "Confira tambem clientinfo.xml (IP 177.155.199.116, portas 6900) e se ha 'packet obfuscation' no .exe."
