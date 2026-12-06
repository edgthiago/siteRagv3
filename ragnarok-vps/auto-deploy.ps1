<#
 RagnaVerse - atualizacao automatica do site a partir do GitHub (branch main).

 Uso (PowerShell como Administrador, na pasta do repo):
   .\ragnarok-vps\auto-deploy.ps1 -Instalar     cria a tarefa agendada (a cada 5 minutos)
   .\ragnarok-vps\auto-deploy.ps1 -Remover      remove a tarefa agendada
   .\ragnarok-vps\auto-deploy.ps1               roda uma vez agora (e e o que a tarefa executa)

 Regras de seguranca (o script NAO faz nada fora disso):
   - So atualiza se a pasta estiver na branch main e SEM alteracoes locais FORA de server\
     (mudancas em server\ sao do jogo/socio e nao travam o site; se colidirem com a main, o git recusa e o log avisa).
   - Depois de atualizar, testa o site (/index.html e /api/?endpoint=status). Se algo falhar, VOLTA sozinho
     para o commit anterior (git reset --keep: preserva alteracoes locais) e registra no log.
   - So faz "fast-forward" (git merge --ff-only). Se a historia divergir, nao mexe e registra no log.
   - Nunca reinicia servico nenhum (nem do jogo, nem o Caddy). O site e estatico: basta trocar os arquivos.
   - Se arquivos de server\npc mudaram, avisa no log e cria C:\ragnaverse\npcs-mudaram.txt:
     os NPCs novos so valem depois de @reloadscript ou reinicio do map-server (voce decide quando).
 O fetch usa https://github.com/edgthiago/siteRagv3.git (repositorio publico, sem credencial). O remote "origin" da pasta
 (SSH) continua sendo usado so por quem faz push.
 Log: C:\ragnaverse\auto-deploy.log
#>
param([switch]$Instalar, [switch]$Remover, [string]$Repo = "C:\Users\Administrator\siteRagv3", [string]$Url = "https://github.com/edgthiago/siteRagv3.git")

$TaskName = "RagnaVerse-AutoDeploy"
$Log = "C:\ragnaverse\auto-deploy.log"
$Flag = "C:\ragnaverse\npcs-mudaram.txt"

