<#
.SYNOPSIS
  Liga o sistema VIP do RagnaVerse: Ticket VIP na Loja de Cash + Sala VIP (quiz_02). Com backup e -Restaurar.

.DESCRIPTION
  Pre-requisito: executaveis compilados com VIP_ENABLE (src\config\core.hpp) na copia C:\rathena-ebg.

  Passo 1 (padrao, nao reinicia nada):
    - copia os scripts da Sala VIP de C:\ragnaverse\npcs\vip (FORA do repositorio: sao adaptados de scripts de
      terceiros) para <rAthena>\npc\custom\ragnaverse-vip e liga no npc\scripts_custom.conf;
    - cria os tickets VIP em db\import\item_db.yml (itens oficiais 23209/23213/23207, que o cliente ja conhece):
        [1Day] Premium Subscription Box  = 1 dia de VIP
        [7Day] Premium Subscription Box  = 7 dias
        [30Day] Premium Subscription Box = 30 dias
    - poe os tickets na Loja de Cash (db\import\item_cash.yml), aba "Novos".
  Passo 2 (-TrocarExecutaveis): para map, char e login, guarda os .exe atuais no backup, copia os novos de
    C:\rathena-ebg e sobe login, char e map de novo. DERRUBA QUEM ESTIVER JOGANDO (1 a 2 minutos).

  Cash: o dono credita com @cash +<valor> (no personagem) ou @points. Precos abaixo em $Precos.
  Tudo que o script muda fica entre "BEGIN ragnaverse-vip" / "END ragnaverse-vip".

.EXAMPLE
  .\install-vip.ps1                          # arquivos (vale no proximo restart / @reloadscript + @reloaditemdb)
  .\install-vip.ps1 -TrocarExecutaveis       # troca os .exe e reinicia o jogo
  .\install-vip.ps1 -Restaurar C:\backups\vip-20261203-220000
#>
[CmdletBinding()]
param(
    [string]$RathenaDir = 'C:\rathena',
    [string]$BuildDir   = 'C:\rathena-ebg',
    [string]$ScriptsDir = 'C:\ragnaverse\npcs\vip',
    [switch]$TrocarExecutaveis,
    [string]$Restaurar
)
$ErrorActionPreference = 'Stop'
$Precos = @{ Premium_Box_1d = 1000; Premium_Box_5d7 = 5000; Premium_Box = 15000 }   # em cash (ROPs)
$Exes   = 'login-server.exe', 'char-server.exe', 'map-server.exe'
$Servicos = 'RagnaVerse-RA-login', 'RagnaVerse-RA-char', 'RagnaVerse-RA-map'
$Arquivos = 'npc\scripts_custom.conf', 'db\import\item_db.yml', 'db\import\item_cash.yml'

function Set-Bloco([string]$Arquivo, [string]$Conteudo, [string]$AntesDe) {
    # troca (ou cria) o bloco BEGIN/END ragnaverse-vip; $AntesDe = regex da linha antes da qual inserir
    $linhas = [System.Collections.Generic.List[string]](Get-Content $Arquivo)
    $ini = $linhas.FindIndex({ param($l) $l -match 'BEGIN ragnaverse-vip' })
    if ($ini -ge 0) {
        $fim = $linhas.FindIndex($ini, { param($l) $l -match 'END ragnaverse-vip' })
        $linhas.RemoveRange($ini, $fim - $ini + 1)
    }
    $pos = $linhas.Count
    if ($AntesDe) { $i = $linhas.FindIndex({ param($l) $l -match $AntesDe }); if ($i -ge 0) { $pos = $i } }
    $linhas.InsertRange($pos, [string[]]($Conteudo -split "`r?`n"))
    [IO.File]::WriteAllLines($Arquivo, $linhas, (New-Object Text.UTF8Encoding $false))
}

if ($Restaurar) {
    foreach ($a in $Arquivos) { $b = Join-Path $Restaurar $a; if (Test-Path $b) { Copy-Item $b (Join-Path $RathenaDir $a) -Force; Write-Host "restaurado: $a" } }
    $vip = Join-Path $RathenaDir 'npc\custom\ragnaverse-vip'
    if (Test-Path $vip) { Remove-Item $vip -Recurse -Force; Write-Host 'removido: npc\custom\ragnaverse-vip' }
    if (Test-Path (Join-Path $Restaurar 'exe')) {
        Write-Host 'Parando o jogo para voltar os .exe antigos...'
        [array]::Reverse($Servicos); $Servicos | % { Stop-Service $_ }
        $Exes | % { Copy-Item (Join-Path $Restaurar "exe\$_") (Join-Path $RathenaDir $_) -Force }
        [array]::Reverse($Servicos); $Servicos | % { Start-Service $_; Start-Sleep 5 }
    }
    Write-Host 'Pronto. Sem -TrocarExecutaveis no backup, reinicie o map-server para tirar a Sala VIP.'
    return
}

