<#
.SYNOPSIS
  Personagem REAL do jogo no site (campeoes da home e podio do Ranking de MVP), com o zrenderer. Com backup e -Restaurar.

.DESCRIPTION
  O site pede a imagem a API (includes/live.php), que roda o zrenderer so quando o visual de um campeao muda
  e guarda o PNG em C:\ragnaverse\data\sprites. Sem o zrenderer, o site mostra o desenho simples (nada quebra).
  Nao mexe no rAthena, no FluxCP nem no Caddy, e nao reinicia nenhum servico.

  -Diagnostico (padrao): SO LE. Confere o zrenderer, os arquivos extraidos do cliente, os GRFs do cliente,
     se o PHP pode rodar programas (proc_open) e se a pasta de dados aceita gravacao.
  -Instalar -Cliente <pasta>:
     1. Programas: usa -ZrendererZip / -ZextractorZip (zips baixados a mao de github.com/zhad3) ou tenta baixar
        a versao mais recente do GitHub oficial (zhad3/zrenderer e zhad3/zextractor). Mostra o SHA-256 do que baixou.
     2. Extrai do(s) GRF(s) do cliente SO o que o zrenderer usa para jogadores (sprites de corpo, cabelo, chapeus,
        capas, armas e escudos, paletas e tabelas .lub) para C:\ragnaverse\zrenderer\resources.
     3. Faz um desenho de teste (Aprendiz) e apaga as marcas de falha antigas do site.
     Se C:\ragnaverse\zrenderer ja existir, ele vai inteiro para C:\backups\zrenderer-<data> antes.
  -Restaurar <pasta do backup>: MOVE a pasta do backup de volta (nao copia: sao ~3,6 GB). Com -Remover (sem backup): apaga C:\ragnaverse\zrenderer
     e as imagens geradas; o site volta ao desenho simples.

  Programas de terceiros (licenca MIT) e arquivos do cliente ficam FORA do repositorio, como o eBG e o roBrowser.

  -Cliente precisa da pasta com os .grf: na VPS e C:\ragnaverse-client (data.grf/event.grf da iRO + fdata.grf/house.grf
  do servidor, ordem no DATA.INI).
  GRF 0x300 ("Event Horizon", o data.grf dos clientes oficiais novos): o zextractor NAO le (erro de zlib) e, com 4 GB de
  RAM, carregar um GRF de 4,6 GB fez o pagefile crescer ate lotar o disco (13/12/2026). Por isso esses GRFs ficam fora
  do zextractor e deles sai so a sombra e as paletas de CABELO, pelo extrair-grf.php (le aos poucos; precisa do PHP e
  do Grf.php do roBrowserLegacy-RemoteClient-PHP em C:\ragnaverse\grf-extrator\rc, fora do repositorio).
  Paletas de ROUPA da iRO nao entram: os sprites de corpo vem do fdata.grf e com elas o corpo sai magenta.
  Sem sombra (data\sprite\shadow.*) o site desenha sem ela; sem paletas, cabelo e roupa saem na cor padrao.
  Antes do backup confere o disco: precisa caber a pasta atual (vai para o backup) + a extracao nova + 1 GB
  (no minimo -EspacoMinimoGB, padrao 2). Se nao couber, para sem mudar nada.
  Este arquivo e UTF-8 COM BOM: sem o BOM o Windows PowerShell 5.1 nao entende os nomes coreanos e nem abre o script.

.EXAMPLE
  .\install-zrenderer.ps1                                          # diagnostico (nao muda nada)
  .\install-zrenderer.ps1 -Instalar -Cliente C:\ragnaverse-client
  .\install-zrenderer.ps1 -Instalar -Cliente C:\ragnaverse-client -ZrendererZip C:\Users\Administrator\Downloads\zrenderer-windows.zip -ZextractorZip C:\Users\Administrator\Downloads\zextractor-windows.zip
  .\install-zrenderer.ps1 -Restaurar C:\backups\zrenderer-20261213-120000
  .\install-zrenderer.ps1 -Remover