function Escreve($msg) {
    $dir = Split-Path $Log
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    Add-Content -Path $Log -Value ("{0}  {1}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $msg)
    $linhas = Get-Content $Log -ErrorAction SilentlyContinue
    if ($linhas.Count -gt 500) { $linhas | Select-Object -Last 300 | Set-Content $Log }
}

function Acha-Git {
    $c = Get-Command git.exe -ErrorAction SilentlyContinue
    if ($c) { return $c.Source }
    foreach ($p in @("C:\Program Files\Git\cmd\git.exe", "C:\Program Files\Git\bin\git.exe")) { if (Test-Path $p) { return $p } }
    return $null
}

if ($Remover) {
    Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction SilentlyContinue
    Write-Host "Tarefa $TaskName removida."
    return
}

if ($Instalar) {
    $git = Acha-Git
    if (-not $git) { Write-Host "git.exe nao encontrado."; return }
    $script = $MyInvocation.MyCommand.Path
    $acao = New-ScheduledTaskAction -Execute "powershell.exe" -Argument ("-NoProfile -ExecutionPolicy Bypass -File `"{0}`" -Repo `"{1}`"" -f $script, $Repo)
    $gatilho = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(1) -RepetitionInterval (New-TimeSpan -Minutes 5) -RepetitionDuration (New-TimeSpan -Days 3650)
    $conf = New-ScheduledTaskSettingsSet -StartWhenAvailable -MultipleInstances IgnoreNew -ExecutionTimeLimit (New-TimeSpan -Minutes 4)
    Register-ScheduledTask -TaskName $TaskName -Action $acao -Trigger $gatilho -Settings $conf -User "SYSTEM" -RunLevel Highest -Force | Out-Null
    Write-Host "Tarefa $TaskName criada: a cada 5 minutos, repo $Repo. Log em $Log"
    return
}

# ---- execucao normal ----
$git = Acha-Git
if (-not $git) { Escreve "ERRO: git.exe nao encontrado"; exit 1 }
if (-not (Test-Path (Join-Path $Repo ".git"))) { Escreve "ERRO: $Repo nao e um repositorio git"; exit 1 }
$g = @("-c", "safe.directory=$($Repo -replace '\\','/')", "-C", $Repo)

$branch = (& $git @g rev-parse --abbrev-ref HEAD 2>&1 | Out-String).Trim()
if ($branch -ne "main") { Escreve "PULADO: a pasta esta na branch '$branch', nao na main"; exit 0 }
$sujo = (& $git @g status --porcelain 2>&1 | Out-String) -split "`r?`n" | Where-Object { $_.Trim() -ne "" }
$foraDoServer = @($sujo | Where-Object { $_.Substring(3).Trim('"').Replace("\", "/") -notlike "server/*" })
if ($foraDoServer.Count -gt 0) { Escreve ("PULADO: alteracoes locais fora de server\ (commite ou descarte): " + (($foraDoServer | ForEach-Object { $_.Trim() }) -join "; ")); exit 0 }

# Busca por HTTPS publico (o repositorio e publico): nao depende de chave SSH nem de login do usuario SYSTEM.
$env:GIT_TERMINAL_PROMPT = "0"
$saida = (& $git @g fetch $Url "+refs/heads/main:refs/remotes/origin/main" 2>&1 | Out-String).Trim()
if ($LASTEXITCODE -ne 0) { Escreve ("ERRO: git fetch falhou: " + ($saida -replace "\s+", " ")); exit 1 }
$local = (& $git @g rev-parse HEAD | Out-String).Trim()
$remoto = (& $git @g rev-parse origin/main | Out-String).Trim()
if ($local -eq $remoto) { exit 0 }

& $git @g merge-base --is-ancestor $local $remoto
if ($LASTEXITCODE -ne 0) { Escreve "PULADO: a pasta tem commits que a main nao tem (historia divergiu). Nada foi alterado."; exit 0 }

$mudou = (& $git @g diff --name-only $local $remoto | Out-String).Trim() -split "`r?`n"
& $git @g merge --ff-only origin/main 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) { Escreve "ERRO: merge --ff-only falhou"; exit 1 }
Escreve ("ATUALIZADO {0} -> {1} ({2} arquivos)" -f $local.Substring(0,7), $remoto.Substring(0,7), $mudou.Count)

# ---- teste de fumaca: se falhar, volta para o commit anterior ----
# Chama o Caddy local (127.0.0.1:80) com Host = o IP publico, que e o bloco http sem redirecionamento para https.
function Testa-Url($caminho) {
    try {
        $req = [System.Net.HttpWebRequest]::Create("http://127.0.0.1" + $caminho)
        $req.Host = "177.155.199.116"
        $req.AllowAutoRedirect = $false
        $req.Timeout = 15000
        $resp = $req.GetResponse()
        $codigo = [int]$resp.StatusCode
        $resp.Close()
        return ($codigo -eq 200)
    } catch { return $false }
}
$ok = $true
foreach ($u in @("/index.html", "/api/?endpoint=status")) {
    if (-not (Testa-Url $u)) { $ok = $false; Escreve "FALHA no teste: $u" }
}
if (-not $ok) {
    & $git @g reset --keep $local 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) { Escreve ("REVERTIDO para {0}: o site falhou no teste depois da atualizacao. Veja a PR/commit {1}." -f $local.Substring(0,7), $remoto.Substring(0,7)) }
    else { Escreve ("ERRO GRAVE: teste falhou e nao foi possivel voltar para {0}. Intervencao manual." -f $local.Substring(0,7)) }
    exit 1
}

$npcs = $mudou | Where-Object { $_ -like "server/npc/*" }
if ($npcs) {
    Escreve ("AVISO: NPCs mudaram ({0}). Use @reloadscript no jogo ou reinicie o map-server quando puder." -f ($npcs -join ", "))
    Set-Content -Path $Flag -Value (("{0}  NPCs alterados, recarregue os scripts:`r`n" -f (Get-Date -Format "yyyy-MM-dd HH:mm")) + ($npcs -join "`r`n"))
}
