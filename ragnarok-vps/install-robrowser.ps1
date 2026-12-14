<#
.SYNOPSIS
  TESTE do jogo no navegador (roBrowserLegacy + wsProxy) em https://<dominio>/jogar/, com senha. Com backup e -Restaurar.

.DESCRIPTION
  So para o dono e o socio testarem. Nao mexe no rAthena nem reinicia o jogo. Guia: docs/jogar-no-navegador.md

  -Diagnostico (padrao): SO LE. Confere Node 22+, npm, PHP (zlib/mbstring/gd), Caddy, portas do jogo em
     127.0.0.1, PACKETVER, ofuscacao de pacotes do rAthena (o roBrowser nao suporta) e os GRFs do cliente.
  -Instalar -Cliente <pasta>: baixa o roBrowserLegacy e o RemoteClient-PHP nas versoes fixadas abaixo
     (GitHub oficial do projeto), compila o roBrowser (npm), instala o wsproxy (npm) como servico NSSM
     "RagnaVerse-WSProxy" em 127.0.0.1:5999 liberado SO para as 3 portas do jogo, liga os GRFs do cliente
     (hard link, nao ocupa espaco) e acrescenta /jogar/ ao Caddyfile com senha (basic_auth). Valida o
     Caddyfile antes de recarregar; se algo falhar, volta o Caddyfile do backup.
  -Restaurar <pasta do backup>: remove o servico, volta o Caddyfile e recarrega o Caddy.
     Com -ApagarArquivos tambem apaga C:\ragnaverse\robrowser.

  O codigo de terceiros fica FORA do repositorio (C:\ragnaverse\robrowser), como o eBG e os eventos.
  Licencas: roBrowserLegacy GPL-3.0, wsProxy GPL-2.0.

.EXAMPLE
  .\install-robrowser.ps1                                        # diagnostico (nao muda nada)
  .\install-robrowser.ps1 -Instalar -Cliente C:\ragnaverse-client  # pede a senha da pagina /jogar/
  .\install-robrowser.ps1 -Restaurar C:\backups\robrowser-20261209-210000
#>
[CmdletBinding()]
param(
    [switch]$Diagnostico,
    [switch]$Instalar,
    [string]$Restaurar,
    [switch]$ApagarArquivos,
    [string]$Cliente     = 'C:\ragnaverse-client',
    [string]$Dominio     = 'achadosdoethan.com.br',
    [string]$Caddyfile   = 'C:\ragnaverse\Caddyfile',
    [string]$RathenaDir  = 'C:\rathena',
    [string]$BuildDir    = 'C:\rathena-ebg',
    [string]$Destino     = 'C:\ragnaverse\robrowser',
    [string]$Usuario     = 'ragnaverse',
    [int]$LangType       = -1,      # -1 = ler do clientinfo.xml do cliente (senao 1)
    [int]$PortaProxy     = 5999
)
$ErrorActionPreference = 'Stop'

# Versoes fixadas (commit do GitHub conferido em 09/12/2026). Para atualizar: troque o SHA e rode de novo.
$RoBrowser   = @{ Repo = 'MrAntares/roBrowserLegacy';             Sha = '9f3a022d4b77db4926da51e2a4824dc0168ea86b' }
$RemoteCli   = @{ Repo = 'MrAntares/roBrowserLegacy-RemoteClient-PHP'; Sha = '65790a24a11b2a56274191c01e9012f57cff287b' }
$WsProxyVer  = 'wsproxy@1.2.32'
$Servico     = 'RagnaVerse-WSProxy'
$PortasJogo  = 6900, 6121, 5121
$Marca       = 'ragnaverse-robrowser'
# linha que abre o bloco do site: comeca com o dominio (aceita "https://", varios enderecos na mesma linha)
$script:ReBloco = '^\s*([^{#]*,\s*)?(https?://)?' + [regex]::Escape($Dominio) + '(:\d+)?\s*(,[^{]*)?\{\s*$'

$script:problemas = 0
function Ok([string]$m)    { Write-Host "  OK     $m" -ForegroundColor Green }
function Aviso([string]$m) { Write-Host "  AVISO  $m" -ForegroundColor Yellow }
function Falha([string]$m) { Write-Host "  FALTA  $m" -ForegroundColor Red; $script:problemas++ }