#>
[CmdletBinding()]
param(
    [switch]$Diagnostico,
    [switch]$Instalar,
    [string]$Restaurar,
    [switch]$Remover,
    [string]$Cliente       = 'C:\ragnaverse-client',
    [string]$Destino       = 'C:\ragnaverse\zrenderer',
    [string]$Extrator      = 'C:\ragnaverse\zextractor',
    [string]$DataDir       = 'C:\ragnaverse\data',
    [string]$Backups       = 'C:\backups',
    [string]$ZrendererZip  = '',
    [string]$ZextractorZip = '',
    [string]$Php           = '',
    [double]$EspacoMinimoGB = 2
)
$ErrorActionPreference = 'Stop'
$script:problemas = 0
function Ok([string]$m)    { Write-Host "  OK     $m" -ForegroundColor Green }
function Aviso([string]$m) { Write-Host "  AVISO  $m" -ForegroundColor Yellow }
function Falha([string]$m) { Write-Host "  FALTA  $m" -ForegroundColor Red; $script:problemas++ }
function Passo([string]$m) { Write-Host "`n== $m" -ForegroundColor Cyan }

$Res      = Join-Path $Destino 'resources'
$Sprites  = Join-Path $DataDir 'sprites'
$utf8     = New-Object System.Text.UTF8Encoding($false)

# So o que o zrenderer usa para JOGADORES (lista de zhad3/zrenderer RESOURCES.md, sem monstros, NPCs e homunculos).
# Os nomes coreanos precisam ir em UTF-8 sem BOM (o zextractor exige).
$Filtros = @(
    'data\sprite\인간족\*', 'data\sprite\도람족\*', 'data\sprite\방패\*', 'data\sprite\로브\*', 'data\sprite\악세사리\*',
    'data\palette\*', 'data\imf\*', 'data\sprite\shadow.*',
    'data\luafiles514\lua files\datainfo\accessoryid.*', 'data\luafiles514\lua files\datainfo\accname.*', 'data\luafiles514\lua files\datainfo\accname_f.*',
    'data\luafiles514\lua files\datainfo\spriterobeid.*', 'data\luafiles514\lua files\datainfo\spriterobename.*', 'data\luafiles514\lua files\datainfo\spriterobename_f.*',
    'data\luafiles514\lua files\datainfo\weapontable.*', 'data\luafiles514\lua files\datainfo\weapontable_f.*',
    'data\luafiles514\lua files\datainfo\jobidentity.*', 'data\luafiles514\lua files\datainfo\npcidentity.*',
    'data\luafiles514\lua files\datainfo\jobname.*', 'data\luafiles514\lua files\datainfo\jobname_f.*',
    'data\luafiles514\lua files\datainfo\shadowtable.*', 'data\luafiles514\lua files\datainfo\shadowtable_f.*',
    'data\luafiles514\lua files\skillinfoz\jobinheritlist.*',
    'data\luafiles514\lua files\spreditinfo\2dlayerdir_f.*', 'data\luafiles514\lua files\spreditinfo\biglayerdir_female.*', 'data\luafiles514\lua files\spreditinfo\biglayerdir_male.*',
    'data\luafiles514\lua files\spreditinfo\_new_2dlayerdir_f.*', 'data\luafiles514\lua files\spreditinfo\_new_biglayerdir_female.*', 'data\luafiles514\lua files\spreditinfo\_new_biglayerdir_male.*',
    'data\luafiles514\lua files\spreditinfo\_new_smalllayerdir_female.*', 'data\luafiles514\lua files\spreditinfo\_new_smalllayerdir_male.*',
    'data\luafiles514\lua files\spreditinfo\smalllayerdir_female.*', 'data\luafiles514\lua files\spreditinfo\smalllayerdir_male.*',
    'data\luafiles514\lua files\offsetitempos\offsetitempos_f.*', 'data\luafiles514\lua files\offsetitempos\offsetitempos.*'
)

