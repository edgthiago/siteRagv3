<?php
/**
 * API para gerenciamento de Push Notifications
 * Sistema completo de subscrições e envio de notificações
 */

require_once '../../config/config.php';

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

// Handle preflight requests
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

// Conectar ao banco
try {
    $pdo = new PDO(
        "mysql:host=" . DB_HOST . ";port=" . DB_PORT . ";dbname=" . DB_NAME . ";charset=utf8mb4",
        DB_USER,
        DB_PASS,
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC
        ]
    );
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(['error' => 'Database connection failed']);
    exit;
}

// Roteamento
$path = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);
$pathParts = explode('/', trim($path, '/'));
$action = end($pathParts);

switch ($action) {
    case 'subscribe':
        handleSubscribe($pdo);
        break;
    case 'unsubscribe':
        handleUnsubscribe($pdo);
        break;
    case 'send':
        handleSendNotification($pdo);
        break;
    case 'test':
        handleTestNotification($pdo);
        break;
    default:
        http_response_code(404);
        echo json_encode(['error' => 'Endpoint not found']);
}

/**
 * Processar nova subscrição
 */
function handleSubscribe($pdo) {
    if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
        http_response_code(405);
        echo json_encode(['error' => 'Method not allowed']);
        return;
    }
    
    try {
        $input = json_decode(file_get_contents('php://input'), true);
        
        if (!isset($input['subscription']) || !isset($input['subscription']['endpoint'])) {
            throw new Exception('Invalid subscription data');
        }
        
        $subscription = $input['subscription'];
        $preferences = $input['preferences'] ?? [];
        
        // Preparar dados
        $endpoint = $subscription['endpoint'];
        $p256dh = $subscription['keys']['p256dh'] ?? '';
        $auth = $subscription['keys']['auth'] ?? '';
        $userAgent = $_SERVER['HTTP_USER_AGENT'] ?? '';
        $ipAddress = $_SERVER['REMOTE_ADDR'] ?? '';
        
        // Inserir ou atualizar subscrição
        $stmt = $pdo->prepare("
            INSERT INTO push_subscriptions (
                endpoint, p256dh_key, auth_key, user_agent, ip_address, 
                preferences, is_active, created_at, updated_at
            ) VALUES (?, ?, ?, ?, ?, ?, 1, NOW(), NOW())
            ON DUPLICATE KEY UPDATE
                p256dh_key = VALUES(p256dh_key),
                auth_key = VALUES(auth_key),
                preferences = VALUES(preferences),
                is_active = 1,
                updated_at = NOW()
        ");
        
        $stmt->execute([
            $endpoint,
            $p256dh,
            $auth,
            $userAgent,
            $ipAddress,
            json_encode($preferences)
        ]);
        
        echo json_encode([
            'success' => true,
            'message' => 'Subscription saved successfully'
        ]);
        
    } catch (Exception $e) {
        error_log("Push subscription error: " . $e->getMessage());
        http_response_code(500);
        echo json_encode([
            'success' => false,
            'error' => 'Failed to save subscription'
        ]);
    }
}

/**
 * Processar cancelamento de subscrição
 */
function handleUnsubscribe($pdo) {
    if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
        http_response_code(405);
        echo json_encode(['error' => 'Method not allowed']);
        return;
    }
    
    try {
        $input = json_decode(file_get_contents('php://input'), true);
        
        if (!isset($input['subscription']['endpoint'])) {
            throw new Exception('Invalid subscription data');
        }
        
        $endpoint = $input['subscription']['endpoint'];
        
        // Desativar subscrição
        $stmt = $pdo->prepare("
            UPDATE push_subscriptions 
            SET is_active = 0, updated_at = NOW() 
            WHERE endpoint = ?
        ");
        
        $stmt->execute([$endpoint]);
        
        echo json_encode([
            'success' => true,
            'message' => 'Subscription removed successfully'
        ]);
        
    } catch (Exception $e) {
        error_log("Push unsubscription error: " . $e->getMessage());
        http_response_code(500);
        echo json_encode([
            'success' => false,
            'error' => 'Failed to remove subscription'
        ]);
    }
}