function Achar-Exe([string]$Nome, [string]$ServicoNssm) {
    $c = Get-Command $Nome -ErrorAction SilentlyContinue
    if ($c) { return $c.Source }
    if ($ServicoNssm -and (Get-Command nssm -ErrorAction SilentlyContinue)) {
        $app = (& nssm get $ServicoNssm Application 2>$null | Out-String).Trim() -replace "`0", ''
        if ($app -and (Test-Path $app)) {
            $p = Join-Path (Split-Path $app) $Nome
            if (Test-Path $p) { return $p }
            if ((Split-Path $app -Leaf) -ieq $Nome) { return $app }
        }
    }
    return $null
}

function Ler-PacketVer {
    foreach ($dir in $BuildDir, $RathenaDir) {
        foreach ($f in 'src\custom\defines_pre.hpp', 'src\config\packets.hpp', 'src\common\mmo.hpp') {
            $p = Join-Path $dir $f
            if (Test-Path $p) {
                $m = Select-String -Path $p -Pattern '^\s*#define\s+PACKETVER\s+(\d{8})' | Select-Object -First 1
                if ($m) { return [pscustomobject]@{ Valor = [int]$m.Matches[0].Groups[1].Value; Onde = $p } }
            }
        }
    }
    return $null
}

function Ler-Ofuscacao {
    foreach ($dir in $BuildDir, $RathenaDir) {
        $p = Join-Path $dir 'src\config\packets.hpp'
        if (Test-Path $p) {
            # padrao do rAthena: LIGADA para PACKETVER >= 20110817. Desliga comentando a linha ou com #undef no defines_post.hpp
            $ligada = Select-String -Path $p -Pattern '^\s*#define\s+PACKET_OBFUSCATION\s*$' | Select-Object -First 1
            $post = Join-Path $dir 'src\custom\defines_post.hpp'
            if ($ligada -and (Test-Path $post) -and (Select-String -Path $post -Pattern '^\s*#undef\s+PACKET_OBFUSCATION\b' -Quiet)) { $ligada = $null; $p = $post }
            # Ligada no codigo mas com as 3 chaves zeradas = sem efeito: o XOR de cada pacote e sempre com 0
            # (clif.cpp: cryptKey = k0*k1+k2 = 0). O map-server mostra as chaves ao subir (achado em 14/12/2026).
            $zeradas = $false
            if ($ligada) {
                $log = Get-ChildItem -Path $RathenaDir -Recurse -Filter 'map-server.out*.log' -File -ErrorAction SilentlyContinue |
                    Sort-Object LastWriteTime -Descending | Select-Object -First 1
                if ($log) {
                    $linha = Select-String -Path $log.FullName -Pattern 'Packet Obfuscation: .*Keys:' | Select-Object -Last 1
                    if ($linha -and $linha.Line -match 'Keys:\D*0x0+,\s*0x0+,\s*0x0+\b') { $zeradas = $true; $p = $log.FullName }
                }
            }
            return [pscustomobject]@{ Ligada = [bool]$ligada; ChavesZeradas = $zeradas; Onde = $p }
        }
    }
    return $null
}

function Versao-Grf([string]$Arquivo) {
    # cabecalho GRF: "Master of Magic" (15) + chave (15) + offset (4) + seed (4) + nfiles (4) + versao (4) = byte 42
    $fs = [IO.File]::OpenRead($Arquivo)
    try {
        $b = New-Object byte[] 46; [void]$fs.Read($b, 0, 46)
        $assin = [Text.Encoding]::ASCII.GetString($b, 0, 15)
        # "Event Horizon" (data.grf do iRO): mesmo cabecalho; o Grf.php do remote client aceita (SIG_EH3).
        # Testado em 14/12/2026: 0x300, 320 mil arquivos, .spr/.act/.bmp extraidos certos.
        if ($assin -ne 'Master of Magic' -and -not $assin.StartsWith('Event Horizon')) { return $null }
        return '0x{0:X}' -f [BitConverter]::ToUInt32($b, 42)
    } finally { $fs.Dispose() }
}