function Achar-Exe([string]$Pasta, [string]$Nome) {
    if (-not (Test-Path $Pasta)) { return $null }
    $e = Get-ChildItem -Path $Pasta -Recurse -Filter "$Nome.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($e) { return $e.FullName } else { return $null }
}

# GRFs do cliente na ordem de prioridade do DATA.INI (0 = maior prioridade); sem DATA.INI, todos os .grf da pasta
function Grfs-Do-Cliente([string]$Pasta) {
    $ini = Get-ChildItem -Path $Pasta -Filter 'data.ini' -ErrorAction SilentlyContinue | Select-Object -First 1
    $lista = @()
    if ($ini) {
        foreach ($l in Get-Content $ini.FullName) {
            if ($l -match '^\s*(\d+)\s*=\s*(.+\.grf)\s*$') { $lista += [pscustomobject]@{ N = [int]$Matches[1]; Arq = $Matches[2].Trim() } }
        }
        $lista = $lista | Sort-Object N | ForEach-Object { Join-Path $Pasta $_.Arq } | Where-Object { Test-Path $_ }
    }
    if (-not $lista) { $lista = Get-ChildItem -Path $Pasta -Filter '*.grf' -ErrorAction SilentlyContinue | ForEach-Object FullName }
    return @($lista)
}

# Cabecalho do GRF: assinatura (15/16 bytes) ... versao no byte 42. O zextractor so le os antigos (ate 0x200 "Master of Magic").
function Grf-Info([string]$Arq) {
    $b = New-Object byte[] 46
    $f = [IO.File]::OpenRead($Arq)
    try { $n = $f.Read($b, 0, 46) } finally { $f.Close() }
    if ($n -lt 46) { return [pscustomobject]@{ Arq = $Arq; Assinatura = '?'; Versao = 0; Novo = $false } }
    $sig = [Text.Encoding]::ASCII.GetString($b, 0, 15).TrimEnd([char]0)
    if ($sig -like 'Event Horizon*') { $sig = 'Event Horizon' }   # depois do nome vem lixo, nao zeros
    $ver = [BitConverter]::ToUInt32($b, 42)
    return [pscustomobject]@{ Arq = $Arq; Assinatura = $sig; Versao = $ver; Novo = ($ver -ge 0x300 -or $sig -like 'Event Horizon*') }
}

# extrair-grf.php (do repo, ao lado deste script) + PHP + Grf.php do RemoteClient: tudo para ler GRFs 0x300
function Extrator-Php {
    $script = Join-Path $PSScriptRoot 'extrair-grf.php'
    $exe = if ($Php) { $Php } else { $c = Get-Command php -ErrorAction SilentlyContinue; if ($c) { $c.Source } elseif (Test-Path 'C:\tools\php86\php.exe') { 'C:\tools\php86\php.exe' } else { $null } }
    $rc = if ($env:RAGNAVERSE_GRF_RC) { $env:RAGNAVERSE_GRF_RC } else { 'C:\ragnaverse\grf-extrator\rc' }
    $temGrf = [bool](Get-ChildItem $rc -Recurse -Filter Grf.php -ErrorAction SilentlyContinue | Select-Object -First 1)
    return [pscustomobject]@{ Php = $exe; Script = $script; Rc = $rc; Pronto = ($exe -and (Test-Path $script) -and $temGrf) }
}

