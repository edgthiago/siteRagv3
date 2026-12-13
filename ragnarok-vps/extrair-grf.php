<?php
/*
 * Extrai de um GRF (0x200/0x300, inclusive o "Event Horizon" dos clientes oficiais novos) so os arquivos cujos nomes
 * comecam com os prefixos dados. Usa o leitor Grf.php do roBrowserLegacy-RemoteClient-PHP (GPL-3.0, fica FORA do
 * repositorio): le a tabela e cada arquivo aos poucos, sem carregar o GRF inteiro na memoria (o zextractor carrega e,
 * num data.grf de 4,6 GB com 4 GB de RAM, faz o pagefile crescer ate lotar o disco).
 * So ACRESCENTA: arquivo que ja existe no destino nao e tocado. Cada arquivo criado vai para o manifesto (para desfazer).
 *
 * uso: php extrair-grf.php <grf> <destino> <manifesto> <prefixo> [prefixo...]   (prefixos com \ , ex. data\palette\)
 *      php extrair-grf.php <grf> --contar <prefixo> [prefixo...]                 (so conta, nao grava nada)
 * Onde esta o Grf.php: variavel RAGNAVERSE_GRF_RC (pasta do RemoteClient) ou C:\ragnaverse\grf-extrator\rc.
 * Chamado pelo install-zrenderer.ps1 (sombra e paletas de cabelo de GRFs que o zextractor nao le).
 */
if (PHP_SAPI !== 'cli') { http_response_code(404); exit; }
ini_set('memory_limit', '1500M');
error_reporting(E_ALL & ~E_DEPRECATED);

class Debug { static function write($m, $t = '') { if ($t === 'error') fwrite(STDERR, "[grf] $m\n"); } }

function achar_grf_php() {
    $bases = array_filter([getenv('RAGNAVERSE_GRF_RC') ?: null, __DIR__ . '/rc', 'C:\\ragnaverse\\grf-extrator\\rc']);
    foreach ($bases as $b) {
        foreach (array_merge(glob($b . '/Grf.php') ?: [], glob($b . '/*/Grf.php') ?: [], glob($b . '/*/*/Grf.php') ?: []) as $f) { return $f; }
    }
    return null;
}
$rc = achar_grf_php();
if (!$rc) { fwrite(STDERR, "Grf.php do RemoteClient-PHP nao encontrado (RAGNAVERSE_GRF_RC ou C:\\ragnaverse\\grf-extrator\\rc)\n"); exit(2); }
require dirname($rc) . '/GrfDES.php';
require $rc;

$grfArq = $argv[1] ?? '';
$contar = ($argv[2] ?? '') === '--contar';
if ($contar) { $destino = null; $manifesto = null; $prefixos = array_slice($argv, 3); }
else { $destino = rtrim($argv[2] ?? '', '\\/'); $manifesto = $argv[3] ?? ''; $prefixos = array_slice($argv, 4); }
if (!$grfArq || !$prefixos || (!$contar && (!$destino || !$manifesto))) { fwrite(STDERR, "argumentos faltando (veja o comeco do arquivo)\n"); exit(2); }

$grf = new Grf($grfArq);
$grf->load();
if (!$grf->loaded) { fwrite(STDERR, "nao consegui carregar $grfArq\n"); exit(3); }
$grf->setEncoding('UHC'); // nomes coreanos (CP949) <-> UTF-8

// prefixos em minusculas e com "\" (o GRF usa \)
$pref = array_map(fn($p) => mb_strtolower(str_replace('/', '\\', $p)), $prefixos);
$lista = $grf->getFileList();
echo count($lista) . " arquivos no GRF\n";

$achados = []; $vistos = [];
foreach ($lista as $nome) {
    $min = mb_strtolower($nome);
    foreach ($pref as $p) { if (str_starts_with($min, $p)) { if (!isset($vistos[$min])) { $vistos[$min] = 1; $achados[] = $nome; } break; } }
}
echo count($achados) . " arquivos batem com os prefixos\n";
if ($contar) { foreach (array_slice($achados, 0, 15) as $n) echo "  $n\n"; exit(0); }

$baseReal = realpath($destino);
if ($baseReal === false) { fwrite(STDERR, "destino nao existe: $destino\n"); exit(2); }
$man = fopen($manifesto, 'a');
$criados = 0; $pulados = 0; $falhas = 0; $bytes = 0;
foreach ($achados as $nome) {
    if (str_contains($nome, '..') || preg_match('/^[a-z]:|^[\\\\\/]/i', $nome)) { $falhas++; continue; }
    $alvo = $baseReal . '\\' . $nome;
    if (file_exists($alvo)) { $pulados++; continue; }
    $conteudo = '';
    if (!$grf->getFile($nome, $conteudo)) { $falhas++; fwrite(STDERR, "falhou: $nome\n"); continue; }
    $pasta = dirname($alvo);
    if (!is_dir($pasta) && !mkdir($pasta, 0777, true)) { $falhas++; continue; }
    if (file_put_contents($alvo, $conteudo) === false) { $falhas++; fwrite(STDERR, "nao gravou: $alvo\n"); break; }
    fwrite($man, $alvo . "\n");
    $criados++; $bytes += strlen($conteudo);
}
fclose($man);
printf("criados: %d (%.1f MB) | ja existiam: %d | falhas: %d\n", $criados, $bytes / 1048576, $pulados, $falhas);
exit($falhas ? 1 : 0);