function Ler-DataIni {
    # GRFs na ordem do DATA.INI (1 = maior prioridade). Devolve os que existem e os que faltam.
    $ini = Get-ChildItem -Path $Cliente -Filter 'data.ini' -File -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $ini) { return $null }
    $itens = foreach ($l in Get-Content $ini.FullName) { if ($l -match '^\s*(\d+)\s*=\s*(\S.*?)\s*$') { [pscustomobject]@{ N = [int]$Matches[1]; Nome = $Matches[2] } } }
    $itens = @($itens | Sort-Object N)
    return [pscustomobject]@{
        Existem = @($itens | Where-Object { Test-Path (Join-Path $Cliente $_.Nome) } | ForEach-Object Nome)
        Faltam  = @($itens | Where-Object { -not (Test-Path (Join-Path $Cliente $_.Nome)) } | ForEach-Object Nome)
    }
}

function Achar-Grfs {
    # so os GRFs que o cliente usa: os do DATA.INI (na ordem dele); sem DATA.INI, todos os *.grf da pasta
    if (-not (Test-Path $Cliente)) { return @() }
    $di = Ler-DataIni
    if ($di) { return @($di.Existem | ForEach-Object { Get-Item (Join-Path $Cliente $_) }) }
    return @(Get-ChildItem -Path $Cliente -Filter *.grf -File -ErrorAction SilentlyContinue)
}

function Ler-LangType {
    if ($LangType -ge 0) { return $LangType }
    $ci = Get-ChildItem -Path $Cliente -Recurse -Filter clientinfo.xml -File -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($ci) { $m = Select-String -Path $ci.FullName -Pattern '<langtype>\s*(\d+)\s*</langtype>' | Select-Object -First 1; if ($m) { return [int]$m.Matches[0].Groups[1].Value } }
    return 1
}

# ------------------------------------------------------------------ diagnostico
function Conferir-Senha {
    # Pede /jogar/ e /jogar/Online.js SEM senha. Tem que vir 401 e (quase) sem conteudo.
    # Um 401 com o arquivo inteiro junto = a senha nao protege nada (ex.: um handle_errors do
    # Caddyfile que serve arquivos para qualquer erro, 401 incluido). Devolve a lista de problemas.
    $ruins = @()
    foreach ($u in "https://$Dominio/jogar/", "https://$Dominio/jogar/Online.js") {
        $r = (& curl.exe -s -o NUL -w '%{http_code} %{size_download}' $u 2>$null | Out-String).Trim().Split(' ')
        if ($r.Count -lt 2) { $ruins += "$u nao respondeu"; continue }
        $cod = [int]$r[0]; $tam = [long]$r[1]
        if ($cod -ne 401) { $ruins += "$u respondeu $cod sem senha (esperado 401)" }
        elseif ($tam -gt 1024) { $ruins += "$u respondeu 401 mas mandou $tam bytes junto (vazamento: veja o handle_errors do Caddyfile, ver o guia)" }
    }
    return ,$ruins
}

