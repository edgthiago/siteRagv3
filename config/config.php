<?php
/**
 * Configuração de integração com FluxCP e rAthena
 * RagnaVerse - Configurações de produção
 */

/**
 * Lê credenciais de variáveis de ambiente (getenv/$_ENV/$_SERVER) e, como
 * alternativa, de um arquivo KEY=VALUE FORA do repositório. O caminho vem de
 * RAGNAVERSE_SECRETS; padrão: C:\ragnaverse-secrets.txt (Windows) ou
 * /etc/ragnaverse/secrets.env (Linux). Variáveis de ambiente têm prioridade.
 */
if (!function_exists('rv_env')) {
    function rv_secrets_file() {
        static $vars = null;
        if ($vars !== null) return $vars;
        $vars = [];
        $path = getenv('RAGNAVERSE_SECRETS') ?: (DIRECTORY_SEPARATOR === '\\'
            ? 'C:\\ragnaverse-secrets.txt'
            : '/etc/ragnaverse/secrets.env');
        if (is_readable($path)) {
            foreach (file($path, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES) as $line) {
                $line = trim($line);
                if ($line === '' || $line[0] === '#' || strpos($line, '=') === false) continue;
                [$k, $v] = explode('=', $line, 2);
                $vars[trim($k)] = trim($v);
            }
        }
        return $vars;
    }

    function rv_env($key, $default = null) {
        $v = getenv($key);
        if ($v === false || $v === '') $v = $_ENV[$key] ?? $_SERVER[$key] ?? null;
        if ($v === null || $v === '') $v = rv_secrets_file()[$key] ?? null;
        return ($v === null || $v === '') ? $default : $v;
    }
}

// Configurações do banco de dados
$config = [
    'db' => [
        'host' => rv_env('DB_HOST', 'localhost'),
        'port' => (int) rv_env('DB_PORT', 3306),
        'username' => rv_env('DB_USER', 'ragnarok'),
        'password' => rv_env('DB_PASS', ''),
        'main_db' => rv_env('DB_MAIN', 'ragnarok'),
        'log_db' => rv_env('DB_LOG', 'log'),
        'char_db' => rv_env('DB_CHAR', 'ragnarok'),
        'charset' => 'utf8mb4'
    ],

    // Configurações do servidor
    'server' => [
        'name' => 'RagnaVerse',
        'url' => rv_env('SERVER_URL', 'https://achadosdoethan.com.br'),
        'timezone' => 'America/Sao_Paulo'
    ],
    
    // Configurações de segurança
    'security' => [
        'session_timeout' => 3600, // 1 hora
        'max_login_attempts' => 5,
        'lockout_duration' => 900, // 15 minutos
        'csrf_protection' => true,
        'force_https' => true
    ],
    
    // API ao vivo (status, rates, top 5). Dados de runtime ficam FORA do repositório.
    'live' => [
        'data_dir'      => rv_env('RAGNAVERSE_DATA', DIRECTORY_SEPARATOR === '\\' ? 'C:\\ragnaverse\\data' : '/var/lib/ragnaverse'),
        'rathena_dir'   => rv_env('RATHENA_DIR', DIRECTORY_SEPARATOR === '\\' ? 'C:\\rathena' : '/home/ragnarok/rathena'),
        'host'          => '127.0.0.1',
        'ports'         => ['login' => 6900, 'char' => 6121, 'map' => 5121],
        'cache_ttl'     => 10,                  // segundos
        'hidden_groups' => [2, 3, 4, 10, 99],   // grupos da equipe: nao aparecem no top 5
        // Personagem real nos campeoes e no ranking de MVP (zrenderer, instalado por ragnarok-vps/install-zrenderer.ps1).
        // Se o programa ou os arquivos do cliente nao existirem, o site usa o desenho simples.
        'zrenderer'     => [
            'exe'       => rv_env('RAGNAVERSE_ZRENDERER', DIRECTORY_SEPARATOR === '\\' ? 'C:\\ragnaverse\\zrenderer\\zrenderer.exe' : '/opt/zrenderer/zrenderer'),
            'resources' => rv_env('RAGNAVERSE_ZRENDERER_RES', DIRECTORY_SEPARATOR === '\\' ? 'C:\\ragnaverse\\zrenderer\\resources' : '/opt/zrenderer/resources'),
            'por_vez'   => 4,                   // no maximo 4 desenhos novos por consulta (os outros saem na proxima)
        ],
    ],

    // Configurações do FluxCP
    'fluxcp' => [
        'path' => rv_env('FLUXCP_PATH', '/var/www/html/fluxcp'),
        'theme' => 'ragnaverse',
        'enable_registration' => true,
        'enable_donation' => true,
        'enable_ranking' => true
    ]
];

// Configurar timezone
date_default_timezone_set($config['server']['timezone']);

// Configurar codificação
ini_set('default_charset', 'UTF-8');
mb_internal_encoding('UTF-8');

return $config;
?>