function Baixar-Release([string]$Repo, [string]$Pasta) {
    # versao mais recente publicada no GitHub oficial; procura um .zip para Windows
    $api = "https://api.github.com/repos/$Repo/releases/latest"
    try { $rel = Invoke-RestMethod -Uri $api -Headers @{ 'User-Agent' = 'ragnaverse-instalador' } -TimeoutSec 30 }
    catch { throw "Nao consegui consultar $api ($($_.Exception.Message)). Baixe o zip a mao em https://github.com/$Repo/releases e use -ZrendererZip/-ZextractorZip." }
    $asset = $rel.assets | Where-Object { $_.name -match '(?i)win' -and $_.name -match '(?i)\.zip$' } | Select-Object -First 1
    if (-not $asset) { throw "A versao $($rel.tag_name) de $Repo nao tem zip para Windows. Veja https://github.com/$Repo/releases (ou compile, README do projeto) e use -ZrendererZip/-ZextractorZip." }
    $zip = Join-Path $env:TEMP $asset.name
    Write-Host "  baixando $($asset.browser_download_url)"
    Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $zip -UseBasicParsing -TimeoutSec 300
    Write-Host "  SHA-256: $((Get-FileHash $zip -Algorithm SHA256).Hash)  ($Repo $($rel.tag_name))"
    return $zip
}

function Instalar-Zip([string]$Zip, [string]$Pasta, [string]$Nome) {
    if (-not (Test-Path $Zip)) { throw "Arquivo nao encontrado: $Zip" }
    New-Item -ItemType Directory -Force -Path $Pasta | Out-Null
    Expand-Archive -Path $Zip -DestinationPath $Pasta -Force
    $exe = Achar-Exe $Pasta $Nome
    if (-not $exe) { throw "O zip $Zip nao tem $Nome.exe." }
    Ok "$Nome em $exe"
    return $exe
}

# Apaga arquivos/pastas mesmo quando foram criados pelo PHP do site (servico como SYSTEM): nesses o grupo
# Administrators so tem leitura, e Remove-Item da "acesso negado". Nesse caso vira dono (takeown /A) e ganha controle
# total (icacls) SO nos itens que vai apagar. Pelo cmd /c: no PowerShell 5.1 redirecionar o stderr de programa com
# $ErrorActionPreference = 'Stop' vira erro mesmo quando da certo.
function Apagar-Forcado([string[]]$Caminhos) {
    foreach ($c in $Caminhos) {
        if (-not (Test-Path -LiteralPath $c)) { continue }
        try { Remove-Item -LiteralPath $c -Recurse -Force -ErrorAction Stop; continue } catch { }
        $itens = @(Get-Item -LiteralPath $c -Force) + @(Get-ChildItem -LiteralPath $c -Recurse -Force -ErrorAction SilentlyContinue)
        foreach ($i in $itens) {
            cmd /c "takeown /F `"$($i.FullName)`" /A >nul 2>&1"
            cmd /c "icacls `"$($i.FullName)`" /grant *S-1-5-32-544:F >nul 2>&1"
        }
        Remove-Item -LiteralPath $c -Recurse -Force
    }
}

# Imagens geradas pelo site (*.png), marcas de falha (*.falhou) e sobras de desenho (tmp-*)
function Apagar-Imagens([string[]]$Tipos = @('*.png', '*.falhou', 'tmp-*')) {
    if (-not (Test-Path $Sprites)) { return 0 }
    $alvos = @(foreach ($t in $Tipos) { Get-ChildItem -LiteralPath $Sprites -Filter $t -Force -ErrorAction SilentlyContinue | ForEach-Object FullName })
    Apagar-Forcado $alvos
    return $alvos.Count
}