function Rodar-Diagnostico {
    Write-Host "`n== Diagnostico do teste do roBrowser (nao muda nada) ==" -ForegroundColor Cyan

    Write-Host "`n[programas]"
    $node = Achar-Exe 'node.exe'
    if ($node) {
        $v = (& $node -v).Trim(); $maior = [int]($v.TrimStart('v').Split('.')[0])
        if ($maior -ge 22) { Ok "Node $v ($node)" } else { Falha "Node ${v}: o roBrowser pede Node 22 ou mais novo (nodejs.org, versao LTS)" }
    } else { Falha 'Node.js nao instalado: baixe o instalador LTS (22 ou mais novo) em https://nodejs.org e rode de novo' }
    if (Achar-Exe 'npm.cmd') { Ok 'npm' } else { Falha 'npm (vem junto com o Node.js)' }
    if (Get-Command nssm -ErrorAction SilentlyContinue) { Ok 'nssm' } else { Falha 'nssm (o mesmo usado nos outros servicos RagnaVerse-*)' }

    $php = Achar-Exe 'php.exe' 'RagnaVerse-PHP'
    if ($php) {
        $mods = (& $php -m) -join ' '
        foreach ($e in 'zlib', 'mbstring') { if ($mods -match "(?i)\b$e\b") { Ok "PHP: $e" } else { Falha "PHP: extensao $e desligada (php.ini: extension=$e)" } }
        if ($mods -match '(?i)\bgd\b') { Ok 'PHP: gd' } else { Aviso 'PHP: gd desligada (recomendada: converte BMP em PNG)' }
        $bits = (& $php -r 'echo PHP_INT_SIZE * 8;' | Out-String).Trim()
        $grande = @(Achar-Grfs | Where-Object { $_.Length -gt 2GB })
        if ($bits -eq '64') { Ok 'PHP 64 bits' }
        elseif ($grande.Count) { Falha "PHP $bits bits: $($grande[0].Name) tem mais de 2 GB e so abre com PHP 64 bits" }
        else { Aviso "PHP $bits bits (64 bits e o recomendado)" }
    } else { Falha 'php.exe nao achado (nem pelo servico RagnaVerse-PHP)' }

    $caddy = Achar-Exe 'caddy.exe' 'RagnaVerse-Caddy'
    if ($caddy) { Ok "Caddy ($caddy)" } else { Falha 'caddy.exe nao achado (nem pelo servico RagnaVerse-Caddy)' }
    if (Test-Path $Caddyfile) {
        Ok "Caddyfile: $Caddyfile"
        $n = @(Get-Content $Caddyfile | Where-Object { $_ -match $script:ReBloco }).Count
        if ($n -eq 1) { Ok "bloco do site $Dominio achado" } else { Falha "nao achei exatamente 1 linha de abertura do bloco '$Dominio ... {' (achei $n). Coloque o import a mao (ver o guia)." }
        if (Select-String -Path $Caddyfile -SimpleMatch $Marca -Quiet) {
            Aviso 'o Caddyfile ja tem o bloco do roBrowser (instalacao anterior)'
            $vaz = Conferir-Senha
            if ($vaz.Count) { foreach ($v in $vaz) { Aviso "senha do /jogar/ NAO protege: $v" } } else { Ok '/jogar/ sem senha: 401 sem conteudo' }
        }
        if (Select-String -Path $Caddyfile -Pattern '^\s{0,8}(try_files|rewrite)\b' -Quiet) { Aviso 'o Caddyfile tem try_files/rewrite: se estiver solto no bloco do site (fora de handle), pode desviar /jogar/. Se /jogar/ abrir a home, ver o guia.' }
    } else { Falha "Caddyfile nao existe em $Caddyfile" }

    Write-Host "`n[jogo]"
    foreach ($p in $PortasJogo) {
        $t = New-Object Net.Sockets.TcpClient
        try { $t.Connect('127.0.0.1', $p); Ok "porta $p responde em 127.0.0.1" } catch { Falha "porta $p nao responde em 127.0.0.1 (o jogo esta ligado? bind_ip?)" } finally { $t.Dispose() }
    }
    $t = New-Object Net.Sockets.TcpClient
    try { $t.Connect('127.0.0.1', $PortaProxy); if (-not (Get-Service $Servico -ErrorAction SilentlyContinue)) { Falha "porta $PortaProxy ja esta em uso por outro programa" } else { Ok "porta $PortaProxy (servico $Servico ja instalado)" } } catch { Ok "porta $PortaProxy livre para o wsproxy" } finally { $t.Dispose() }

    $pv = Ler-PacketVer
    if ($pv) {
        if ($pv.Valor -ge 20150000) { Aviso "PACKETVER $($pv.Valor) ($($pv.Onde)). O roBrowser funciona melhor com clientes antes de 2015: espere telas ou sistemas faltando." } else { Ok "PACKETVER $($pv.Valor)" }
    } else { Falha "nao achei '#define PACKETVER' em $BuildDir nem em $RathenaDir" }
    $ob = Ler-Ofuscacao
    if ($ob -and $ob.Ligada -and $ob.ChavesZeradas) { Ok "ofuscacao de pacotes ligada no codigo, mas com as 3 chaves zeradas ($($ob.Onde)): sem efeito, nao precisa recompilar" }
    elseif ($ob -and $ob.Ligada) { Falha "ofuscacao de pacotes LIGADA ($($ob.Onde)). O roBrowser nao suporta: o login vai falhar com 'pacote invalido'. Desligar exige recompilar e reiniciar o jogo (decisao do dono, ver o guia)." }
    elseif ($ob) { Ok 'ofuscacao de pacotes desligada' } else { Aviso 'nao achei src\config\packets.hpp para conferir a ofuscacao de pacotes' }

    Write-Host "`n[cliente: $Cliente]"
    $grfs = Achar-Grfs
    if ($grfs.Count -eq 0) { Falha "nenhum .grf em $Cliente (use -Cliente <pasta do cliente com data.grf>)" }
    foreach ($g in $grfs) {
        $v = Versao-Grf $g.FullName
        if ($v -in '0x200', '0x300') { Ok ("{0} ({1}, {2:N0} MB)" -f $g.Name, $v, ($g.Length / 1MB)) }
        elseif ($v) { Falha "$($g.Name): versao $v; o remote client so le 0x200/0x300 (refazer com GRF Builder > Repack)" }
        else { Falha "$($g.Name): nao parece um GRF" }
    }
    if ($grfs.Count -gt 0) {
        $di = Ler-DataIni
        if ($di) {
            Ok "DATA.INI: $($di.Existem.Count) GRF(s) em uso"
            if ($di.Faltam.Count) { Aviso "DATA.INI cita GRFs que nao existem na pasta (o cliente ignora; o instalador tira da lista): $($di.Faltam -join ', ')" }
        } else { Aviso 'sem DATA.INI: o instalador cria um com os GRFs achados' }
        $total = ($grfs | Measure-Object Length -Sum).Sum
        Ok ("total dos GRFs: {0:N1} GB (o jogador so baixa o que for vendo, mas o 1o acesso e pesado)" -f ($total / 1GB))
        Ok "langtype: $(Ler-LangType)"
    }

    Write-Host ''
    if ($script:problemas -eq 0) { Write-Host 'Tudo pronto para: .\install-robrowser.ps1 -Instalar' -ForegroundColor Green }
    else { Write-Host "$($script:problemas) item(ns) FALTA. Resolva antes de -Instalar (guia: docs/jogar-no-navegador.md)." -ForegroundColor Red }
    return $script:problemas
}

