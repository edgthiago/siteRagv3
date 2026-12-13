<#
.SYNOPSIS
  Instala as utilidades do RagnaVerse (NPCs de comunidade e de GM) no rAthena. Com backup e -Restaurar.

.DESCRIPTION
  Copia os scripts de C:\ragnaverse\npcs\utilidades (FORA do repositorio: sao adaptados de scripts de terceiros,
  gerados por C:\ragnaverse\npcs\gerar-utilidades.ps1) para <rAthena>\npc\custom\ragnaverse-utilidades e liga no
  npc\scripts_custom.conf, dentro do bloco "BEGIN/END ragnaverse-utilidades".

  O que entra:
    - Busca de Grupos        prontera 152,227   anuncio global "procuro grupo" (Tanker/DPS/Mobber/Healer), espera de 5 min
    - Transparencia de Cartas MVP  prontera 148,227   quanto de cada carta MVP existe no servidor (1 consulta a cada 30 min por conta)
    - Plagiador              nakhyang 50,28     Arruaceiro/Desordeiro copia 1 skill por 10.000 zeny
    - Anti-bot manual        comando de GM @antibot (nivel 99): manda o teste anti-macro para um personagem

  NAO reinicia nada: vale no proximo restart do map-server (ou @reloadscript por um GM, que recarrega todos os NPCs).

.EXAMPLE
  .\install-utilidades.ps1
  .\install-utilidades.ps1 -Restaurar          # tira so o bloco e a pasta das utilidades
#>
[CmdletBinding()]
param(
    [string]$RathenaDir = 'C:\rathena',
    [string]$ScriptsDir = 'C:\ragnaverse\npcs\utilidades',
    [switch]$Restaurar
)
$ErrorActionPreference = 'Stop'
$conf = Join-Path $RathenaDir 'npc\scripts_custom.conf'
$dst  = Join-Path $RathenaDir 'npc\custom\ragnaverse-utilidades'
$enc  = New-Object Text.UTF8Encoding $false

function Remove-Bloco([string]$Arquivo) {
    # tira so o bloco BEGIN/END ragnaverse-utilidades; o resto do arquivo fica como esta
    $linhas = [System.Collections.Generic.List[string]](Get-Content $Arquivo)
    $ini = $linhas.FindIndex({ param($l) $l -match 'BEGIN ragnaverse-utilidades' })
    if ($ini -ge 0) {
        $fim = $linhas.FindIndex($ini, { param($l) $l -match 'END ragnaverse-utilidades' })
        if ($fim -lt 0) { throw "Bloco ragnaverse-utilidades sem END em ${Arquivo}: corrija a mao." }
        $linhas.RemoveRange($ini, $fim - $ini + 1)
        [IO.File]::WriteAllLines($Arquivo, $linhas, $enc)
        return $true
    }
    return $false
}

if ($Restaurar) {
    if (Remove-Bloco $conf) { Write-Host 'removido: bloco ragnaverse-utilidades do scripts_custom.conf' }
    if (Test-Path $dst) { Remove-Item $dst -Recurse -Force; Write-Host 'removido: npc\custom\ragnaverse-utilidades' }
    Write-Host 'Pronto. Reinicie o map-server (ou @reloadscript) para os NPCs sumirem do jogo.'
    return
}

if (-not (Test-Path "$ScriptsDir\busca_grupo.txt")) { throw "Nao achei os scripts em $ScriptsDir (rode gerar-utilidades.ps1)." }

$bk = Join-Path 'C:\backups' ('utilidades-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
New-Item -ItemType Directory -Force "$bk\npc" | Out-Null
Copy-Item $conf "$bk\npc"
Write-Host "backup: $bk"

New-Item -ItemType Directory -Force $dst | Out-Null
Copy-Item "$ScriptsDir\*.txt" $dst -Force
[void](Remove-Bloco $conf)
$npcs = (Get-ChildItem $dst -Filter *.txt | Sort-Object Name | % { "npc: npc/custom/ragnaverse-utilidades/$($_.Name)" }) -join "`r`n"
$bloco = @"
// BEGIN ragnaverse-utilidades (gerado por ragnarok-vps/install-utilidades.ps1; nao edite aqui)
// Utilidades de comunidade e de GM (arquivos fora do repositorio: C:\ragnaverse\npcs\utilidades)
$npcs
// END ragnaverse-utilidades
"@
[IO.File]::AppendAllText($conf, "`r`n" + $bloco + "`r`n", $enc)
Write-Host 'Utilidades ligadas no scripts_custom.conf. Valem no proximo restart do map-server.'
Write-Host "Para voltar:  .\install-utilidades.ps1 -Restaurar"
