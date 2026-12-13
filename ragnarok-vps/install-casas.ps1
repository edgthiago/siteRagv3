<#
.SYNOPSIS
  Instala o sistema de Casas de aluguel do RagnaVerse (Prontera Lado B a G). Com backup e -Restaurar.

.DESCRIPTION
  Pre-requisitos (ja existem na VPS): os 330 mapas rent* no conf\maps_athena.conf, em db\import\map_index.txt e nos
  map_cache.dat. Os arquivos .gat/.rsw/.gnd tambem precisam estar no CLIENTE dos jogadores.

  O que faz (nao reinicia nada; vale no proximo restart do map-server):
    - copia os scripts de C:\ragnaverse\npcs\casas (FORA do repositorio: sao de terceiros, gerados por
      C:\ragnaverse\npcs\gerar-casas.ps1) para <rAthena>\npc\custom\ragnaverse-casas e liga no
      npc\scripts_custom.conf (bloco "BEGIN/END ragnaverse-casas");
    - cria o item 51131 "Contrato de Aluguel [30 Dias]" em db\import\item_db.yml;
    - poe o contrato na Loja de Cash (db\import\item_cash.yml, aba Rental) por -PrecoCash.

  Como funciona no jogo: o jogador compra o contrato na Loja de Cash, fala com o Corretor de Imoveis
  (Prontera 142,179), escolhe o lado da villa e recebe uma casa por 30 dias. O Corretor de dentro da casa
  estende o prazo com outro contrato. Dentro da casa: Kafra, ferreiro, resetadora, encantador de arma e bonus de drop.

  Obs.: o item 51131 e custom. Para aparecer com nome e icone no cliente, o cliente precisa conhecer o ID
  (iteminfo). Sem isso o jogador ve "item desconhecido".

.EXAMPLE
  .\install-casas.ps1                      # preco padrao 5000 de cash
  .\install-casas.ps1 -PrecoCash 8000
  .\install-casas.ps1 -Restaurar           # tira so os blocos e a pasta das casas (casas ja alugadas nao sao apagadas do banco)
#>
[CmdletBinding()]
param(
    [string]$RathenaDir = 'C:\rathena',
    [string]$ScriptsDir = 'C:\ragnaverse\npcs\casas',
    [int]$PrecoCash = 5000,
    [switch]$Restaurar
)
$ErrorActionPreference = 'Stop'
$Bloco = 'ragnaverse-casas'
$Arquivos = 'npc\scripts_custom.conf', 'db\import\item_db.yml', 'db\import\item_cash.yml'
$dst = Join-Path $RathenaDir 'npc\custom\ragnaverse-casas'
$enc = New-Object Text.UTF8Encoding $false

function Remove-Bloco([string]$Arquivo) {
    $linhas = [System.Collections.Generic.List[string]](Get-Content $Arquivo)
    $ini = $linhas.FindIndex({ param($l) $l -match "BEGIN $Bloco" })
    if ($ini -lt 0) { return $false }
    $fim = $linhas.FindIndex($ini, { param($l) $l -match "END $Bloco" })
    if ($fim -lt 0) { throw "Bloco $Bloco sem END em ${Arquivo}: corrija a mao." }
    $linhas.RemoveRange($ini, $fim - $ini + 1)
    [IO.File]::WriteAllLines($Arquivo, $linhas, $enc)
    return $true
}
function Set-Bloco([string]$Arquivo, [string]$Conteudo, [string]$AntesDe) {
    # troca (ou cria) o bloco; $AntesDe = regex da linha antes da qual inserir (vazio = fim do arquivo)
    [void](Remove-Bloco $Arquivo)
    $linhas = [System.Collections.Generic.List[string]](Get-Content $Arquivo)
    $pos = $linhas.Count
    if ($AntesDe) { $i = $linhas.FindIndex({ param($l) $l -match $AntesDe }); if ($i -ge 0) { $pos = $i } }
    $linhas.InsertRange($pos, [string[]]($Conteudo -split "`r?`n"))
    [IO.File]::WriteAllLines($Arquivo, $linhas, $enc)
}

if ($Restaurar) {
    foreach ($a in $Arquivos) { if (Remove-Bloco (Join-Path $RathenaDir $a)) { Write-Host "removido bloco de: $a" } }
    if (Test-Path $dst) { Remove-Item $dst -Recurse -Force; Write-Host 'removido: npc\custom\ragnaverse-casas' }
    Write-Host 'Pronto. Reinicie o map-server para as casas sumirem. As variaveis das casas alugadas ficam no banco.'
    return
}

if (-not (Test-Path "$ScriptsDir\01_Rent_Engine.txt")) { throw "Nao achei os scripts em $ScriptsDir (rode gerar-casas.ps1)." }
$cash = Join-Path $RathenaDir 'db\import\item_cash.yml'
if (-not (Select-String $cash -Pattern '^\s*Body:' -Quiet)) { throw "$cash nao tem 'Body:' (o VIP ainda nao foi instalado?). Rode install-vip.ps1 antes." }

$bk = Join-Path 'C:\backups' ('casas-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
foreach ($a in $Arquivos) {
    $d = Join-Path $bk (Split-Path $a); New-Item -ItemType Directory -Force $d | Out-Null
    Copy-Item (Join-Path $RathenaDir $a) $d
}
Write-Host "backup: $bk"

# 1) scripts
New-Item -ItemType Directory -Force $dst | Out-Null
Copy-Item "$ScriptsDir\*.txt" $dst -Force
$npcs = (Get-ChildItem $dst -Filter *.txt | Sort-Object Name | % { "npc: npc/custom/ragnaverse-casas/$($_.Name)" }) -join "`r`n"
Set-Bloco (Join-Path $RathenaDir 'npc\scripts_custom.conf') @"
// BEGIN $Bloco (gerado por ragnarok-vps/install-casas.ps1; nao edite aqui)
// Casas de aluguel: Prontera Lado B a G (arquivos fora do repositorio: C:\ragnaverse\npcs\casas)
$npcs
// END $Bloco
"@ $null

# 2) item do contrato
Set-Bloco (Join-Path $RathenaDir 'db\import\item_db.yml') @"
# BEGIN $Bloco (gerado por ragnarok-vps/install-casas.ps1; nao edite aqui)
  - Id: 51131
    AegisName: Contrato_Aluguel_30d
    Name: "Contrato de Aluguel [30 Dias]"
    Type: Etc
    Weight: 10
    Trade:
      NoDrop: true
      NoSell: true
      NoCart: true
      NoGuildStorage: true
      NoMail: true
      NoAuction: true
# END $Bloco
"@ '^(# BEGIN ragnaverse-ebg|Footer:)'

# 3) Loja de Cash (uma aba nova no fim do Body, depois do bloco do VIP)
Set-Bloco $cash @"
# BEGIN $Bloco (gerado por ragnarok-vps/install-casas.ps1; nao edite aqui)
  - Tab: Rental
    Items:
      - Item: Contrato_Aluguel_30d
        Price: $PrecoCash
# END $Bloco
"@ $null

Write-Host "Casas ligadas (contrato por $PrecoCash de cash). Valem no proximo restart do map-server."
Write-Host 'Teste: @cash +<valor> -> Loja de Cash -> aba Rental -> Corretor de Imoveis (Prontera 142,179).'
Write-Host 'Para voltar:  .\install-casas.ps1 -Restaurar'