# ------------------------------------------------------------------ restaurar
if ($Restaurar) {
    if (-not (Test-Path $Restaurar)) { throw "Backup nao existe: $Restaurar" }
    if (Get-Service $Servico -ErrorAction SilentlyContinue) {
        & nssm stop $Servico | Out-Null; & nssm remove $Servico confirm | Out-Null; Write-Host "removido: servico $Servico"
    }
    $bkCaddy = Join-Path $Restaurar 'Caddyfile'
    if (Test-Path $bkCaddy) {
        Copy-Item $bkCaddy $Caddyfile -Force; Write-Host "restaurado: $Caddyfile"
        $caddy = Achar-Exe 'caddy.exe' 'RagnaVerse-Caddy'
        & $caddy reload --config $Caddyfile --adapter caddyfile; Write-Host 'Caddy recarregado (o site nao cai).'
    }
    $snip = Join-Path (Split-Path $Caddyfile) 'caddy-jogar.caddy'
    if (Test-Path $snip) { Remove-Item $snip -Force }
    if ($ApagarArquivos -and (Test-Path $Destino)) { Remove-Item $Destino -Recurse -Force; Write-Host "apagado: $Destino" }
    Write-Host 'Pronto: /jogar/ desligado.'
    return
}

if (-not $Instalar) { [void](Rodar-Diagnostico); return }

# ------------------------------------------------------------------ instalar
if ((Rodar-Diagnostico) -gt 0) { throw 'O diagnostico achou itens faltando: nada foi instalado.' }

$node  = Achar-Exe 'node.exe'
$npm   = Achar-Exe 'npm.cmd'
$caddy = Achar-Exe 'caddy.exe' 'RagnaVerse-Caddy'
$pv    = (Ler-PacketVer).Valor
$lt    = Ler-LangType

$bk = Join-Path 'C:\backups' ('robrowser-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
New-Item -ItemType Directory -Force $bk | Out-Null
Copy-Item $Caddyfile (Join-Path $bk 'Caddyfile')
Write-Host "`nbackup: $bk"

$senha = Read-Host "Senha da pagina /jogar/ (usuario '$Usuario')" -AsSecureString
$plain = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($senha))
if ($plain.Length -lt 8) { throw 'Use uma senha com 8 caracteres ou mais.' }
$hash = ($plain | & $caddy hash-password | Out-String).Trim()
$plain = $null
if ($hash -notmatch '^\$2[aby]\$') { throw 'caddy hash-password nao devolveu um hash bcrypt.' }

