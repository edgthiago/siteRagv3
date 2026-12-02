<?php
/**
 * Classe de integração com banco rAthena/FluxCP
 */

class RagnaDatabase {
    private $pdo;
    private $config;
    
    public function __construct($config) {
        $this->config = $config['db'];
        $this->connect();
    }
    
    private function connect() {
        try {
            $dsn = "mysql:host={$this->config['host']};port={$this->config['port']};dbname={$this->config['main_db']};charset={$this->config['charset']}";
            $this->pdo = new PDO($dsn, $this->config['username'], $this->config['password'], [
                PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                PDO::ATTR_EMULATE_PREPARES => false
            ]);
        } catch (PDOException $e) {
            error_log("Erro de conexão: " . $e->getMessage());
            throw new Exception("Erro de conexão com o banco de dados");
        }
    }
    
    /**
     * Verificar status do servidor
     */
    public function getServerStatus() {
        try {
            // Contar players online
            $stmt = $this->pdo->query("SELECT COUNT(*) as online_count FROM `char` WHERE `online` = 1");
            $online = $stmt->fetch()['online_count'];
            
            // Contar total de contas
            $stmt = $this->pdo->query("SELECT COUNT(*) as total_accounts FROM `login`");
            $accounts = $stmt->fetch()['total_accounts'];
            
            // Contar personagens
            $stmt = $this->pdo->query("SELECT COUNT(*) as total_chars FROM `char`");
            $chars = $stmt->fetch()['total_chars'];
            
            return [
                'online' => true,
                'players_online' => $online,
                'total_accounts' => $accounts,
                'total_characters' => $chars,
                'last_update' => date('Y-m-d H:i:s')
            ];
        } catch (Exception $e) {
            // Detalhe só no log do servidor; nunca expor SQL/estrutura ao cliente
            error_log("getServerStatus: " . $e->getMessage());
            return [
                'online' => false,
                'players_online' => 0,
                'total_accounts' => 0,
                'total_characters' => 0,
                'last_update' => date('Y-m-d H:i:s'),
                'error' => 'Status indisponível no momento'
            ];
        }
    }
    
    /**
     * Ranking de jogadores
     */
    public function getRanking($type = 'level', $limit = 50) {
        $validTypes = ['level', 'job', 'zeny'];
        if (!in_array($type, $validTypes)) {
            $type = 'level';
        }
        
        $orderBy = match($type) {
            'level' => 'base_level DESC, job_level DESC',
            'job' => 'job_level DESC, base_level DESC',
            'zeny' => 'zeny DESC'
        };
        
        $stmt = $this->pdo->prepare("
            SELECT 
                `name`, 
                `base_level`, 
                `job_level`, 
                `class`, 
                `zeny`,
                `guild_id`
            FROM `char` 
            WHERE `base_level` > 1 
            ORDER BY {$orderBy} 
            LIMIT ?
        ");
        
        $stmt->execute([$limit]);
        return $stmt->fetchAll();
    }
    
    /**
     * Autenticação de usuário
     */
    public function authenticateUser($username, $password) {
        $stmt = $this->pdo->prepare("
            SELECT `account_id`, `userid`, `user_pass`, `sex`, `email`, `last_ip`, `logincount`
            FROM `login` 
            WHERE `userid` = ? AND `state` = 0
        ");
        
        $stmt->execute([$username]);
        $user = $stmt->fetch();
        
        if (!$user) {
            return false;
        }
        
        // Verificar senha (rAthena usa MD5 por padrão, mas pode ser customizado)
        $hashedPassword = md5($password);
        if ($user['user_pass'] !== $hashedPassword) {
            return false;
        }
        
        // Atualizar último login
        $this->updateLastLogin($user['account_id']);
        
        return [
            'account_id' => $user['account_id'],
            'username' => $user['userid'],
            'email' => $user['email'],
            'sex' => $user['sex'],
            'login_count' => $user['logincount']
        ];
    }
    
    /**
     * Criar nova conta
     */
    public function createAccount($username, $password, $email, $sex = 'M') {
        try {
            // Verificar se usuário já existe
            $stmt = $this->pdo->prepare("SELECT `account_id` FROM `login` WHERE `userid` = ? OR `email` = ?");
            $stmt->execute([$username, $email]);
            
            if ($stmt->fetch()) {
                throw new Exception("Usuário ou email já cadastrado");
            }
            
            // Criar conta
            $hashedPassword = md5($password);
            $stmt = $this->pdo->prepare("
                INSERT INTO `login` (`userid`, `user_pass`, `email`, `sex`, `group_id`, `state`) 
                VALUES (?, ?, ?, ?, 0, 0)
            ");
            
            $stmt->execute([$username, $hashedPassword, $email, $sex]);
            return $this->pdo->lastInsertId();
            
        } catch (PDOException $e) {
            // Erro de banco: registra no log e devolve mensagem genérica
            error_log("createAccount: " . $e->getMessage());
            throw new Exception("Erro ao criar conta. Tente novamente mais tarde.");
        }
        // Outras Exception (ex.: "Usuário ou email já cadastrado") seguem com a mensagem original
    }
    
    private function updateLastLogin($accountId) {
        $stmt = $this->pdo->prepare("
            UPDATE `login` 
            SET `last_ip` = ?, `lastlogin` = NOW(), `logincount` = `logincount` + 1 
            WHERE `account_id` = ?
        ");
        $stmt->execute([$_SERVER['REMOTE_ADDR'] ?? '127.0.0.1', $accountId]);
    }
    
    /**
     * Notícias do website
     */
    public function getNews($limit = 10) {
        // Esta tabela pode precisar ser criada
        try {
            $stmt = $this->pdo->prepare("
                SELECT `id`, `title`, `content`, `author`, `created_at`, `image_url`
                FROM `website_news` 
                WHERE `active` = 1 
                ORDER BY `created_at` DESC 
                LIMIT ?
            ");
            $stmt->execute([$limit]);
            return $stmt->fetchAll();
        } catch (Exception $e) {
            // Retorna notícias padrão se tabela não existe
            return [
                [
                    'id' => 1,
                    'title' => 'Bem-vindo ao RagnaVerse!',
                    'content' => 'Servidor oficial online e funcionando!',
                    'author' => 'Admin',
                    'created_at' => date('Y-m-d H:i:s'),
                    'image_url' => null
                ]
            ];
        }
    }
}
?>