function Teste-Desenho([string]$Exe) {
    $tmp = Join-Path $env:TEMP ('zrenderer-teste-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    New-Item -ItemType Directory -Force -Path $tmp | Out-Null
    try {
        $p = Start-Process -FilePath $Exe -WorkingDirectory (Split-Path $Exe) -NoNewWindow -Wait -PassThru `
            -ArgumentList (@("--resourcepath=`"$Res`"", "--outdir=`"$tmp`"", '--job=0', '--gender=male', '--head=1', '--action=0', '--frame=0', '--headdir=straight', '--canvas=80x110+40+100', '--outputFormat=png') + $(if (Test-Path (Join-Path $Res 'data\sprite\shadow.act')) { @() } else { @('--enableShadow=false') }))
        $png = Get-ChildItem $tmp -Recurse -Filter *.png -ErrorAction SilentlyContinue | Select-Object -First 1   # sai em <outdir>\<job>\
        if ($p.ExitCode -eq 0 -and $png) { Ok "desenho de teste gerado ($([math]::Round($png.Length / 1KB, 1)) KB)"; return $true }
        Falha "o zrenderer nao gerou o desenho de teste (codigo $($p.ExitCode)). Rode o comando a mao para ver a mensagem."
        return $false
    } finally { Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue }
}

function Diagnosticar {
    Passo 'Programas'
    $z = Achar-Exe $Destino 'zrenderer'
    if ($z) { Ok "zrenderer: $z" } else { Falha "zrenderer nao instalado em $Destino" }
    $esperado = Join-Path $Destino 'zrenderer.exe'
    if ($z -and $z -ne $esperado) { Aviso "o site procura $esperado. Mova o exe para la ou defina RAGNAVERSE_ZRENDERER no C:\ragnaverse-secrets.txt." }
    $x = Achar-Exe $Extrator 'zextractor'
    if ($x) { Ok "zextractor: $x" } else { Aviso "zextractor nao instalado (so precisa dele para extrair os arquivos do cliente)" }

    Passo 'Arquivos do cliente extraidos'
    if (-not (Test-Path (Join-Path $Res 'data\palette'))) { Aviso 'sem paletas (data\palette): cabelo e roupa saem na cor padrao' }
    if (-not (Test-Path (Join-Path $Res 'data\sprite\shadow.act'))) { Aviso 'sem sombra (data\sprite\shadow.*): o site desenha sem ela' }
    foreach ($d in 'data\sprite\인간족', 'data\luafiles514\lua files\datainfo') {
        $c = Join-Path $Res $d
        if (Test-Path $c) { Ok "$d ($((Get-ChildItem $c -Recurse -File -ErrorAction SilentlyContinue | Measure-Object).Count) arquivos)" } else { Falha "falta $c" }
    }
    Passo 'Cliente do jogo'
    $g = Grfs-Do-Cliente $Cliente
    if ($g) {
        foreach ($a in $g) {
            $i = Grf-Info $a
            $quem = if ($i.Novo) { 'extrair-grf.php (so sombra e paletas de cabelo)' } else { 'zextractor' }
            Ok ("{0}: {1} 0x{2:X} -> {3}" -f (Split-Path $a -Leaf), $i.Assinatura, $i.Versao, $quem)
        }
        if (@($g | Where-Object { (Grf-Info $_).Novo }).Count) {
            $x = Extrator-Php
            if ($x.Pronto) { Ok "extrair-grf.php pronto (PHP $($x.Php))" } else { Aviso "para GRF 0x300 falta o PHP, o extrair-grf.php ou o Grf.php do RemoteClient em $($x.Rc): sem eles a instalacao pula esses GRFs" }
        }
    } else { Aviso "nenhum .grf em $Cliente (use -Cliente <pasta do cliente>)" }
    Ok ('disco: {0:N1} GB livres' -f ((Get-PSDrive ($Destino.Substring(0, 1))).Free / 1GB))

    Passo 'PHP e pasta de dados'
    $php = Get-Command php -ErrorAction SilentlyContinue
    if ($php) {
        $df = & $php.Source -r "echo ini_get('disable_functions');"
        if ($df -match 'proc_open|proc_get_status') { Falha "o PHP desativou proc_open (disable_functions = $df). O site nao consegue rodar o zrenderer." } else { Ok 'PHP pode rodar programas (proc_open)' }
    } else { Aviso 'php.exe fora do PATH: nao deu para conferir proc_open' }
    if (Test-Path $DataDir) { Ok "pasta de dados: $DataDir" } else { Falha "falta $DataDir (a API cria sozinha no primeiro acesso)" }
    if (Test-Path $Sprites) {
        $n = (Get-ChildItem $Sprites -Filter *.png -ErrorAction SilentlyContinue | Measure-Object).Count
        $f = (Get-ChildItem $Sprites -Filter *.falhou -ErrorAction SilentlyContinue | Measure-Object).Count
        Ok "imagens geradas: $n; falhas marcadas: $f"
    }
    if ($z -and (Test-Path (Join-Path $Res 'data'))) { Passo 'Teste'; [void](Teste-Desenho $z) }

    Write-Host ''
    if ($script:problemas -eq 0) { Write-Host 'Tudo certo.' -ForegroundColor Green } else { Write-Host "$($script:problemas) problema(s). Instale com: .\install-zrenderer.ps1 -Instalar -Cliente <pasta do cliente>" -ForegroundColor Yellow }
}

