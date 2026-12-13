<#
.SYNOPSIS
  Aplica o visual RagnaVerse (logo + css/flux-theme.css + barra do site) no FluxCP no Windows.
  Equivalente em PowerShell de install-flux-theme.sh (Ubuntu). Nao contem segredos.

.DESCRIPTION
  - Faz backup de header.php, footer.php e config\application.php em <FluxDir>\backup-tema-padrao
    (nunca sobrescreve um backup existente).
  - header.php: injeta fontes + /css/flux-theme.css, troca o logo por /assets/logo.png,
    adiciona a barra de navegacao do site e troca o favicon.
  - header.php: tambem acrescenta a tag viewport (celular).
  - footer.php: carrega /js/flux-pt.js (complemento de traducao).
  - application.php: SiteTitle = RagnaVerse e DefaultLanguage = pt_br (se lang\pt_br.php existir).
  Os assets (/css, /assets, /js) vem do site, servido pelo Caddy na raiz; nada e copiado para o FluxCP.

.EXAMPLE
  .\install-flux-theme.ps1                 # instala
  .\install-flux-theme.ps1 -Restaurar      # volta ao tema padrao a partir do backup
#>
[CmdletBinding()]
param(
    [string]$FluxDir   = 'C:\fluxcp',
    [string]$SiteDir   = '',   # vazio = pasta acima deste script (calculada abaixo; no PS 5.1 $PSScriptRoot chega vazio aqui)
    [string]$BackupDir = '',
    [switch]$Restaurar
)
$ErrorActionPreference = 'Stop'
$aqui = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
if (-not $SiteDir) { $SiteDir = Split-Path -Parent $aqui }
if (-not $BackupDir) { $BackupDir = Join-Path $FluxDir 'backup-tema-padrao' }

$header  = Join-Path $FluxDir 'themes\default\header.php'
$footer  = Join-Path $FluxDir 'themes\default\footer.php'
$appconf = Join-Path $FluxDir 'config\application.php'
$alvos   = @(
    @{ Arq = $header;  Bak = Join-Path $BackupDir 'themes\default\header.php' },
    @{ Arq = $footer;  Bak = Join-Path $BackupDir 'themes\default\footer.php' },
    @{ Arq = $appconf; Bak = Join-Path $BackupDir 'config\application.php' }
)
$utf8 = New-Object System.Text.UTF8Encoding($false)
function Ler($p)      { [System.IO.File]::ReadAllText($p, $utf8) }
function Gravar($p,$t) { [System.IO.File]::WriteAllText($p, $t, $utf8) }

if ($Restaurar) {
    foreach ($a in $alvos) {
        if (-not (Test-Path $a.Bak)) { throw "Backup nao encontrado: $($a.Bak)" }
        Copy-Item $a.Bak $a.Arq -Force; Write-Host "restaurado: $($a.Arq)"
    }
    Write-Host 'Tema padrao restaurado.'; return
}

# --- pre-requisitos ---
if (-not (Test-Path $header)) { throw "Nao achei $header" }
foreach ($f in 'css\flux-theme.css', 'assets\logo.png', 'js\flux-pt.js', 'assets\icon-32.png') {
    if (-not (Test-Path (Join-Path $SiteDir $f))) { throw "Falta $SiteDir\$f (atualize o site primeiro)" }
}

# --- backup (so cria se ainda nao existe: preserva o original verdadeiro) ---
foreach ($a in $alvos) {
    if ((Test-Path $a.Arq) -and -not (Test-Path $a.Bak)) {
        New-Item -ItemType Directory -Force (Split-Path $a.Bak) | Out-Null
        Copy-Item $a.Arq $a.Bak
        Write-Host "backup: $($a.Bak)"
    }
}

