<#
.SYNOPSIS
  Registra tudo o que foi mexido no servidor (rAthena + NPCs do repo + estrutura do banco), sem precisar de Git.
  Guia completo: ragnarok-vps/GUIA-MUDANCAS.md

.DESCRIPTION
  -Antes      Tira uma "foto" antes de mexer: copia C:\rathena\conf, npc, db, src e <repo>\server para
              C:\backups\mudancas\<data_hora>\antes\, faz dump completo do banco e abre o MUDANCAS.txt para anotar.
  -Depois     Compara o servidor de agora com a foto e gera relatorio.txt (criados / alterados / apagados,
              arquivos ORIGINAIS do rAthena mexidos, tabelas novas ou alteradas no banco). Copia a versao nova
              de cada arquivo mexido para ...\depois\. Pode rodar quantas vezes quiser.
  -Restaurar  Volta os arquivos para como estavam na foto (pede confirmacao). Arquivos criados depois da foto
              sao movidos para ...\removidos-na-restauracao\ (nada e apagado de vez). O BANCO NAO e restaurado
              automaticamente: veja o guia. Use -Somente para restaurar so alguns arquivos.

  Nao reinicia nada. A senha do banco vem de RA_DB_PASSWORD ou de conf\import\inter_conf.txt e nunca e impressa.

.EXAMPLE
  .\registrar-mudancas.ps1 -Antes
  .\registrar-mudancas.ps1 -Depois
  .\registrar-mudancas.ps1 -Restaurar
  .\registrar-mudancas.ps1 -Restaurar -Somente 'rathena\conf\import\battle_conf.txt'
  .\registrar-mudancas.ps1 -Depois -Sessao 'C:\backups\mudancas\2026-12-03_1930'
#>
[CmdletBinding()]
param(
    [switch]$Antes,
    [switch]$Depois,
    [switch]$Restaurar,
    [string[]]$Somente,
    [string]$Sessao,
    [switch]$SemBanco,
    [string]$RathenaDir = 'C:\rathena',
    [string]$RepoDir    = 'C:\Users\Administrator\siteRagv3',
    [string]$Destino    = 'C:\backups\mudancas',
    [string]$Anotacoes  = 'C:\ragnaverse\MUDANCAS.txt',
    [string]$MariaDbBin = 'C:\Program Files\MariaDB 13.1\bin',
    [string]$DbHost     = '127.0.0.1',
    [string]$DbUser     = 'rathena',
    [string]$DbName     = 'ragnarok'
)
$ErrorActionPreference = 'Stop'
if ((@($Antes, $Depois, $Restaurar) | Where-Object { $_ }).Count -ne 1) {
    throw 'Use exatamente um: -Antes, -Depois ou -Restaurar'
}

# Pastas vigiadas (nome curto -> pasta real). Junctions (ex.: npc\ragnaverse) sao puladas: o conteudo
# delas ja entra por 'repo\server'.
$Areas = [ordered]@{
    'rathena\conf' = Join-Path $RathenaDir 'conf'
    'rathena\npc'  = Join-Path $RathenaDir 'npc'
    'rathena\db'   = Join-Path $RathenaDir 'db'
    'rathena\src'  = Join-Path $RathenaDir 'src'
    'repo\server'  = Join-Path $RepoDir 'server'
}
# Lugares "certos" para mexer. Qualquer outro arquivo alterado e marcado como ORIGINAL do rAthena.
$Esperados = @(
    'rathena\conf\import\', 'rathena\db\import\', 'rathena\npc\custom\',
    'rathena\npc\scripts_custom.conf', 'rathena\src\custom\', 'repo\server\'
)
$Marcador = Join-Path $Destino 'sessao-aberta.txt'
$Utf8Bom  = New-Object System.Text.UTF8Encoding($true)

function Escrever([string]$arquivo, [string[]]$linhas) {
    [IO.File]::WriteAllText($arquivo, (($linhas -join "`r`n") + "`r`n"), $Utf8Bom)
}

