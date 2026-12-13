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
  -Restaurar <pasta do backup>: volta a pasta do backup. Com -Remover (sem backup): apaga C:\ragnaverse\zrenderer
     e as imagens geradas; o site volta ao desenho simples.

  Programas de terceiros (licenca MIT) e arquivos do cliente ficam FORA do repositorio, como o eBG e o roBrowser.

  -Cliente precisa da pasta com os .grf: na VPS e C:\Users\Administrator\Desktop\iori (o padrao).
  NAO use -Cliente C:\ragnaverse-client: desde 13/12/2026 la esta o data.grf da iRO (formato 0x300, "Event Horizon"),
  que o zextractor nao le (da erro de zlib e, com 4 GB de RAM, faz o pagefile crescer ate lotar o disco).
  Por seguranca, o script pula qualquer GRF 0x300 ou mais novo e avisa. Sombra e paletas de cabelo da iRO foram
  postas a mao em resources (manifesto em C:\backups\zrenderer-paletas-20261213-170248.txt): -Instalar manda a
  pasta inteira para o backup, entao elas somem ate um -Restaurar. Para tirar mais arquivos do data.grf da iRO, use
  C:\ragnaverse\grf-extrator\extrair-grf.php (le aos poucos).
  Sem sombra (data\sprite\shadow.*) o site desenha sem ela; sem paletas, cabelo e roupa saem na cor padrao.
  Este arquivo e UTF-8 COM BOM: sem o BOM o Windows PowerShell 5.1 nao entende os nomes coreanos e nem abre o script.

.EXAMPLE
  .\install-zrenderer.ps1                                          # diagnostico (nao muda nada)
  .\install-zrenderer.ps1 -Instalar -Cliente C:\Users\Administrator\Desktop\iori
  .\install-zrenderer.ps1 -Instalar -Cliente C:\Users\Administrator\Desktop\iori -ZrendererZip C:\Users\Administrator\Downloads\zrenderer-windows.zip -ZextractorZip C:\Users\Administrator\Downloads\zextractor-windows.zip
  .\install-zrenderer.ps1 -Restaurar C:\backups\zrenderer-20261213-120000
  .\install-zrenderer.ps1 -Remover
#>
[CmdletBinding()]
param(
    [switch]$Diagnostico,
    [switch]$Instalar,
    [string]$Restaurar,
    [switch]$Remover,
    [string]$Cliente       = 'C:\Users\Administrator\Desktop\iori',
    [string]$Destino       = 'C:\ragnaverse\zrenderer',
    [string]$Extrator      = 'C:\ragnaverse\zextractor',
    [string]$DataDir       = 'C:\ragnaverse\data',
    [string]$Backups       = 'C:\backups',
    [string]$ZrendererZip  = '',
    [string]$ZextractorZip = ''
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
    # o zextractor so le GRF 0x200 e 0x103; o 0x300 (data.grf da iRO, "Event Horizon") estoura a memoria: fica de fora
    $ok = @()
    foreach ($g in $lista) {
        $v = Versao-Grf $g
        if ($v -ge 0x300) { Aviso ("{0} e GRF 0x{1:X} (o zextractor nao le): ficou de fora" -f (Split-Path $g -Leaf), $v) }
        else { $ok += $g }
    }
    return @($ok)
}

# versao do GRF: numero de 4 bytes na posicao 42 do cabecalho (0x200, 0x103, 0x300...); 0 se nao der para ler
function Versao-Grf([string]$Arq) {
    try {
        $fs = [System.IO.File]::OpenRead($Arq)
        try {
            $b = New-Object byte[] 46
            if ($fs.Read($b, 0, 46) -lt 46) { return 0 }
            return [BitConverter]::ToUInt32($b, 42)
        } finally { $fs.Dispose() }
    } catch { return 0 }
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
    if ($g) { Ok ("GRFs: " + ($g -join ', ')) } else { Aviso "nenhum .grf em $Cliente (use -Cliente <pasta do cliente>)" }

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
    # o backup e copiado (continua guardado); antes, confere se cabe no disco
    $tam   = (Get-ChildItem $Restaurar -Recurse -File | Measure-Object Length -Sum).Sum
    $livre = (Get-PSDrive (Split-Path $Destino -Qualifier).TrimEnd(':')).Free
    if ($tam -gt ($livre - 1GB)) { throw ("Pouco disco: o backup tem {0:N1} GB e sobram {1:N1} GB. Libere espaco ou devolva com Move-Item." -f ($tam / 1GB), ($livre / 1GB)) }
    if (Test-Path $Destino) { Remove-Item $Destino -Recurse -Force }
    Copy-Item $Restaurar $Destino -Recurse
    Get-ChildItem $Sprites -Include *.png, *.falhou -Recurse -ErrorAction SilentlyContinue | Remove-Item -Force
    Ok "zrenderer voltou do backup $Restaurar (imagens antigas apagadas; o site gera de novo)"
    return
}
if ($Remover) {
    if (Test-Path $Destino) { Remove-Item $Destino -Recurse -Force; Ok "apagado $Destino" }
    if (Test-Path $Sprites) { Remove-Item $Sprites -Recurse -Force; Ok "apagado $Sprites" }
    Ok 'o site volta ao desenho simples'
    return
}
if (-not $Instalar) { Diagnosticar; return }

# ---------------------------- Instalar --------------------------------------
$grfs = Grfs-Do-Cliente $Cliente
if (-not $grfs) { throw "Nenhum .grf encontrado em $Cliente. Use -Cliente <pasta do cliente do jogo>." }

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
if (-not (Test-Path (Join-Path $Res 'data\sprite\shadow.act'))) { Aviso 'o cliente nao tem a sombra (data\sprite\shadow.*): o site desenha sem ela' }
if (-not (Test-Path (Join-Path $Res 'data\palette'))) { Aviso 'o cliente nao tem paletas (data\palette): cabelo e roupa saem na cor padrao' }

Passo 'Teste'
if (Teste-Desenho $zexe) {
    if (Test-Path $Sprites) { Get-ChildItem $Sprites -Filter *.falhou -ErrorAction SilentlyContinue | Remove-Item -Force }
    Ok 'pronto: em ate 1 minuto os campeoes da home aparecem como no jogo (Ctrl+F5 para ver logo)'
}
Write-Host "`nNada foi reiniciado. Para conferir depois: .\install-zrenderer.ps1"