function Baixar-Repo($R, [string]$Para) {
    $zip = Join-Path $env:TEMP ("rv-" + $R.Sha + '.zip')
    Invoke-WebRequest -UseBasicParsing -Uri ("https://codeload.github.com/{0}/zip/{1}" -f $R.Repo, $R.Sha) -OutFile $zip
    $tmp = Join-Path $env:TEMP ("rv-" + $R.Sha)
    if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
    Expand-Archive $zip $tmp
    $raiz = Get-ChildItem $tmp -Directory | Select-Object -First 1
    if (Test-Path $Para) { Remove-Item $Para -Recurse -Force }
    Move-Item $raiz.FullName $Para
    Remove-Item $zip, $tmp -Recurse -Force -ErrorAction SilentlyContinue
}

$src  = Join-Path $Destino 'src'
$www  = Join-Path $Destino 'www\jogar'
$dados = Join-Path $www 'dados'
New-Item -ItemType Directory -Force $src | Out-Null

Write-Host "`n1) roBrowserLegacy $($RoBrowser.Sha.Substring(0,7)) (download + npm build, alguns minutos)"
$rb = Join-Path $src 'roBrowserLegacy'
Baixar-Repo $RoBrowser $rb
Push-Location $rb
try {
    if (Test-Path 'package-lock.json') { & $npm ci --no-audit --no-fund } else { & $npm install --no-audit --no-fund }
    if ($LASTEXITCODE) { throw 'npm install falhou' }
    & $npm run build -- -O -H
    if ($LASTEXITCODE) { throw 'npm run build falhou' }
} finally { Pop-Location }
if (-not (Test-Path (Join-Path $rb 'dist\Web\Online.js'))) { throw 'O build nao gerou dist\Web\Online.js' }
if (Test-Path $www) { Get-ChildItem $www -Exclude 'dados' | Remove-Item -Recurse -Force }
New-Item -ItemType Directory -Force $www | Out-Null
Copy-Item (Join-Path $rb 'dist\Web\*') $www -Recurse -Force
# Patch (14/12/2026): o roBrowser manda os apelidos do resnametable (DB.mapalias) ao carregador de mapas na
# abertura da pagina, antes de ler o resnametable (so no login). O carregador fica sem apelidos e pede, por
# exemplo, data/new_5-1.rsw (que nao existe) em vez de new_zone01.rsw: "Can't find file". Reenvia ao terminar.
$online = Join-Path $www 'Online.js'
$js = [IO.File]::ReadAllText($online)
$marca = 'DB.isLoaded = true;'
if (([regex]::Matches($js, [regex]::Escape($marca))).Count -eq 1) {
    $js = $js.Replace($marca, $marca + ' Thread.send("CLIENT_FILES_ALIAS", DB.mapalias); /* ragnaverse: apelidos do resnametable chegam ao carregador de mapas */')
    [IO.File]::WriteAllText($online, $js, (New-Object Text.UTF8Encoding $false))
    Write-Host '  patch dos apelidos de mapa aplicado no Online.js'
} else {
    Write-Warning "Nao achei '$marca' 1 vez no Online.js (versao nova do roBrowser?): mapas com apelido (new_*, pvp_*) podem dar 'Can't find file'. Ver docs/jogar-no-navegador.md"
}