try {
    # --- header.php ---
    $s = Ler $header
    if ($s -notmatch 'flux-theme\.css') {
        $rx = '(<link rel="stylesheet" href="<\?php echo \$this->themePath\(''css/flux\.css''\) \?>"[^>]*/>)'
        $m = [regex]::Match($s, $rx)
        if (-not $m.Success) { throw 'Nao encontrei a linha do flux.css em header.php' }
        $extra = $m.Value + "`r`n`t`t" + '<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:opsz,wght@12..96,700;12..96,800&family=Figtree:wght@400;600;700&display=swap" />' +
                 "`r`n`t`t" + '<link rel="stylesheet" href="/css/flux-theme.css" type="text/css" media="screen" charset="utf-8" />'
        $s = $s.Remove($m.Index, $m.Length).Insert($m.Index, $extra)
    }

    $rxLogo = '(?s)<img src="<\?php echo \$this->themePath\(\$session->account->group_level.*?\?>" id="logo" />'
    $m = [regex]::Match($s, $rxLogo)
    if ($m.Success) { $s = $s.Remove($m.Index, $m.Length).Insert($m.Index, '<img src="/assets/logo.png" id="logo" alt="RagnaVerse" />') }
    elseif ($s -notmatch '/assets/logo\.png') { throw 'Nao encontrei a tag do logo em header.php' }

    if ($s -notmatch 'site-nav') {
        $nav = '<nav class="site-nav" aria-label="Site"><a href="/">Início</a><a href="/wiki.html">Wiki</a>' +
               '<a href="/download.html">Download</a><a href="/noticias.html">Notícias</a></nav>'
        $m = [regex]::Match($s, '(<img src="/assets/logo\.png" id="logo"[^>]*/>\s*</a>)')
        if (-not $m.Success) { throw 'Nao encontrei o logo para inserir a barra do site' }
        $s = $s.Remove($m.Index, $m.Length).Insert($m.Index, $m.Value + "`r`n`t`t`t`t`t" + $nav)
        # o logo passa a levar ao site
        $rxA = [regex]'(?s)<a href="(?:<\?.*?\?>|[^"])*"\s*>(\s*<img src="/assets/logo\.png")'
        $s = $rxA.Replace($s, { param($x) '<a href="/">' + $x.Groups[1].Value }, 1)
    }
    $s = $s.Replace('href="./favicon.ico"', 'href="/assets/icon-32.png"')
    # celular: sem a tag viewport o celular mostra a versao de computador encolhida
    # (o js/flux-pt.js tambem poe a tag, mas aqui ela vale desde o primeiro desenho da pagina)
    if ($s -notmatch 'name="viewport"') {
        $i = $s.IndexOf('</head>')
        if ($i -ge 0) { $s = $s.Insert($i, "`t`t" + '<meta name="viewport" content="width=device-width, initial-scale=1" />' + "`r`n`t") }
    }
    Gravar $header $s

    # --- footer.php (traducao) ---
    if ((Test-Path $footer) -and -not ((Ler $footer) -match 'flux-pt\.js')) {
        $f = Ler $footer
        $tag = '<script src="/js/flux-pt.js" defer></script>' + "`r`n"
        $i = $f.IndexOf('</body>')
        if ($i -ge 0) { $f = $f.Insert($i, $tag) } else { $f += "`r`n" + $tag }
        Gravar $footer $f
    }

    # --- application.php ---
    if (Test-Path $appconf) {
        $c = Ler $appconf
        $c = [regex]::Replace($c, "('SiteTitle'\s*=>\s*)'[^']*'", { param($x) $x.Groups[1].Value + "'RagnaVerse'" })
        if (Test-Path (Join-Path $FluxDir 'lang\pt_br.php')) {
            $c = [regex]::Replace($c, "('DefaultLanguage'\s*=>\s*)'[^']*'", { param($x) $x.Groups[1].Value + "'pt_br'" })
        }
        Gravar $appconf $c
    }
    Write-Host 'Tema aplicado. Recarregue o painel com Ctrl+F5.'
}
catch {
    Write-Warning "ERRO: $($_.Exception.Message) - restaurando backup..."
    foreach ($a in $alvos) { if (Test-Path $a.Bak) { Copy-Item $a.Bak $a.Arq -Force } }
    throw
}