/**
 * Enviar notificação para subscrições ativas
 */
function handleSendNotification($pdo) {
    if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
        http_response_code(405);
        echo json_encode(['error' => 'Method not allowed']);
        return;
    }
    
    try {
        $input = json_decode(file_get_contents('php://input'), true);
        
        if (!isset($input['title']) || !isset($input['body'])) {
            throw new Exception('Title and body are required');
        }
        
        $title = $input['title'];
        $body = $input['body'];
        $icon = $input['icon'] ?? '/assets/icon-192.png';
        $badge = $input['badge'] ?? '/assets/icon-192.png';
        $tag = $input['tag'] ?? 'ragnaverse';
        $notificationType = $input['type'] ?? 'general';
        
        // Buscar subscrições ativas
        $stmt = $pdo->prepare("
            SELECT id, endpoint, p256dh_key, auth_key, preferences 
            FROM push_subscriptions 
            WHERE is_active = 1
        ");
        $stmt->execute();
        $subscriptions = $stmt->fetchAll();
        
        $sent = 0;
        $failed = 0;
        $errors = [];
        
        foreach ($subscriptions as $subscription) {
            // Verificar preferências
            $preferences = json_decode($subscription['preferences'], true) ?? [];
            if (!shouldSendNotification($preferences, $notificationType)) {
                continue;
            }
            
            try {
                $result = sendPushNotification($subscription, [
                    'title' => $title,
                    'body' => $body,
                    'icon' => $icon,
                    'badge' => $badge,
                    'tag' => $tag,
                    'data' => [
                        'type' => $notificationType,
                        'timestamp' => time()
                    ]
                ]);
                
                if ($result['success']) {
                    $sent++;
                } else {
                    $failed++;
                    if ($result['should_remove']) {
                        // Remover subscrição inválida
                        removeInvalidSubscription($pdo, $subscription['id']);
                    }
                }
                
            } catch (Exception $e) {
                $failed++;
                error_log("Push send error (sub {$subscription['id']}): " . $e->getMessage());
                $errors[] = [
                    'subscription_id' => $subscription['id'],
                    'error' => 'Falha ao enviar'
                ];
            }
        }
        
        echo json_encode([
            'success' => true,
            'sent' => $sent,
            'failed' => $failed,
            'total_subscriptions' => count($subscriptions),
            'errors' => $errors
        ]);
        
    } catch (Exception $e) {
        error_log("Send notification error: " . $e->getMessage());
        http_response_code(500);
        echo json_encode([
            'success' => false,
            'error' => 'Failed to send notification'
        ]);
    }
}

/**
 * Enviar notificação de teste
 */
function handleTestNotification($pdo) {
    if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
        http_response_code(405);
        echo json_encode(['error' => 'Method not allowed']);
        return;
    }
    
    try {
        $input = json_decode(file_get_contents('php://input'), true);
        $endpoint = $input['endpoint'] ?? null;
        
        if (!$endpoint) {
            throw new Exception('Endpoint is required');
        }
        
        // Buscar subscrição específica
        $stmt = $pdo->prepare("
            SELECT * FROM push_subscriptions 
            WHERE endpoint = ? AND is_active = 1
        ");
        $stmt->execute([$endpoint]);
        $subscription = $stmt->fetch();
        
        if (!$subscription) {
            throw new Exception('Subscription not found');
        }
        
        $result = sendPushNotification($subscription, [
            'title' => 'RagnaVerse - Teste',
            'body' => 'Suas notificações estão funcionando perfeitamente!',
            'icon' => '/assets/icon-192.png',
            'tag' => 'test-notification'
        ]);
        
        echo json_encode($result);
        
    } catch (Exception $e) {
        error_log("Test notification error: " . $e->getMessage());
        http_response_code(500);
        echo json_encode([
            'success' => false,
            'error' => 'Failed to send test notification'
        ]);
    }
}