$cfg = @"
// Gerado por install-robrowser.ps1 ($Marca). Teste: so o dono e o socio.
window.ROConfigLocal = {
	servers: [{
		display: 'RagnaVerse (teste no navegador)',
		desc: 'Pre-Renovacao 99/70',
		address: '127.0.0.1',
		port: 6900,
		langtype: $lt,
		packetver: $pv,
		renewal: false,
		socketProxy: 'wss://$Dominio/jogar/ws/',
		remoteClient: 'https://$Dominio/jogar/dados/'
	}],
	// a janela de Presenca do cliente iRO quebrava a entrada no mapa (datas do CheckAttendance.lub); o servidor e pre-renovacao
	enableCheckAttendance: false,
	// botao de criar conta da tela de login abre o cadastro do FluxCP
	registrationweb: 'https://$Dominio/fluxcp/?module=account&action=create',
	forceUseAddress: true,
	skipServerList: true,
	skipIntro: true
};
"@
[IO.File]::WriteAllText((Join-Path $www 'Config.local.js'), $cfg, (New-Object Text.UTF8Encoding $false))
# icone da aba (o roBrowser pede /jogar/icon.png): o mesmo do site
$icone = Join-Path $PSScriptRoot '..\assets\icon-192.png'
if (Test-Path $icone) { Copy-Item $icone (Join-Path $www 'icon.png') -Force }
$idx = Join-Path $www 'index.html'
$html = [IO.File]::ReadAllText($idx)
if ($html -notmatch 'Config\.local\.js') {
    # carrega a config local antes do Online.js
    $html = [regex]::Replace($html, '(<script[^>]+Online\.js)', '<script src="Config.local.js"></script>' + "`n" + '$1', 1)
    if ($html -notmatch 'Config\.local\.js') { throw 'Nao consegui ligar o Config.local.js no index.html do build' }
    [IO.File]::WriteAllText($idx, $html, (New-Object Text.UTF8Encoding $false))
}
Write-Host "   pagina em $www (PACKETVER $pv, langtype $lt)"

Write-Host "`n2) RemoteClient-PHP $($RemoteCli.Sha.Substring(0,7)) + GRFs de $Cliente"
$rc = Join-Path $src 'RemoteClient-PHP'
Baixar-Repo $RemoteCli $rc
if (Test-Path $dados) { Remove-Item $dados -Recurse -Force }
Copy-Item $rc $dados -Recurse
$res = Join-Path $dados 'resources'
New-Item -ItemType Directory -Force $res | Out-Null
$grfs = Achar-Grfs
foreach ($g in $grfs) {
    $alvo = Join-Path $res $g.Name
    if ((Split-Path $g.FullName -Qualifier) -ieq (Split-Path $res -Qualifier)) { New-Item -ItemType HardLink -Path $alvo -Target $g.FullName | Out-Null }
    else { Copy-Item $g.FullName $alvo }
}
# DATA.INI so com os GRFs que existem, na ordem do cliente (sem DATA.INI: data.grf por ultimo)
$ordem = if (Ler-DataIni) { $grfs } else { $grfs | Sort-Object { if ($_.Name -ieq 'data.grf') { 1 } else { 0 } } }
$linhas = @('[Data]'); $i = 0
foreach ($g in $ordem) { $linhas += "$i=$($g.Name)"; $i++ }
[IO.File]::WriteAllLines((Join-Path $res 'DATA.INI'), $linhas)
foreach ($pasta in 'BGM', 'System', 'AI') {
    $o = Join-Path $Cliente $pasta
    if (Test-Path $o) { Copy-Item $o (Join-Path $dados $pasta) -Recurse -Force }
}
$ci = Get-ChildItem -Path $Cliente -Recurse -Filter clientinfo.xml -File -ErrorAction SilentlyContinue | Select-Object -First 1
if ($ci) { New-Item -ItemType Directory -Force (Join-Path $dados 'data') | Out-Null; Copy-Item $ci.FullName (Join-Path $dados 'data\clientinfo.xml') -Force }
$php = Achar-Exe 'php.exe' 'RagnaVerse-PHP'
Push-Location $dados; try { & $php doctor.php } finally { Pop-Location }

