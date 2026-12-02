<?php
/**
 * API Endpoint para Analytics
 * Recebe e processa dados de analytics do frontend
 */

require_once '../config/config.php';

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

// Handle preflight requests
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

// Apenas aceitar POST
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['error' => 'Method not allowed']);
    exit;
}

try {
    // Ler dados do request
    $input = file_get_contents('php://input');
    $data = json_decode($input, true);
    
    if (!$data) {
        throw new Exception('Invalid JSON data');
    }
    
    // Validar dados básicos
    if (!isset($data['session_id']) || !isset($data['events'])) {
        throw new Exception('Missing required fields');
    }
    
    // Conectar ao banco
    $pdo = new PDO(
        "mysql:host=" . DB_HOST . ";port=" . DB_PORT . ";dbname=" . DB_NAME . ";charset=utf8mb4",
        DB_USER,
        DB_PASS,
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_PERSISTENT => false
        ]
    );
    
    // Preparar statement para inserção
    $stmt = $pdo->prepare("
        INSERT INTO analytics_events (
            session_id, 
            event_type, 
            event_data, 
            url, 
            user_agent, 
            ip_address,
            timestamp,
            created_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, NOW())
    ");
    
    // Processar cada evento
    $processed = 0;
    $errors = [];
    
    foreach ($data['events'] as $event) {
        try {
            // Sanitizar e validar evento
            $eventType = filter_var($event['type'] ?? '', FILTER_SANITIZE_STRING);
            $eventData = json_encode($event['data'] ?? []);
            $url = filter_var($data['url'] ?? '', FILTER_SANITIZE_URL);
            $userAgent = substr($data['user_agent'] ?? '', 0, 500);
            $ipAddress = $_SERVER['REMOTE_ADDR'] ?? 'unknown';
            $timestamp = isset($event['timestamp']) ? 
                date('Y-m-d H:i:s', $event['timestamp'] / 1000) : 
                date('Y-m-d H:i:s');
            
            // Executar inserção
            $stmt->execute([
                $data['session_id'],
                $eventType,
                $eventData,
                $url,
                $userAgent,
                $ipAddress,
                $timestamp
            ]);
            
            $processed++;
            
        } catch (Exception $e) {
            error_log("Analytics event error: " . $e->getMessage());
            $errors[] = [
                'event' => $event['type'] ?? null,
                'error' => 'Falha ao registrar evento'
            ];
        }
    }
    
    // Limpar eventos antigos (manter apenas últimos 30 dias)
    $cleanupStmt = $pdo->prepare("
        DELETE FROM analytics_events 
        WHERE created_at < DATE_SUB(NOW(), INTERVAL 30 DAY)
    ");
    $cleanupStmt->execute();
    
    // Resposta
    $response = [
        'success' => true,
        'processed' => $processed,
        'total' => count($data['events']),
        'errors' => count($errors)
    ];
    
    if (!empty($errors) && count($errors) < 5) {
        $response['error_details'] = $errors;
    }
    
    echo json_encode($response);
    
} catch (Exception $e) {
    error_log("Analytics API Error: " . $e->getMessage());
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'error' => 'Internal server error'
    ]);
}

/**
 * Criar tabela de analytics se não existir
 */
function createAnalyticsTable($pdo) {
    $sql = "
    CREATE TABLE IF NOT EXISTS analytics_events (
        id BIGINT AUTO_INCREMENT PRIMARY KEY,
        session_id VARCHAR(100) NOT NULL,
        event_type VARCHAR(100) NOT NULL,
        event_data JSON,
        url TEXT,
        user_agent TEXT,
        ip_address VARCHAR(45),
        timestamp DATETIME,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        
        INDEX idx_session (session_id),
        INDEX idx_type (event_type),
        INDEX idx_timestamp (timestamp),
        INDEX idx_created (created_at)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    ";
    
    $pdo->exec($sql);
}

// Criar tabela se necessário (primeira execução)
try {
    createAnalyticsTable($pdo);
} catch (Exception $e) {
    // Tabela já existe ou erro de permissão
}
?>