/**
 * Enviar push notification usando Web Push Protocol
 */
function sendPushNotification($subscription, $payload) {
    // Configurações VAPID (substitua pelas suas chaves reais)
    $vapidPublicKey = 'BMxYAjO8Q8mw8Ej9TCHaP-3J6GpnJPZy_2X4vV8R3qYK1NzQ9mB4X7V6R3qY_2X4vV8R3qYK1NzQ9mB4X7V6R3qY';
    $vapidPrivateKey = 'your-vapid-private-key-here';
    $vapidSubject = 'mailto:admin@ragnaverse.com';
    
    try {
        // Simular envio (implementar biblioteca web-push real em produção)
        $payloadJson = json_encode($payload);
        
        // Headers para autenticação VAPID
        $headers = [
            'Authorization: WebPush ' . generateVapidToken($vapidSubject, $subscription['endpoint']),
            'TTL: 2419200',
            'Content-Type: application/json',
            'Content-Encoding: aes128gcm'
        ];
        
        // Configurar cURL
        $ch = curl_init();
        curl_setopt_array($ch, [
            CURLOPT_URL => $subscription['endpoint'],
            CURLOPT_POST => true,
            CURLOPT_POSTFIELDS => $payloadJson,
            CURLOPT_HTTPHEADER => $headers,
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_TIMEOUT => 30,
            CURLOPT_SSL_VERIFYPEER => false
        ]);
        
        $response = curl_exec($ch);
        $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
        curl_close($ch);
        
        // Verificar resultado
        if ($httpCode >= 200 && $httpCode < 300) {
            return ['success' => true];
        } elseif ($httpCode === 410 || $httpCode === 404) {
            return ['success' => false, 'should_remove' => true];
        } else {
            return ['success' => false, 'should_remove' => false, 'http_code' => $httpCode];
        }
        
    } catch (Exception $e) {
        error_log("sendPushNotification: " . $e->getMessage());
        return ['success' => false, 'should_remove' => false, 'error' => 'Falha ao enviar'];
    }
}

/**
 * Verificar se deve enviar notificação baseado nas preferências
 */
function shouldSendNotification($preferences, $type) {
    switch ($type) {
        case 'events':
            return $preferences['events'] ?? true;
        case 'maintenance':
            return $preferences['maintenance'] ?? true;
        case 'updates':
            return $preferences['updates'] ?? true;
        default:
            return true;
    }
}

/**
 * Remover subscrição inválida
 */
function removeInvalidSubscription($pdo, $subscriptionId) {
    $stmt = $pdo->prepare("UPDATE push_subscriptions SET is_active = 0 WHERE id = ?");
    $stmt->execute([$subscriptionId]);
}

/**
 * Gerar token VAPID (simplificado - usar biblioteca real em produção)
 */
function generateVapidToken($subject, $audience) {
    // Implementação simplificada - usar biblioteca JWT real
    return base64_encode(json_encode([
        'aud' => parse_url($audience, PHP_URL_SCHEME) . '://' . parse_url($audience, PHP_URL_HOST),
        'exp' => time() + 43200,
        'sub' => $subject
    ]));
}

/**
 * Criar tabelas necessárias
 */
function createPushTables($pdo) {
    $sql = "
    CREATE TABLE IF NOT EXISTS push_subscriptions (
        id INT AUTO_INCREMENT PRIMARY KEY,
        endpoint TEXT NOT NULL,
        p256dh_key VARCHAR(255),
        auth_key VARCHAR(255),
        user_agent TEXT,
        ip_address VARCHAR(45),
        preferences JSON,
        is_active TINYINT(1) DEFAULT 1,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        
        UNIQUE KEY unique_endpoint (endpoint(255)),
        INDEX idx_active (is_active),
        INDEX idx_created (created_at)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    ";
    
    $pdo->exec($sql);
}

// Criar tabelas se necessário
try {
    createPushTables($pdo);
} catch (Exception $e) {
    // Tabelas já existem ou erro de permissão
}
?>
