<?php
/*
 * Monta um GRF 0x200 ("Master of Magic", sem criptografia, zlib) a partir de uma pasta (o equivalente ao
 * "Repack" do GRF Builder). Os nomes no GRF ficam em CP949 (UHC), como no cliente; na pasta estao em UTF-8.
 * uso: php montar-grf.php <pasta com data\...> <grf de saida>
 */
if (PHP_SAPI !== 'cli') { http_response_code(404); exit; }
ini_set('memory_limit', '1024M');
[$_, $pasta, $saida] = $argv + [null, null, null];
if (!$pasta || !$saida) { fwrite(STDERR, "uso: php montar-grf.php <pasta> <grf de saida>\n"); exit(2); }
$base = rtrim(realpath($pasta), '\\/');
if (!$base || !is_dir($base)) { fwrite(STDERR, "pasta nao existe: $pasta\n"); exit(2); }
if (file_exists($saida)) { fwrite(STDERR, "saida ja existe (nao sobrescrevo): $saida\n"); exit(2); }

$it = new RecursiveIteratorIterator(new RecursiveDirectoryIterator($base, FilesystemIterator::SKIP_DOTS));
$arquivos = [];
foreach ($it as $f) { if ($f->isFile()) { $arquivos[] = $f->getPathname(); } }
sort($arquivos, SORT_STRING);

$out = fopen($saida, 'wb');
fwrite($out, str_repeat("\0", 46));            // cabecalho, preenchido no fim
$tabela = ''; $pos = 0; $n = 0;
foreach ($arquivos as $caminho) {
    $rel = str_replace('/', '\\', substr($caminho, strlen($base) + 1));
    $nome = mb_convert_encoding($rel, 'UHC', 'UTF-8');
    if (mb_convert_encoding($nome, 'UTF-8', 'UHC') !== $rel) { fwrite(STDERR, "nome sem equivalente em CP949: $rel\n"); fclose($out); unlink($saida); exit(3); }
    $dados = file_get_contents($caminho);
    $z = gzcompress($dados, 9);
    $alinhado = (strlen($z) + 7) & ~7;           // como o GRF Builder: bloco multiplo de 8
    fwrite($out, str_pad($z, $alinhado, "\0"));
    $tabela .= $nome . "\0" . pack('VVVCV', strlen($z), $alinhado, strlen($dados), 1, $pos);
    $pos += $alinhado; $n++;
}
$tz = gzcompress($tabela, 9);
fwrite($out, pack('VV', strlen($tz), strlen($tabela)) . $tz);
// assinatura(16) + chave(14) + offset da tabela(4) + seed(4) + contagem (= reais + seed + 7)(4) + versao(4)
fseek($out, 0);
fwrite($out, str_pad('Master of Magic', 16, "\0") . str_repeat("\0", 14) . pack('VVVV', $pos, 0, $n + 7, 0x200));
fclose($out);
printf("%d arquivos, %.1f MB -> %s\n", $n, filesize($saida) / 1048576, $saida);