# Lista arquivos de uma pasta sem entrar em junctions/links. Chave = caminho relativo (sem diferenciar maiusculas).
function Listar([string]$raiz) {
    $res = @{}
    if (-not (Test-Path -LiteralPath $raiz)) { return $res }
    $base = (Get-Item -LiteralPath $raiz).FullName.TrimEnd('\')
    $pilha = New-Object System.Collections.Stack
    $pilha.Push($base)
    while ($pilha.Count -gt 0) {
        $d = $pilha.Pop()
        foreach ($i in (Get-ChildItem -LiteralPath $d -Force)) {
            if ($i.PSIsContainer) {
                if (-not ($i.Attributes -band [IO.FileAttributes]::ReparsePoint)) { $pilha.Push($i.FullName) }
            } else {
                $res[$i.FullName.Substring($base.Length + 1)] = $i
            }
        }
    }
    return $res
}

function Copiar([string]$de, [string]$para) {
    $dir = Split-Path -Parent $para
    if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    Copy-Item -LiteralPath $de -Destination $para -Force
}

# Compara pasta real x copia da foto. Devolve objetos {Area, Rel, Chave, Tipo, Real, Foto}.
function Comparar([string]$pastaSessao) {
    $dif = New-Object System.Collections.ArrayList
    foreach ($area in $Areas.Keys) {
        $real = Listar $Areas[$area]
        $foto = Listar (Join-Path (Join-Path $pastaSessao 'antes') $area)
        foreach ($rel in $real.Keys) {
            $tipo = $null
            if (-not $foto.ContainsKey($rel)) { $tipo = 'CRIADO' }
            elseif ($real[$rel].Length -ne $foto[$rel].Length) { $tipo = 'ALTERADO' }
            elseif ($real[$rel].LastWriteTimeUtc -ne $foto[$rel].LastWriteTimeUtc) {
                if ((Get-FileHash -LiteralPath $real[$rel].FullName).Hash -ne (Get-FileHash -LiteralPath $foto[$rel].FullName).Hash) { $tipo = 'ALTERADO' }
            }
            if ($tipo) {
                $fotoArq = $null; if ($foto.ContainsKey($rel)) { $fotoArq = $foto[$rel].FullName }
                [void]$dif.Add([pscustomobject]@{ Area = $area; Rel = $rel; Chave = "$area\$rel"; Tipo = $tipo; Real = $real[$rel].FullName; Foto = $fotoArq })
            }
        }
        foreach ($rel in $foto.Keys) {
            if (-not $real.ContainsKey($rel)) {
                [void]$dif.Add([pscustomobject]@{ Area = $area; Rel = $rel; Chave = "$area\$rel"; Tipo = 'APAGADO'; Real = (Join-Path $Areas[$area] $rel); Foto = $foto[$rel].FullName })
            }
        }
    }
    return ,@($dif | Sort-Object Chave)
}

function EhEsperado([string]$chave) {
    foreach ($e in $Esperados) { if ($chave.StartsWith($e, [StringComparison]::OrdinalIgnoreCase)) { return $true } }
    return $false
}

function AbrirBanco {
    $pw = $env:RA_DB_PASSWORD
    if (-not $pw) {
        $inter = Join-Path $RathenaDir 'conf\import\inter_conf.txt'
        $l = Get-Content -LiteralPath $inter | Where-Object { $_ -match '^login_server_pw:' } | Select-Object -First 1
        if (-not $l) { throw 'Defina RA_DB_PASSWORD ou login_server_pw em conf\import\inter_conf.txt' }
        $pw = ($l -split ':\s*', 2)[1].Trim()
    }
    $env:MYSQL_PWD = $pw
    foreach ($n in 'mariadb-dump.exe', 'mysqldump.exe') {
        $p = Join-Path $MariaDbBin $n
        if (Test-Path -LiteralPath $p) { return $p }
    }
    throw "Nao encontrei mariadb-dump.exe nem mysqldump.exe em $MariaDbBin (use -MariaDbBin ou -SemBanco)"
}

function Dump([string]$exe, [string]$arquivo, [switch]$SoEstrutura) {
    $a = @("--host=$DbHost", "--user=$DbUser", '--default-character-set=utf8mb4', '--skip-dump-date', "--result-file=$arquivo")
    if ($SoEstrutura) { $a += @('--no-data', '--skip-comments') } else { $a += @('--single-transaction', '--routines', '--triggers') }
    & $exe @a $DbName
    if ($LASTEXITCODE -ne 0) { throw "Falha no dump do banco ($arquivo)" }
}

# Tabelas de um dump so de estrutura: nome -> CREATE TABLE (sem o contador AUTO_INCREMENT, que muda sozinho).
function Tabelas([string]$arquivo) {
    $t = @{}
    if (-not (Test-Path -LiteralPath $arquivo)) { return $t }
    $txt = [IO.File]::ReadAllText($arquivo)
    foreach ($m in [regex]::Matches($txt, '(?s)CREATE TABLE `([^`]+)` \(.*?\)[^;]*;')) {
        $t[$m.Groups[1].Value] = ($m.Value -replace ' AUTO_INCREMENT=\d+', '')
    }
    return $t
}

function PastaDaSessao {
    if ($Sessao) { return $Sessao }
    if (Test-Path -LiteralPath $Marcador) { return (Get-Content -LiteralPath $Marcador | Select-Object -First 1).Trim() }
    $ult = Get-ChildItem -LiteralPath $Destino -Directory -ErrorAction SilentlyContinue | Sort-Object Name | Select-Object -Last 1
    if ($ult) { return $ult.FullName }
    throw "Nenhuma foto encontrada em $Destino. Rode primeiro com -Antes."
}

# ============================== -Antes ==============================
if ($Antes) {
    if (Test-Path -LiteralPath $Marcador) {
        $aberta = (Get-Content -LiteralPath $Marcador | Select-Object -First 1).Trim()
        if ((Test-Path -LiteralPath $aberta) -and -not (Test-Path -LiteralPath (Join-Path $aberta 'relatorio.txt'))) {
            Write-Host "ATENCAO: a sessao $aberta ainda nao foi fechada (falta rodar o 'Terminei')." -ForegroundColor Yellow
            if ((Read-Host 'Comecar uma foto nova mesmo assim? (S/N)') -notmatch '^[sS]') { return }
        }
    }
    $pasta = Join-Path $Destino (Get-Date -Format 'yyyy-MM-dd_HHmm')
    New-Item -ItemType Directory -Path (Join-Path $pasta 'antes') -Force | Out-Null
    Write-Host "Foto em: $pasta"

    foreach ($area in $Areas.Keys) {
        $de = $Areas[$area]
        if (-not (Test-Path -LiteralPath $de)) { Write-Host "  (pulado, nao existe) $de" -ForegroundColor DarkGray; continue }
        $para = Join-Path (Join-Path $pasta 'antes') $area
        # /XJ = nao entra em junctions; /COPY:DAT e /DCOPY:T preservam datas (a comparacao usa isso)
        robocopy $de $para /E /XJ /COPY:DAT /DCOPY:T /R:1 /W:1 /NFL /NDL /NJH /NJS /NP | Out-Null
        if ($LASTEXITCODE -ge 8) { throw "robocopy falhou copiando $de (codigo $LASTEXITCODE)" }
        Write-Host "  copiado: $area"
    }

    if (-not $SemBanco) {
        try {
            $exe = AbrirBanco
            Write-Host '  banco: dump completo (pode levar alguns segundos)...'
            Dump $exe (Join-Path $pasta 'banco-antes-completo.sql')
            Dump $exe (Join-Path $pasta 'banco-estrutura-antes.sql') -SoEstrutura
            Write-Host '  banco: ok'
        } finally { Remove-Item Env:MYSQL_PWD -ErrorAction SilentlyContinue }
    }

    if (-not (Test-Path -LiteralPath $Destino)) { New-Item -ItemType Directory -Path $Destino -Force | Out-Null }
    Escrever $Marcador @($pasta)

    $dirAnot = Split-Path -Parent $Anotacoes
    if (-not (Test-Path -LiteralPath $dirAnot)) { New-Item -ItemType Directory -Path $dirAnot -Force | Out-Null }
    if (-not (Test-Path -LiteralPath $Anotacoes)) {
        Escrever $Anotacoes @(
            'MUDANCAS NO SERVIDOR RAGNAVERSE',
            'Anote aqui, em linguagem simples, cada coisa que mexer. Uma linha por mudanca basta. Exemplo:',
            '  - Evento Caca ao Poring: sabado 20h, premio 1 Old Card Album. Arquivo: evento_caca_poring.txt',
            '  - EXP mudou de 1x para 10x (conf\import\battle_conf.txt)',
            '  - Testado com conta normal (nao GM): sim',
            'O script registrar-mudancas.ps1 descobre os arquivos sozinho; aqui vale o "porque" e o "como funciona".',
            ''
        )
    }
    Add-Content -LiteralPath $Anotacoes -Encoding UTF8 -Value @('', "=== Sessao $(Get-Date -Format 'dd/MM/yyyy HH:mm') (foto: $pasta) ===", '- ')
    $mb = [math]::Round(((Get-ChildItem -LiteralPath $pasta -Recurse -File | Measure-Object Length -Sum).Sum / 1MB), 1)
    Write-Host ''
    Write-Host "Pronto ($mb MB). Pode mexer no servidor. Anote no MUDANCAS.txt (vai abrir agora)." -ForegroundColor Green
    Write-Host 'Quando terminar, rode o atalho "3 - Terminei de mexer".'
    Start-Process notepad.exe -ArgumentList "`"$Anotacoes`""
    return
}

$pasta = PastaDaSessao
if (-not (Test-Path -LiteralPath (Join-Path $pasta 'antes'))) { throw "Foto invalida (sem pasta 'antes'): $pasta" }
Write-Host "Comparando com a foto: $pasta"
$dif = Comparar $pasta

# ============================== -Depois ==============================
if ($Depois) {
    $dDepois = Join-Path $pasta 'depois'
    if (Test-Path -LiteralPath $dDepois) { Remove-Item -LiteralPath $dDepois -Recurse -Force }
    foreach ($x in $dif) { if ($x.Tipo -ne 'APAGADO') { Copiar $x.Real (Join-Path $dDepois $x.Chave) } }

    $r = New-Object System.Collections.Generic.List[string]
    $r.Add('RELATORIO DE MUDANCAS - RagnaVerse')
    $r.Add("Foto (antes): $pasta")
    $r.Add("Gerado em:    $(Get-Date -Format 'dd/MM/yyyy HH:mm')")
    $r.Add('')
    $r.Add("Versao antiga de cada arquivo: $pasta\antes\<caminho>")
    $r.Add("Versao nova de cada arquivo:   $pasta\depois\<caminho>")
    $r.Add('')
    if ($dif.Count -eq 0) { $r.Add('Nenhum arquivo foi alterado nas pastas vigiadas.') }
    else {
        foreach ($t in 'CRIADO', 'ALTERADO', 'APAGADO') {
            $g = @($dif | Where-Object { $_.Tipo -eq $t })
            if ($g.Count -eq 0) { continue }
            $r.Add("== $t ($($g.Count)) ==")
            foreach ($x in $g) {
                $nota = ''
                if (-not (EhEsperado $x.Chave)) { $nota += '   <-- ARQUIVO ORIGINAL do rAthena (o certo seria usar a pasta import/custom)' }
                if ($x.Area -eq 'rathena\src') { $nota += '   <-- codigo-fonte: precisa RECOMPILAR para valer' }
                $r.Add("  $($x.Chave)$nota")
            }
            $r.Add('')
        }
    }

    $originais = @($dif | Where-Object { -not (EhEsperado $_.Chave) })
    $fontes    = @($dif | Where-Object { $_.Area -eq 'rathena\src' })
    $npcs      = @($dif | Where-Object { $_.Area -eq 'rathena\npc' -or $_.Area -eq 'repo\server' })
    $confs     = @($dif | Where-Object { $_.Area -eq 'rathena\conf' -or $_.Area -eq 'rathena\db' })
    $r.Add('== O QUE FAZER PARA VALER ==')
    if ($npcs.Count)   { $r.Add('  NPCs/scripts mudaram: no jogo, como GM, @reloadscript (nao derruba ninguem).') }
    if ($confs.Count)  { $r.Add('  conf/db mudaram: a maioria so vale reiniciando o servico certo (avise os jogadores antes):') ; $r.Add('     battle/map/db -> RagnaVerse-RA-map ; char -> RagnaVerse-RA-char ; login -> RagnaVerse-RA-login') }
    if ($fontes.Count) { $r.Add('  src mudou: recompilar (ver windows-rathena.md, secao Build) e reiniciar os 3 servicos.') }
    if ($originais.Count) { $r.Add("  ATENCAO: $($originais.Count) arquivo(s) ORIGINAL(is) do rAthena mexido(s): numa atualizacao do rAthena isso se perde ou da conflito.") }
    if ($dif.Count -eq 0) { $r.Add('  Nada.') }
    $r.Add('')

    if (-not $SemBanco -and (Test-Path -LiteralPath (Join-Path $pasta 'banco-estrutura-antes.sql'))) {
        try {
            $exe = AbrirBanco
            Dump $exe (Join-Path $pasta 'banco-estrutura-depois.sql') -SoEstrutura
        } finally { Remove-Item Env:MYSQL_PWD -ErrorAction SilentlyContinue }
        $ta = Tabelas (Join-Path $pasta 'banco-estrutura-antes.sql')
        $td = Tabelas (Join-Path $pasta 'banco-estrutura-depois.sql')
        $novas = @($td.Keys | Where-Object { -not $ta.ContainsKey($_) } | Sort-Object)
        $sumiu = @($ta.Keys | Where-Object { -not $td.ContainsKey($_) } | Sort-Object)
        $mudou = @($td.Keys | Where-Object { $ta.ContainsKey($_) -and $ta[$_] -ne $td[$_] } | Sort-Object)
        $r.Add('== BANCO (estrutura das tabelas) ==')
        if ($novas.Count) { $r.Add("  Tabelas NOVAS: $($novas -join ', ')") }
        if ($mudou.Count) { $r.Add("  Tabelas ALTERADAS (colunas/indices): $($mudou -join ', ')") }
        if ($sumiu.Count) { $r.Add("  Tabelas APAGADAS: $($sumiu -join ', ')") }
        if (-not ($novas.Count + $mudou.Count + $sumiu.Count)) { $r.Add('  Nenhuma mudanca de estrutura.') }
        $r.Add('  (Mudancas so de DADOS, como itens dados a jogadores, nao aparecem aqui. O dump completo de antes')
        $r.Add("   esta em $pasta\banco-antes-completo.sql)")
        $r.Add('')
    }

    $git = Get-Command git.exe -ErrorAction SilentlyContinue
    if ($git -and (Test-Path -LiteralPath (Join-Path $RathenaDir '.git'))) {
        $st = & git.exe -C $RathenaDir status --porcelain --untracked-files=no
        $r.Add('== C:\rathena comparado com o rAthena oficial (git status, so arquivos originais) ==')
        if ($st) { foreach ($l in $st) { $r.Add("  $l") } } else { $r.Add('  Nenhum arquivo original alterado.') }
        $r.Add('  (Inclui mudancas antigas, de antes desta foto.)')
        $r.Add('')
    }

    if (Test-Path -LiteralPath $Anotacoes) { Copy-Item -LiteralPath $Anotacoes -Destination (Join-Path $pasta 'MUDANCAS.txt') -Force; $r.Add("Copia das anotacoes: $pasta\MUDANCAS.txt") }
    $r.Add('Para desfazer tudo: atalho "Desfazer mudancas" ou  registrar-mudancas.ps1 -Restaurar')

    $rel = Join-Path $pasta 'relatorio.txt'
    Escrever $rel $r.ToArray()
    Write-Host ''
    Write-Host "Relatorio: $rel  ($($dif.Count) arquivo(s) mexido(s))" -ForegroundColor Green
    if ($originais.Count) { Write-Host "ATENCAO: $($originais.Count) arquivo(s) original(is) do rAthena foram mexidos (veja o relatorio)." -ForegroundColor Yellow }
    Write-Host 'Proximo passo: gerar um backup novo em C:\backups e copiar para o PC do dono.'
    Start-Process notepad.exe -ArgumentList "`"$rel`""
    return
}

# ============================== -Restaurar ==============================
if ($Restaurar) {
    $alvo = @($dif)
    if ($Somente) { $alvo = @($dif | Where-Object { $c = $_.Chave; @($Somente | Where-Object { $c.StartsWith($_.TrimStart('\'), [StringComparison]::OrdinalIgnoreCase) }).Count -gt 0 }) }
    if ($alvo.Count -eq 0) { Write-Host 'Nada para restaurar: os arquivos estao iguais a foto.'; return }
    Write-Host "Vai voltar $($alvo.Count) arquivo(s) para como estavam na foto:" -ForegroundColor Yellow
    foreach ($x in $alvo) { Write-Host "  [$($x.Tipo)] $($x.Chave)" }
    if ((Read-Host 'Confirmar? (S/N)') -notmatch '^[sS]') { Write-Host 'Cancelado.'; return }
    $lixo = Join-Path $pasta ('removidos-na-restauracao\' + (Get-Date -Format 'yyyyMMdd_HHmmss'))
    foreach ($x in $alvo) {
        if (Test-Path -LiteralPath $x.Real) { Copiar $x.Real (Join-Path $lixo $x.Chave) }   # guarda a versao atual antes de sobrescrever
        if ($x.Tipo -eq 'CRIADO') { Remove-Item -LiteralPath $x.Real -Force }
        else { Copiar $x.Foto $x.Real; (Get-Item -LiteralPath $x.Real).LastWriteTimeUtc = (Get-Item -LiteralPath $x.Foto).LastWriteTimeUtc }
    }
    Write-Host "Restaurado. A versao que estava em uso foi guardada em: $lixo" -ForegroundColor Green
    Write-Host 'Para valer: @reloadscript (NPCs) ou reiniciar o servico certo (conf/db). O banco NAO foi mexido.'
}
