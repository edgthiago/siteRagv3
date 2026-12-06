# Gera data/mvps.json (tempos de respawn dos MVPs) a partir dos scripts do rAthena.
# Uso: powershell -File ragnarok-vps\gerar-mvps-json.ps1   (rodar na VPS; so le arquivos)
param([string]$Npc = 'C:\rathena\npc\pre-re', [string]$Saida = "$PSScriptRoot\..\data\mvps.json")
$lista = @()
Get-ChildItem $Npc -Recurse -Filter *.txt | ForEach-Object {
  Get-Content $_.FullName | ForEach-Object {
    # mapa[,x,y,..]<TAB>boss_monster<TAB>Nome<TAB>id,qtd,respawn_ms,variacao_ms[,ai]
    if ($_ -match '^(?<mapa>[a-z0-9_@]+)[^\t]*\tboss_monster\t(?<nome>[^\t]+)\t(?<id>\d+),\d+,(?<r>\d+),(?<v>\d+)') {
      $lista += [pscustomobject]@{ id=[int]$Matches.id; nome=$Matches.nome.Trim(); mapa=$Matches.mapa;
        min=[math]::Round([int64]$Matches.r/60000); var=[math]::Round([int64]$Matches.v/60000) }
    }
  }
}
$lista = $lista | Sort-Object nome, mapa -Unique
$json = ConvertTo-Json -InputObject @($lista | ForEach-Object { [ordered]@{ id=$_.id; nome=$_.nome; mapa=$_.mapa; min=$_.min; var=$_.var } }) -Compress
[IO.File]::WriteAllText((Resolve-Path (Split-Path $Saida)).Path + '\' + (Split-Path $Saida -Leaf), $json, (New-Object Text.UTF8Encoding $false))
"{0} spawns gravados em {1}" -f $lista.Count, $Saida