Write-Host "`n3) wsproxy ($WsProxyVer) como servico $Servico em 127.0.0.1:$PortaProxy"
& $npm install -g $WsProxyVer --no-audit --no-fund
if ($LASTEXITCODE) { throw 'npm install -g wsproxy falhou' }
$prefix = (& $npm prefix -g).Trim()
$wsjs = Join-Path $prefix 'node_modules\wsproxy\index.js'
if (-not (Test-Path $wsjs)) { throw "Nao achei $wsjs" }
$permitidos = ($PortasJogo | ForEach-Object { "127.0.0.1:$_" }) -join ','
if (Get-Service $Servico -ErrorAction SilentlyContinue) { & nssm stop $Servico | Out-Null; & nssm remove $Servico confirm | Out-Null }
& nssm install $Servico $node "`"$wsjs`" -p $PortaProxy -a $permitidos" | Out-Null
& nssm set $Servico AppDirectory (Split-Path $wsjs) | Out-Null
& nssm set $Servico AppStdout (Join-Path $Destino 'wsproxy.log') | Out-Null
& nssm set $Servico AppStderr (Join-Path $Destino 'wsproxy.err.log') | Out-Null
& nssm set $Servico Start SERVICE_AUTO_START | Out-Null
& nssm start $Servico | Out-Null
Start-Sleep 3
if ((Get-Service $Servico).Status -ne 'Running') { throw "O servico $Servico nao subiu (veja $Destino\wsproxy.err.log)" }
Write-Host "   liberado so para: $permitidos"

Write-Host "`n4) Caddy: /jogar/ com senha"
$wwwRaiz = (Join-Path $Destino 'www') -replace '\\', '/'
$snip = Join-Path (Split-Path $Caddyfile) 'caddy-jogar.caddy'
$bloco = @"
# BEGIN $Marca (gerado por install-robrowser.ps1; desfazer com -Restaurar)
# conexao do jogo: sem senha (o navegador nem sempre manda a senha no WebSocket);
# o wsproxy so aceita 127.0.0.1:6900/6121/5121, que ja sao portas publicas do jogo
# atalhos (hotkeys) do roBrowser: o web-server do rAthena (8888) nao roda; 204 = 'nada salvo', sem erro no console
handle /userconfig/* {
	respond 204
}
handle_path /jogar/ws/* {
	reverse_proxy 127.0.0.1:$PortaProxy
}
handle /jogar* {
	basic_auth {
		$Usuario $hash
	}
	root * $wwwRaiz
	handle /jogar/dados/* {
		header Access-Control-Allow-Origin *
		@existe file
		handle @existe {
			file_server
		}
		handle {
			rewrite * /jogar/dados/index.php
			php_fastcgi 127.0.0.1:9000
		}
	}
	handle {
		header X-Robots-Tag noindex
		try_files {path} {path}/index.html
		file_server
	}
}
# END $Marca
"@
[IO.File]::WriteAllText($snip, $bloco, (New-Object Text.UTF8Encoding $false))
$linhas = [Collections.Generic.List[string]](Get-Content $Caddyfile)
$linhas.RemoveAll({ param($l) $l -match [regex]::Escape("import $($snip -replace '\\','/')") -or $l -match "# $Marca" }) | Out-Null
$i = $linhas.FindIndex({ param($l) $l -match $script:ReBloco })
if ($i -lt 0) { throw "Nao achei o bloco do site $Dominio no Caddyfile" }
$linhas.Insert($i + 1, "`timport $($snip -replace '\\','/')   # $Marca")
[IO.File]::WriteAllLines($Caddyfile, $linhas, (New-Object Text.UTF8Encoding $false))

& $caddy validate --config $Caddyfile --adapter caddyfile
if ($LASTEXITCODE) {
    Copy-Item (Join-Path $bk 'Caddyfile') $Caddyfile -Force
    throw 'Caddyfile invalido: voltei o original. Nada mudou no site.'
}
& $caddy reload --config $Caddyfile --adapter caddyfile
if ($LASTEXITCODE) { Copy-Item (Join-Path $bk 'Caddyfile') $Caddyfile -Force; & $caddy reload --config $Caddyfile --adapter caddyfile; throw 'reload do Caddy falhou: voltei o original.' }

# conferencia: sem senha tem que dar 401; o site normal tem que continuar 200
function Status([string]$u) { try { (Invoke-WebRequest -UseBasicParsing -Uri $u -TimeoutSec 15).StatusCode } catch { [int]$_.Exception.Response.StatusCode } }
$sSite = Status "https://$Dominio/"
if ($sSite -ne 200) {
    Copy-Item (Join-Path $bk 'Caddyfile') $Caddyfile -Force; & $caddy reload --config $Caddyfile --adapter caddyfile
    throw "O site respondeu $sSite depois da mudanca: voltei o Caddyfile original."
}
$vaz = Conferir-Senha
if (-not $vaz.Count) { Write-Host '   /jogar/ pede senha (401 sem conteudo): OK' }
else { foreach ($v in $vaz) { Write-Warning "Senha do /jogar/ NAO protege: $v" } }

Write-Host "`nPronto. Abra https://$Dominio/jogar/ (usuario '$Usuario' e a senha que voce digitou)." -ForegroundColor Green
Write-Host "Desfazer: .\install-robrowser.ps1 -Restaurar $bk"
