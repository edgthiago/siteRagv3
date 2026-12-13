<?php
/**
 * API REST para status do servidor e dados dinâmicos
 */

// Imagem do personagem (zrenderer): PNG guardado em data_dir/sprites, nome = hash do visual (nunca muda)
if (($_GET['endpoint'] ?? '') === 'sprite') {
    require_once '../config/config.php';
    require_once '../includes/database.php';
    require_once '../includes/live.php';
    $config = include '../config/config.php';
    $arq = (new RagnaLive($config))->spriteFile($_GET['h'] ?? '');
    if (!$arq) { http_response_code(404); header('Content-Type: text/plain; charset=utf-8'); echo 'nao encontrado'; exit; }
    header('Content-Type: image/png');
    header('Cache-Control: public, max-age=31536000, immutable');
    header('X-Content-Type-Options: nosniff');
    readfile($arq);
    exit;
}

// Icone de um item (o mesmo do jogo), guardado em data_dir/icones. Sem icone: 404 (a pagina esconde a imagem).
if (($_GET['endpoint'] ?? '') === 'icone') {
    require_once '../config/config.php';
    require_once '../includes/database.php';
    require_once '../includes/live.php';
    $config = include '../config/config.php';
    $arq = (new RagnaLive($config))->iconFile($_GET['id'] ?? 0);
    header('X-Content-Type-Options: nosniff');
    if (!$arq) {
        http_response_code(404);
        header('Cache-Control: public, max-age=3600');
        header('Content-Type: text/plain; charset=utf-8');
        echo 'sem icone';
        exit;
    }
    header('Content-Type: image/png');
    header('Cache-Control: public, max-age=2592000');
    readfile($arq);
    exit;
}

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

require_once '../config/config.php';
require_once '../includes/database.php';
require_once '../includes/live.php';

// Tratamento de CORS
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

try {
    $config = include '../config/config.php';
    $endpoint = $_GET['endpoint'] ?? '';
    $live = new RagnaLive($config);
    // status e top usam a RagnaLive (trata a falha do banco sozinha); os demais usam o banco direto
    $db = in_array($endpoint, ['status', 'top', 'drops', 'guerra', 'invasao', 'tesouro', 'pontoquente', 'castelo', 'mvp', 'pvp', 'destaques', 'info', 'rankings'], true) ? null : new RagnaDatabase($config);
    
    switch ($endpoint) {
        case 'status':
            $data = $live->status();
            break;

        case 'top':
            $data = $live->top();
            break;

        case 'guerra':
            $data = $live->guerra();
            break;

        case 'invasao':
            $data = $live->invasao();
            break;

        case 'tesouro':
            $data = $live->tesouro();
            break;

        case 'pontoquente':
            $data = $live->pontoquente();
            break;

        case 'mvp':
            $data = $live->mvp();
            break;

        case 'pvp':
            $data = $live->pvp();
            break;

        case 'destaques':
            $data = $live->destaques();
            break;

        case 'info':
            $data = $live->info();
            break;

        case 'rankings':
            $data = $live->rankings($_GET['tipo'] ?? 'nivel', $_GET['classe'] ?? '');
            break;

        case 'castelo':
            $data = $live->castelo();
            break;

        case 'drops':
            $data = $live->drops((int)($_GET['limit'] ?? 5));
            break;
            
        case 'ranking':
            $type = $_GET['type'] ?? 'level';
            $limit = min((int)($_GET['limit'] ?? 50), 100);
            $data = $db->getRanking($type, $limit);
            break;
            
        case 'news':
            $limit = min((int)($_GET['limit'] ?? 5), 20);
            $data = $db->getNews($limit);
            break;
            
        case 'online-count':
            $status = $live->status();
            $data = [
                'online_players' => $status['players_online'],
                'timestamp' => time()
            ];
            break;
            
        default:
            http_response_code(400);
            $data = ['error' => 'Endpoint inválido'];
            break;
    }
    
    // Cache headers
    if (!isset($data['error'])) {
        $ttl = in_array($endpoint, ['status', 'top', 'drops', 'guerra', 'invasao', 'tesouro', 'pontoquente', 'castelo', 'mvp', 'pvp', 'destaques', 'info', 'rankings'], true) ? (int) $config['live']['cache_ttl'] : 60;
        header('Cache-Control: public, max-age=' . $ttl);
        header('Last-Modified: ' . gmdate('D, d M Y H:i:s') . ' GMT');
    }
    
    echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);
    
} catch (Throwable $e) {
    error_log("API index (" . ($endpoint ?? '-') . "): " . $e->getMessage());
    http_response_code(500);
    echo json_encode([
        'error' => 'Erro interno do servidor'
    ], JSON_UNESCAPED_UNICODE);
}
?>
