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

# ---- Dados para o NPC de aviso dentro do jogo (server\npc\aviso_mvp_dados.txt) ----
$lista = $lista | Sort-Object nome, mapa
$ids  = ($lista | ForEach-Object { $_.id }) -join ', '
$mapas = ($lista | ForEach-Object { '"' + $_.mapa + '"' }) -join ', '
$mins = ($lista | ForEach-Object { $_.min }) -join ', '
$vars = ($lista | ForEach-Object { $_.var }) -join ', '
$npc = @"
//===== RagnaVerse: dados do Aviso de MVP ============================================
//= GERADO por ragnarok-vps\gerar-mvps-json.ps1 a partir de npc\pre-re (nao editar a mao).
//= Para cada spawn de MVP: id do monstro, mapa, respawn minimo (min) e variacao (min).
-	script	AvisoMVP_Dados	-1,{
OnInit:
	setarray .id[0], $ids;
	setarray .mapa`$[0], $mapas;
	setarray .min[0], $mins;
	setarray .var[0], $vars;
	.n = $($lista.Count);
	end;
}
"@
$arq = Join-Path $PSScriptRoot '..\server\npc\aviso_mvp_dados.txt'
[IO.File]::WriteAllText([IO.Path]::GetFullPath($arq), $npc.Replace("`r`n","`n"), (New-Object Text.UTF8Encoding $false))
"dados do jogo gravados em $arq"