$bk = Join-Path 'C:\backups' ('vip-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
New-Item -ItemType Directory -Force $bk | Out-Null
foreach ($a in $Arquivos) {
    $d = Join-Path $bk (Split-Path $a); New-Item -ItemType Directory -Force $d | Out-Null
    Copy-Item (Join-Path $RathenaDir $a) $d
}
Write-Host "backup: $bk"

# 1) scripts da Sala VIP
if (-not (Test-Path "$ScriptsDir\vip_sistema.txt")) { throw "Nao achei os scripts em $ScriptsDir" }
$dst = Join-Path $RathenaDir 'npc\custom\ragnaverse-vip'
New-Item -ItemType Directory -Force $dst | Out-Null
Copy-Item "$ScriptsDir\*.txt" $dst -Force
$npcs = (Get-ChildItem $dst -Filter *.txt | Sort-Object Name | % { "npc: npc/custom/ragnaverse-vip/$($_.Name)" }) -join "`r`n"
Set-Bloco (Join-Path $RathenaDir 'npc\scripts_custom.conf') @"
// BEGIN ragnaverse-vip (gerado por ragnarok-vps/install-vip.ps1; nao edite aqui)
// Sistema VIP e Sala VIP (arquivos fora do repositorio: C:\ragnaverse\npcs\vip)
$npcs
// END ragnaverse-vip
"@ $null

# 2) tickets VIP (o pre-renovacao nao tem esses itens; o cliente sim)
function Ticket([int]$Id, [string]$Aegis, [string]$Nome, [int]$Minutos, [string]$Texto) {
@"
  - Id: $Id
    AegisName: $Aegis
    Name: "$Nome"
    Type: Usable
    Weight: 10
    Trade:
      NoDrop: true
      NoTrade: true
      NoSell: true
      NoCart: true
      NoGuildStorage: true
      NoMail: true
      NoAuction: true
    Script: |
      vip_time $Minutos;
      dispbottom "VIP ativado: +$Texto. Tempo total: " + callfunc("Time2Str", vip_status(VIP_STATUS_EXPIRE)) + ". Use @salavip.";
"@
}
$itens = @(
    '# BEGIN ragnaverse-vip (gerado por ragnarok-vps/install-vip.ps1; nao edite aqui)'
    (Ticket 23209 'Premium_Box_1d'  '[1Day] Premium Subscription Box'  1440  '1 dia')
    (Ticket 23213 'Premium_Box_5d7' '[7Day] Premium Subscription Box'  10080 '7 dias')
    (Ticket 23207 'Premium_Box'     '[30Day] Premium Subscription Box' 43200 '30 dias')
    '# END ragnaverse-vip'
) -join "`r`n"
Set-Bloco (Join-Path $RathenaDir 'db\import\item_db.yml') $itens '^(# BEGIN ragnaverse-ebg|Footer:)'

# 3) Loja de Cash
$cash = Join-Path $RathenaDir 'db\import\item_cash.yml'
$semBloco = (Get-Content $cash) -join "`n" -replace '(?s)# BEGIN ragnaverse-vip.*?# END ragnaverse-vip', ''
if ($semBloco -match '(?m)^Body:') { throw "$cash ja tem um Body fora do bloco ragnaverse-vip: junte a mao." }
Set-Bloco $cash (@(
    '# BEGIN ragnaverse-vip (gerado por ragnarok-vps/install-vip.ps1; nao edite aqui)'
    'Body:'
    '  - Tab: New'
    '    Items:'
    "      - Item: Premium_Box_1d`r`n        Price: $($Precos.Premium_Box_1d)"
    "      - Item: Premium_Box_5d7`r`n        Price: $($Precos.Premium_Box_5d7)"
    "      - Item: Premium_Box`r`n        Price: $($Precos.Premium_Box)"
    '# END ragnaverse-vip') -join "`r`n") $null
Write-Host 'Arquivos prontos (scripts, tickets e Loja de Cash).'

if (-not $TrocarExecutaveis) {
    Write-Host 'Os scripts e itens valem no proximo restart. Para trocar os .exe com VIP:  .\install-vip.ps1 -TrocarExecutaveis'
    return
}

# 4) troca dos executaveis (derruba os jogadores)
$core = Get-Content (Join-Path $BuildDir 'src\config\core.hpp') -Raw
if ($core -notmatch '(?m)^#define VIP_ENABLE') { throw "VIP_ENABLE nao esta ligado em ${BuildDir}: compile antes." }
New-Item -ItemType Directory -Force "$bk\exe" | Out-Null
$Exes | % { Copy-Item (Join-Path $RathenaDir $_) "$bk\exe" }
Write-Host 'Parando map, char e login...'
foreach ($s in 'RagnaVerse-RA-map', 'RagnaVerse-RA-char', 'RagnaVerse-RA-login') { Stop-Service $s }
$Exes | % { Copy-Item (Join-Path $BuildDir $_) (Join-Path $RathenaDir $_) -Force }
foreach ($s in $Servicos) { Start-Service $s; Start-Sleep 5 }
Get-Service $Servicos | Format-Table Name, Status -AutoSize
Write-Host "Pronto. Confira C:\rathena\logs\map-server.err.log. Para voltar: .\install-vip.ps1 -Restaurar $bk"
