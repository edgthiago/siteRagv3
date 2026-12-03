<#
.SYNOPSIS
  Roda no PC do jogador (NAO na VPS). So leitura: confere se o cliente do jogo tem os mapas da BG
  (Extended Battleground) ou os mapas oficiais para onde o resnametable.txt redireciona.

.DESCRIPTION
  Le o indice dos arquivos .grf listados no DATA.INI do cliente (formato GRF 0x200) e a pasta data\ solta.
  Para cada mapa do eBG mostra:
    - EXISTE      : o cliente ja tem o mapa com esse nome (nao precisa de linha no resnametable);
    - REDIRECIONA : o cliente tem o mapa oficial de destino; falta (ou ja tem) a linha no resnametable;
    - SEM SOLUCAO : nem o mapa nem o destino existem no cliente.
  No fim imprime as linhas que faltam no data\resnametable.txt. Nao altera nenhum arquivo.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\verificar-mapas-cliente.ps1 -Cliente 'C:\Jogos\RagnaVerse'
#>
[CmdletBinding()]
param([Parameter(Mandatory = $true)][string]$Cliente)
$ErrorActionPreference = 'Stop'
if (-not (Test-Path $Cliente)) { throw "Nao encontrei a pasta do cliente: $Cliente" }

# Mapa do eBG -> mapa oficial usado no cliente (medido celula por celula contra o map_cache oficial)
$Mapas = [ordered]@{
    'bat_cc'     = 'bat_c03'      # Team DeathMatch
    'bat_a04'    = 'bat_a01'      # Domination
    'bat_b02'    = 'bat_b02'      # Capture the Flag (oficial)
    'schg_cas06' = 'schg_cas04'   # Conquest
    'schg_cas07' = 'schg_cas02'
    'schg_cas08' = 'schg_cas03'
    'arug_cas06' = 'arug_cas01'
    'arug_cas07' = 'arug_cas02'
    'arug_cas08' = 'arug_cas03'
    'bat_b04'    = 'bat_b01'      # Stone Control
    'bat_cc2'    = 'bat_c03'      # Bossnia
    'rush_cas01' = 'prtg_cas02'   # Rush
    'rush_cas02' = 'payg_cas04'
    'rush_cas03' = 'aldeg_cas05'
    'rush_cas04' = 'gefg_cas03'
    'region_8'   = 'guild_vs2'    # Double Inferno
}

Add-Type -TypeDefinition @'
using System; using System.IO; using System.IO.Compression; using System.Collections.Generic;
public static class GrfIndex {
    // Devolve os nomes (minusculos, com \) dos arquivos de um GRF 0x200. Lanca excecao em outro formato.
    public static HashSet<string> Read(string path) {
        var set = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        using (var fs = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite)) {
            var br = new BinaryReader(fs);
            var magic = System.Text.Encoding.ASCII.GetString(br.ReadBytes(15));
            if (magic != "Master of Magic") throw new Exception("nao e um GRF");
            fs.Seek(30, SeekOrigin.Begin);
            uint tableOff = br.ReadUInt32(); uint seed = br.ReadUInt32(); uint count = br.ReadUInt32(); uint ver = br.ReadUInt32();
            if (ver != 0x200) throw new Exception(string.Format("versao de GRF 0x{0:X} nao suportada por este script", ver));
            long n = (long)count - seed - 7;
            fs.Seek(46 + (long)tableOff, SeekOrigin.Begin);
            uint comp = br.ReadUInt32(); uint real = br.ReadUInt32();
            byte[] z = br.ReadBytes((int)comp);
            byte[] t = new byte[real];
            using (var ds = new DeflateStream(new MemoryStream(z, 2, z.Length - 2), CompressionMode.Decompress)) {
                int o = 0, k; while (o < t.Length && (k = ds.Read(t, o, t.Length - o)) > 0) o += k;
            }
            var enc = System.Text.Encoding.GetEncoding(949);
            int p = 0;
            for (long i = 0; i < n && p < t.Length; i++) {
                int e = Array.IndexOf(t, (byte)0, p); if (e < 0) break;
                set.Add(enc.GetString(t, p, e - p).Replace('/', '\\').ToLowerInvariant());
                p = e + 1 + 17;
            }
        }
        return set;
    }
}
'@

# GRFs na ordem do DATA.INI (ou os padroes)
$grfs = @()
$ini = Join-Path $Cliente 'DATA.INI'
if (Test-Path $ini) { $grfs = Get-Content $ini | Where-Object { $_ -match '^\s*\d+\s*=\s*(\S+\.grf)\s*$' } | ForEach-Object { $Matches[1] } }
if (-not $grfs) { $grfs = @('rdata.grf', 'data.grf') }
$arquivos = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
foreach ($g in $grfs) {
    $p = Join-Path $Cliente $g
    if (-not (Test-Path $p)) { Write-Host "  (nao existe: $g)"; continue }
    try { $s = [GrfIndex]::Read($p); $arquivos.UnionWith($s); Write-Host ("  lido {0}: {1:N0} arquivos" -f $g, $s.Count) }
    catch { Write-Host "  ATENCAO: $g -> $($_.Exception.Message). Confira esse GRF com o GRF Editor." -ForegroundColor Yellow }
}
$dataDir = Join-Path $Cliente 'data'
if (Test-Path $dataDir) {
    Get-ChildItem $dataDir -Recurse -File -Include *.rsw, *.gat, *.gnd, resnametable.txt | ForEach-Object {
        [void]$arquivos.Add(('data' + $_.FullName.Substring($dataDir.Length)).ToLowerInvariant())
    }
}
function Tem-Mapa([string]$m) { foreach ($x in 'rsw', 'gat', 'gnd') { if (-not $arquivos.Contains("data\$m.$x")) { return $false } }; $true }

# Linhas ja presentes no resnametable (pasta data solta)
$res = Join-Path $dataDir 'resnametable.txt'
$jaTem = @{}
if (Test-Path $res) { Get-Content $res | ForEach-Object { if ($_ -match '^([^#]+)#') { $jaTem[$Matches[1].ToLowerInvariant()] = $true } } }

$faltam = New-Object System.Collections.Generic.List[string]
Write-Host ''
foreach ($m in $Mapas.Keys) {
    $d = $Mapas[$m]
    if (Tem-Mapa $m) { Write-Host ("EXISTE       {0}" -f $m) -ForegroundColor Green; continue }
    if (Tem-Mapa $d) {
        $linhas = 'rsw', 'gat', 'gnd' | ForEach-Object { "$m.$_#$d.$_#" }
        $novas = @($linhas | Where-Object { -not $jaTem.ContainsKey(($_ -split '#')[0].ToLowerInvariant()) })
        $estado = if ($novas.Count) { 'falta a linha' } else { 'linha ja presente' }
        Write-Host ("REDIRECIONA  {0,-11} -> {1,-12} ({2})" -f $m, $d, $estado) -ForegroundColor Cyan
        foreach ($l in $novas) { $faltam.Add($l) }
    } else {
        Write-Host ("SEM SOLUCAO  {0,-11} (o cliente nao tem {0} nem {1})" -f $m, $d) -ForegroundColor Red
    }
}
Write-Host ''
if ($faltam.Count) {
    Write-Host "Linhas que faltam em $res :"
    $faltam | ForEach-Object { Write-Host "  $_" }
} else { Write-Host 'Nada a acrescentar no resnametable.txt.' }
Write-Host ''
Write-Host 'Mande este resultado (print ou texto) para conferirmos.'