# ---------------------------------------------------------------------------
if ($Restaurar) {
    if (-not (Test-Path $Restaurar)) { throw "Backup nao encontrado: $Restaurar" }
    if (Test-Path $Destino) { Apagar-Forcado $Destino }
    Move-Item $Restaurar $Destino   # mover (mesmo disco) nao ocupa espaco; copiar 3,6 GB ja lotou o disco
    [void](Apagar-Imagens)
    Ok "zrenderer voltou do backup $Restaurar (imagens antigas apagadas; o site gera de novo)"
    return
}
if ($Remover) {
    if (Test-Path $Destino) { Apagar-Forcado $Destino; Ok "apagado $Destino" }
    if (Test-Path $Sprites) { Apagar-Forcado $Sprites; Ok "apagado $Sprites (a API recria a pasta vazia no proximo acesso)" }
    Ok 'o site volta ao desenho simples'
    return
}
if (-not $Instalar) { Diagnosticar; return }

# ---------------------------- Instalar --------------------------------------
$todos = Grfs-Do-Cliente $Cliente
if (-not $todos) { throw "Nenhum .grf encontrado em $Cliente. Use -Cliente <pasta do cliente do jogo>." }
# Separa ANTES de mexer em qualquer coisa: GRF 0x300 derruba o zextractor (e lota o disco pelo pagefile)
$infos = @($todos | ForEach-Object { Grf-Info $_ })
$grfs  = @($infos | Where-Object { -not $_.Novo } | ForEach-Object Arq)
$novos = @($infos | Where-Object { $_.Novo } | ForEach-Object Arq)
if (-not $grfs) { throw "Todos os GRFs de $Cliente sao 0x300, que o zextractor nao le. Os sprites de corpo precisam de um GRF 0x200 ou mais antigo (ex. o fdata.grf). Nada mudou." }
$xphp = Extrator-Php
if ($novos) {
    if ($xphp.Pronto) { Ok ("GRF 0x300 fora do zextractor (deles sai so sombra e cabelo): " + (($novos | ForEach-Object { Split-Path $_ -Leaf }) -join ', ')) }
    else { Aviso ("GRF 0x300 ignorados (falta PHP/extrair-grf.php/Grf.php em $($xphp.Rc)): " + (($novos | ForEach-Object { Split-Path $_ -Leaf }) -join ', ')) }
}
# a pasta atual fica inteira no backup E a extracao nova ocupa mais ou menos o mesmo: precisa caber as duas
$livre = (Get-PSDrive ($Destino.Substring(0, 1))).Free / 1GB
$atual = if (Test-Path $Destino) { (Get-ChildItem $Destino -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum / 1GB } else { 0 }
$preciso = [math]::Max($EspacoMinimoGB, $atual + 1)
if ($livre -lt $preciso) { throw ("So {0:N1} GB livres; precisa de {1:N1} GB (a pasta atual de {2:N1} GB vai para o backup e a nova ocupa o mesmo, + 1 GB de folga). Libere espaco (ex. backups antigos do zrenderer em $Backups): nada mudou." -f $livre, $preciso, $atual) }

Passo 'Backup'
if (Test-Path $Destino) {
    New-Item -ItemType Directory -Force -Path $Backups | Out-Null
    $bk = Join-Path $Backups ('zrenderer-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
    Move-Item $Destino $bk
    Ok "pasta antiga guardada em $bk (para voltar: -Restaurar $bk)"
} else { Ok 'nada para guardar (primeira instalacao)' }

Passo 'Programas'
if (-not $ZrendererZip)  { $ZrendererZip  = Baixar-Release 'zhad3/zrenderer'  $Destino }
$zexe = Instalar-Zip $ZrendererZip $Destino 'zrenderer'
$esperado = Join-Path $Destino 'zrenderer.exe'
if ($zexe -ne $esperado) {
    # o site procura C:\ragnaverse\zrenderer\zrenderer.exe: traz o conteudo da subpasta do zip para a raiz
    Get-ChildItem (Split-Path $zexe) | Move-Item -Destination $Destino -Force
    $zexe = $esperado
}
$xexe = Achar-Exe $Extrator 'zextractor'
if (-not $xexe) {
    if (-not $ZextractorZip) { $ZextractorZip = Baixar-Release 'zhad3/zextractor' $Extrator }
    $xexe = Instalar-Zip $ZextractorZip $Extrator 'zextractor'
}

Passo "Extraindo do cliente ($($grfs -join ', '))"
New-Item -ItemType Directory -Force -Path $Res | Out-Null
$filtrosArq = Join-Path $Extrator 'filtros-ragnaverse.txt'
[System.IO.File]::WriteAllText($filtrosArq, ($Filtros -join "`n") + "`n", $utf8)
$p = Start-Process -FilePath $xexe -WorkingDirectory (Split-Path $xexe) -NoNewWindow -Wait -PassThru `
    -ArgumentList @("--grf=`"$($grfs -join ',')`"", "--outdir=`"$Res`"", "--filtersfile=`"$filtrosArq`"")
if ($p.ExitCode -ne 0) { throw "O zextractor terminou com erro ($($p.ExitCode)). Nada mudou no site; para voltar: -Restaurar." }
$n = (Get-ChildItem $Res -Recurse -File | Measure-Object).Count
Ok "$n arquivos extraidos para $Res"
if ($novos -and $xphp.Pronto) {
    # so acrescenta o que faltou (os GRFs do servidor ja tiveram prioridade); paleta de ROUPA nao: o corpo sairia magenta
    $man = Join-Path $Destino 'extrair-grf-manifesto.txt'
    foreach ($g in $novos) {
        Write-Host "  $(Split-Path $g -Leaf): sombra e paletas de cabelo"
        & $xphp.Php $xphp.Script $g $Res $man 'data\sprite\shadow.' 'data\palette\머리\'
        if ($LASTEXITCODE -ne 0) { Aviso "extrair-grf.php terminou com codigo $LASTEXITCODE em $(Split-Path $g -Leaf) (o resto da instalacao segue)" }
    }
}
if (-not (Test-Path (Join-Path $Res 'data\sprite\shadow.act'))) { Aviso 'o cliente nao tem a sombra (data\sprite\shadow.*): o site desenha sem ela' }
if (-not (Test-Path (Join-Path $Res 'data\palette'))) { Aviso 'o cliente nao tem paletas (data\palette): cabelo e roupa saem na cor padrao' }

Passo 'Teste'
if (Teste-Desenho $zexe) {
    [void](Apagar-Imagens @('*.falhou'))
    Ok 'pronto: em ate 1 minuto os campeoes da home aparecem como no jogo (Ctrl+F5 para ver logo)'
}
Write-Host "`nNada foi reiniciado. Para conferir depois: .\install-zrenderer.ps1"
