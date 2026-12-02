<?php
/**
 * API REST para status do servidor e dados dinâmicos
 */

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

require_once '../config/config.php';
require_once '../includes/database.php';

// Tratamento de CORS
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

try {
    $config = include '../config/config.php';
    $db = new RagnaDatabase($config);
    
    $endpoint = $_GET['endpoint'] ?? '';
    
    switch ($endpoint) {
        case 'status':
            $data = $db->getServerStatus();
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
            $status = $db->getServerStatus();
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
        header('Cache-Control: public, max-age=60'); // Cache por 1 minuto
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
