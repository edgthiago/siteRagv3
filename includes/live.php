<?php
/**
 * Dados ao vivo para a home: status dos servicos, contadores, recorde de online,
 * rates reais (lidas do rAthena) e top 5. Somente leitura.
 *
 * - Nunca expõe erro de banco: detalhes vao so para o log (error_log).
 * - Cache em arquivo por alguns segundos (config live.cache_ttl).
 * - O recorde de online e o cache ficam em live.data_dir, FORA do repositorio.
 */
require_once __DIR__ . '/jobs.php';

class RagnaLive {
    private $cfg;
    private $db;

    public function __construct(array $config) {
        $this->cfg = $config['live'];
        $this->db  = $config['db'];
    }

    /* ---------- infraestrutura ---------- */

    private function dataDir() {
        $dir = $this->cfg['data_dir'];
        if (!is_dir($dir)) { @mkdir($dir, 0775, true); }
        return is_dir($dir) && is_writable($dir) ? $dir : null;
    }

    /** Cache em arquivo: devolve o valor guardado se tiver menos de cache_ttl segundos. */
    private function cached($key, callable $fn) {
        $dir = $this->dataDir();
        $file = $dir ? $dir . DIRECTORY_SEPARATOR . 'cache-' . $key . '.json' : null;
        $ttl = (int) $this->cfg['cache_ttl'];
        if ($file && is_readable($file) && (time() - (int) @filemtime($file)) < $ttl) {
            $c = json_decode((string) @file_get_contents($file), true);
            if (is_array($c)) { return $c; }
        }
        $data = $fn();
        if ($file) {
            $tmp = $file . '.' . getmypid() . '.tmp';
            if (@file_put_contents($tmp, json_encode($data, JSON_UNESCAPED_UNICODE)) !== false) {
                if (!@rename($tmp, $file)) { @unlink($tmp); }
            }
        }
        return $data;
    }

    private function pdo() {
        $c = $this->db;
        $dsn = "mysql:host={$c['host']};port={$c['port']};dbname={$c['main_db']};charset={$c['charset']}";
        return new PDO($dsn, $c['username'], $c['password'], [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
            PDO::ATTR_TIMEOUT => 3,
        ]);
    }

    /* ---------- servicos (login / char / map) ---------- */

    private function services() {
        $out = [];
        foreach ($this->cfg['ports'] as $name => $port) {
            $s = @fsockopen($this->cfg['host'], (int) $port, $errno, $errstr, 0.5);
            $out[$name] = $s !== false;
            if ($s) { fclose($s); }
        }
        return $out;
    }

    /* ---------- recorde de online ---------- */

    private function peak($now) {
        $dir = $this->dataDir();
        if (!$dir) { return ['peak' => (int) $now, 'at' => null]; }
        $fh = @fopen($dir . DIRECTORY_SEPARATOR . 'online-peak.json', 'c+');
        if (!$fh) { return ['peak' => (int) $now, 'at' => null]; }
        flock($fh, LOCK_EX);
        $d = json_decode((string) stream_get_contents($fh), true);
        if (!is_array($d) || !isset($d['peak'])) { $d = ['peak' => 0, 'at' => null]; }
        if ($now > $d['peak']) {
            $d = ['peak' => (int) $now, 'at' => date('c')];
            ftruncate($fh, 0); rewind($fh); fwrite($fh, json_encode($d));
        }
        flock($fh, LOCK_UN); fclose($fh);
        return ['peak' => (int) $d['peak'], 'at' => $d['at']];
    }

    /* ---------- rates reais (conf do rAthena) ---------- */

    private function readConf($file, array &$into) {
        if (!is_readable($file)) { return false; }
        foreach (file($file, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES) as $line) {
            $line = trim($line);
            if ($line === '' || strpos($line, '//') === 0) { continue; }
            if (preg_match('/^([a-z_0-9]+)\s*:\s*(-?\d+)/i', $line, $m)) { $into[strtolower($m[1])] = (int) $m[2]; }
        }
        return true;
    }

    /**
     * Configuracao de batalha do rAthena: arquivos conf/battle/*.conf e, por cima, conf/import/battle_conf.txt
     * (o que o dono mudou). null se os arquivos principais nao existirem.
     */
    private $battle = false;
    private function battleConf() {
        if ($this->battle !== false) { return $this->battle; }
        $base = rtrim($this->cfg['rathena_dir'], '\\/') . DIRECTORY_SEPARATOR . 'conf' . DIRECTORY_SEPARATOR;
        $bat = $base . 'battle' . DIRECTORY_SEPARATOR;
        $v = [];
        $ok = $this->readConf($bat . 'exp.conf', $v) & $this->readConf($bat . 'drops.conf', $v);
        foreach (['player.conf', 'skill.conf', 'party.conf', 'pet.conf', 'homunc.conf', 'misc.conf'] as $f) { $this->readConf($bat . $f, $v); }
        $this->readConf($base . 'import' . DIRECTORY_SEPARATOR . 'battle_conf.txt', $v); // sobrescreve
        // party_share_level fica no inter_athena.conf (e no import\inter_conf.txt), nao nos arquivos de batalha
        $this->readConf($base . 'inter_athena.conf', $v);
        $this->readConf($base . 'import' . DIRECTORY_SEPARATOR . 'inter_conf.txt', $v);
        return $this->battle = $ok ? $v : null;
    }

    /** Rates como multiplicador (100 = 1x). null se nao der para ler os arquivos. */
    private function rates() {
        $v = $this->battleConf();
        if (!$v || !isset($v['base_exp_rate'], $v['job_exp_rate'])) { return null; }
        // Itens comuns, de cura, usaveis e equipamentos. Cartas ficam a parte (o dono limita a chance delas).
        $tipos = ['common', 'heal', 'use', 'equip'];
        $mesma = function ($sufixo) use ($v, $tipos) {
            $x = [];
            foreach ($tipos as $k) { if (isset($v['item_rate_' . $k . $sufixo])) { $x[] = $v['item_rate_' . $k . $sufixo]; } }
            return $x && count(array_unique($x)) === 1 ? $x[0] / 100 : null;   // null = varia por tipo de item
        };
        $mult = function ($k) use ($v) { return isset($v[$k]) ? $v[$k] / 100 : null; };
        return [
            'base' => $v['base_exp_rate'] / 100,
            'job'  => $v['job_exp_rate'] / 100,
            'drop' => $mesma(''),           // monstros comuns
            // Drop dos MVPs: item_rate_<tipo>_mvp (item_rate_mvp e outra coisa: o premio que vai direto para quem matou)
            'mvp'  => $mesma('_mvp'),
            'card' => $mult('item_rate_card'),          // multiplicador da carta de monstro comum
            'card_mvp' => $mult('item_rate_card_mvp'),  // multiplicador da carta de MVP
            'card_max' => isset($v['item_drop_card_max']) ? $v['item_drop_card_max'] / 100 : null, // teto, em %
        ];
    }

    /**
     * Mecanicas do servidor para a pagina Servidor: tudo lido da configuracao real (nada escrito a mao).
     * Cada valor vem null quando a chave nao existe nos arquivos.
     */
    public function info() {
        return $this->cached('info', function () {
            $v = $this->battleConf();
            if (!$v) { return ['available' => false]; }
            $g = function ($k) use ($v) { return isset($v[$k]) ? $v[$k] : null; };
            $pct = function ($k, $div) use ($g) { $x = $g($k); return $x === null ? null : $x / $div; };
            return [
                'available' => true,
                'rates' => $this->rates(),
                'max_parameter' => $g('max_parameter'),
                'max_aspd' => $g('max_aspd'),
                'castrate_dex_scale' => $g('castrate_dex_scale'),           // DEX para conjuracao instantanea
                'death_penalty_base' => $pct('death_penalty_base', 100),    // em %, 100 = 1%
                'death_penalty_job' => $pct('death_penalty_job', 100),
                'exp_bonus_attacker' => $g('exp_bonus_attacker'),           // % por atacante extra
                'exp_bonus_max_attacker' => $g('exp_bonus_max_attacker'),
                'party_share_level' => $g('party_share_level'),             // diferenca maxima de nivel para dividir EXP
                'party_even_share_bonus' => $g('party_even_share_bonus'),   // % por membro na divisao igual
                'mvp_exp_rate' => $pct('mvp_exp_rate', 100),               // multiplicador
                'quest_exp_rate' => $pct('quest_exp_rate', 100),
                'pet_catch_rate' => $pct('pet_catch_rate', 100),           // multiplicador da chance de domar
                'pet_friendly_rate' => $pct('pet_friendly_rate', 100),
                'homunculus_friendly_rate' => $pct('homunculus_friendly_rate', 100),
            ];
        });
    }

    /* ---------- personagem real (zrenderer) ---------- */

    private $spritesNovos = 0;

    private function spriteDir() {
        $dir = $this->dataDir();
        if (!$dir) { return null; }
        $s = $dir . DIRECTORY_SEPARATOR . 'sprites';
        if (!is_dir($s)) { @mkdir($s, 0775, true); }
        return is_dir($s) && is_writable($s) ? $s : null;
    }

    /** Nome do arquivo (hash) para um visual: muda so quando o visual muda. */
    public static function spriteHash(array $args) {
        return substr(sha1(json_encode($args)), 0, 20);
    }

    /**
     * URL da imagem do personagem como no jogo (em posicao de combate, olhando para frente), ou null.
     * Pose 32 = "pronto para atacar" virado para o sul: no Ragnarok a arma so aparece nessa pose e nos ataques;
     * parado (pose 0) o personagem guarda a arma.
     * Desenha com o zrenderer so quando o visual ainda nao tem imagem; falha fica marcada por 1 hora.
     */
    private function spriteUrl($job, array $look) {
        $z = isset($this->cfg['zrenderer']) ? $this->cfg['zrenderer'] : null;
        $dir = $this->spriteDir();
        if (!$z || !$dir) { return null; }
        $hg = array_values(array_filter([(int) ($look['head_top'] ?? 0), (int) ($look['head_mid'] ?? 0), (int) ($look['head_bottom'] ?? 0)]));
        $args = [
            'job' => (int) $job, 'gender' => (($look['sex'] ?? 'M') === 'F') ? 'female' : 'male',
            'head' => max(1, (int) ($look['hair'] ?? 1)), 'headgear' => implode(',', $hg),
            'garment' => (int) ($look['robe'] ?? 0), 'weapon' => (int) ($look['weapon'] ?? 0), 'shield' => (int) ($look['shield'] ?? 0),
            'bodyPalette' => ((int) ($look['clothes_color'] ?? 0)) ?: -1, 'headPalette' => ((int) ($look['hair_color'] ?? 0)) ?: -1,
            'action' => 32, // entra no hash: mudar a pose gera imagens novas
        ];
        $hash = self::spriteHash($args);
        $png = $dir . DIRECTORY_SEPARATOR . $hash . '.png';
        $url = '/api/?endpoint=sprite&h=' . $hash;
        if (is_file($png)) { return $url; }
        $fail = $png . '.falhou';
        if (is_file($fail) && time() - (int) @filemtime($fail) < 3600) { return null; }
        if (!is_file($z['exe']) || !is_dir($z['resources'])) { return null; }
        if ($this->spritesNovos >= (int) ($z['por_vez'] ?? 4)) { return null; }
        $this->spritesNovos++;

        $tmp = $dir . DIRECTORY_SEPARATOR . 'tmp-' . $hash . '-' . getmypid();
        @mkdir($tmp, 0775, true);
        $cmd = [$z['exe'], '--resourcepath=' . $z['resources'], '--outdir=' . $tmp,
            '--job=' . $args['job'], '--gender=' . $args['gender'], '--head=' . $args['head'],
            '--garment=' . $args['garment'], '--weapon=' . $args['weapon'], '--shield=' . $args['shield'],
            '--bodyPalette=' . $args['bodyPalette'], '--headPalette=' . $args['headPalette'],
            '--action=' . $args['action'], '--frame=0', '--headdir=straight', '--canvas=80x110+40+100', '--outputFormat=png', '--loglevel=error'];
        if ($args['headgear'] !== '') { $cmd[] = '--headgear=' . $args['headgear']; }
        // Alguns clientes nao trazem data\sprite\shadow.* (fica no data.grf/sprites.grf): sem ela o zrenderer
        // falha em todo personagem. A opcao so vale na linha de comando (no zrenderer.conf e ignorada).
        $sombra = $z['resources'] . DIRECTORY_SEPARATOR . 'data' . DIRECTORY_SEPARATOR . 'sprite' . DIRECTORY_SEPARATOR . 'shadow.act';
        if (!is_file($sombra)) { $cmd[] = '--enableShadow=false'; }
        $ok = $this->roda($cmd, dirname($z['exe']), 15);
        // o zrenderer grava em <outdir>\<job>\<job>-<frame>.png (subpasta por classe)
        $saida = $ok ? array_merge(glob($tmp . DIRECTORY_SEPARATOR . '*.png') ?: [], glob($tmp . DIRECTORY_SEPARATOR . '*' . DIRECTORY_SEPARATOR . '*.png') ?: []) : [];
        if ($saida && @rename($saida[0], $png)) {
            $this->limpa($tmp);
            return $url;
        }
        $this->limpa($tmp);
        @touch($fail);
        error_log('RagnaLive::sprite: zrenderer nao gerou a imagem (job ' . $args['job'] . ')');
        return null;
    }

    /** Roda um programa sem shell, com limite de tempo. true se terminou com codigo 0. */
    private function roda(array $cmd, $cwd, $limite) {
        $linha = implode(' ', array_map(function ($a) { return '"' . str_replace('"', '', $a) . '"'; }, $cmd));
        $nul = DIRECTORY_SEPARATOR === '\\' ? 'NUL' : '/dev/null';
        $p = @proc_open($linha, [0 => ['file', $nul, 'r'], 1 => ['file', $nul, 'w'], 2 => ['file', $nul, 'w']], $pipes, $cwd, null, ['bypass_shell' => true]);
        if (!is_resource($p)) { return false; }
        $fim = microtime(true) + $limite;
        do {
            $st = proc_get_status($p);
            if (!$st['running']) { proc_close($p); return $st['exitcode'] === 0; }
            usleep(100000);
        } while (microtime(true) < $fim);
        proc_terminate($p); proc_close($p);
        return false;
    }

    private function limpa($tmp) {
        foreach ((array) glob($tmp . DIRECTORY_SEPARATOR . '*') as $f) {
            if (is_dir($f)) { $this->limpa($f); } else { @unlink($f); }
        }
        @rmdir($tmp);
    }

    /** Entrega a imagem guardada (endpoint sprite). false se nao existir. */
    public function spriteFile($hash) {
        if (!preg_match('/^[a-f0-9]{20}$/', (string) $hash)) { return false; }
        $dir = $this->spriteDir();
        $png = $dir ? $dir . DIRECTORY_SEPARATOR . $hash . '.png' : null;
        return $png && is_file($png) ? $png : false;
    }

    /* ---------- icone do item (o mesmo do jogo) ---------- */

    /**
     * Caminho do PNG 24x24 do item, guardado em data_dir/icones/<id>.png.
     * Na primeira vez baixa o icone oficial (static.divine-pride.net, imagens do cliente oficial) e guarda:
     * o visitante nunca acessa o site de terceiros e cada item e baixado uma vez so.
     * So baixa itens que existem no item_db; se falhar, espera 1 dia para tentar de novo.
     */
    public function iconFile($id) {
        $id = (int) $id;
        if ($id < 1 || $id > 99999999) { return false; }
        $dir = $this->dataDir();
        if (!$dir) { return false; }
        $d = $dir . DIRECTORY_SEPARATOR . 'icones';
        if (!is_dir($d)) { @mkdir($d, 0775, true); }
        $png = $d . DIRECTORY_SEPARATOR . $id . '.png';
        if (is_file($png)) { return $png; }
        $falha = $d . DIRECTORY_SEPARATOR . $id . '.falhou';
        if (is_file($falha) && (time() - (int) @filemtime($falha)) < 86400) { return false; }
        try {
            $st = $this->pdo()->prepare('SELECT 1 FROM `item_db` WHERE `id` = ? LIMIT 1');
            $st->execute([$id]);
            if (!$st->fetchColumn()) { return false; }
        } catch (Throwable $e) {
            return false;
        }
        $bin = $this->baixar('https://static.divine-pride.net/images/items/item/' . $id . '.png');
        // icone de verdade: PNG de ate 32x32 (o "sem imagem" do site de origem tem 57x57)
        $dim = ($bin !== null && strlen($bin) >= 24) ? unpack('Nw/Nh', substr($bin, 16, 8)) : null;
        if ($bin === null || strlen($bin) > 65536 || substr($bin, 0, 8) !== "\x89PNG\r\n\x1a\n"
            || !$dim || $dim['w'] < 8 || $dim['w'] > 32 || $dim['h'] < 8 || $dim['h'] > 32) {
            @touch($falha);
            return false;
        }
        $tmp = $png . '.' . getmypid() . '.tmp';
        if (@file_put_contents($tmp, $bin) === false) { return false; }
        if (!@rename($tmp, $png)) { @unlink($tmp); return is_file($png) ? $png : false; }
        @unlink($falha);
        return $png;
    }

    private function baixar($url) {
        if (function_exists('curl_init')) {
            $ch = curl_init($url);
            curl_setopt_array($ch, [CURLOPT_RETURNTRANSFER => true, CURLOPT_FOLLOWLOCATION => true, CURLOPT_MAXREDIRS => 3,
                CURLOPT_CONNECTTIMEOUT => 3, CURLOPT_TIMEOUT => 6, CURLOPT_USERAGENT => 'RagnaVerse-site']);
            $bin = curl_exec($ch);
            $ok = $bin !== false && (int) curl_getinfo($ch, CURLINFO_HTTP_CODE) === 200;
            curl_close($ch);
            return $ok ? $bin : null;
        }
        if (ini_get('allow_url_fopen')) {
            $ctx = stream_context_create(['http' => ['timeout' => 6, 'user_agent' => 'RagnaVerse-site', 'ignore_errors' => false]]);
            $bin = @file_get_contents($url, false, $ctx);
            return $bin === false ? null : $bin;
        }
        return null;
    }

    /* ---------- endpoints ---------- */

    public function status() {
        return $this->cached('status', function () {
            $svc = $this->services();
            $up = !in_array(false, $svc, true);
            $out = [
                'online' => $up,
                'services' => $svc,
                'db_ok' => false,
                'players_online' => 0,
                'total_accounts' => 0,
                'total_characters' => 0,
                'total_guilds' => 0,
                'peak_online' => 0,
                'peak_at' => null,
                'rates' => $this->rates(),
                'server_time' => date('c'),
                'timezone' => date_default_timezone_get(),
            ];
            try {
                $row = $this->pdo()->query(
                    "SELECT (SELECT COUNT(*) FROM `char` WHERE `online` = 1) AS o,
                            (SELECT COUNT(*) FROM `login` WHERE `sex` <> 'S') AS a,
                            (SELECT COUNT(*) FROM `char`) AS c,
                            (SELECT COUNT(*) FROM `guild`) AS g"
                )->fetch();
                $out['db_ok'] = true;
                $out['players_online'] = $up ? (int) $row['o'] : 0; // se o jogo caiu, flags 'online' podem estar velhas
                $out['total_accounts'] = (int) $row['a'];
                $out['total_characters'] = (int) $row['c'];
                $out['total_guilds'] = (int) $row['g'];
                $p = $this->peak($out['players_online']);
                $out['peak_online'] = $p['peak'];
                $out['peak_at'] = $p['at'];
            } catch (Throwable $e) {
                error_log('RagnaLive::status: ' . $e->getMessage()); // detalhe so no log
            }
            return $out;
        });
    }

    /** Top 5 jogadores e guildas: so nomes de personagens/guildas, classe e nivel. */
    public function top() {
        return $this->cached('top', function () {
            $out = ['available' => false, 'players' => [], 'guilds' => []];
            try {
                $pdo = $this->pdo();
                $hidden = implode(',', array_map('intval', $this->cfg['hidden_groups']));
                $rows = $pdo->query(
                    "SELECT c.`name`, c.`class`, c.`base_level`, c.`job_level`
                       FROM `char` c JOIN `login` l ON l.`account_id` = c.`account_id`
                      WHERE l.`state` = 0 AND l.`group_id` NOT IN ($hidden)
                        AND c.`base_level` > 1 AND (c.`delete_date` IS NULL OR c.`delete_date` = 0)
                      ORDER BY c.`base_level` DESC, c.`base_exp` DESC, c.`job_level` DESC
                      LIMIT 5"
                )->fetchAll();
                foreach ($rows as $r) {
                    $out['players'][] = [
                        'name' => $r['name'],
                        'class' => rv_job_name($r['class']),
                        'level' => (int) $r['base_level'],
                        'job_level' => (int) $r['job_level'],
                    ];
                }
                $rows = $pdo->query(
                    "SELECT g.`name`, g.`guild_lv`,
                            (SELECT COUNT(*) FROM `char` c WHERE c.`guild_id` = g.`guild_id`) AS members
                       FROM `guild` g
                      ORDER BY g.`guild_lv` DESC, g.`exp` DESC
                      LIMIT 5"
                )->fetchAll();
                foreach ($rows as $r) {
                    $out['guilds'][] = ['name' => $r['name'], 'level' => (int) $r['guild_lv'], 'members' => (int) $r['members']];
                }
                $out['available'] = true;
            } catch (Throwable $e) {
                error_log('RagnaLive::top: ' . $e->getMessage());
            }
            return $out;
        });
    }
    /**
     * Ultimos drops raros (itens de MVP e cartas): so personagem, item, monstro e data.
     * Nunca devolve conta, IP ou grupo. Equipe fica de fora (live.hidden_groups).
     * MVP: tabela mvplog (exata). Cartas: picklog 'P' (jogador pegou) ligada ao 'M' (monstro soltou) do
     * mesmo item e mapa, ate 120 s antes. Vazio enquanto o rAthena nao tiver registrado nada.
     */
    /** Invasao de MVP: ultimas 10 invasoes + top 10 guerreiros (tabelas invasao_mvp_*). */
    public function invasao() {
        return $this->cached('invasao', function () {
            $out = ['available' => false, 'invasoes' => [], 'ranking' => []];
            try {
                $pdo = $this->pdo();
                $hidden = implode(',', array_map('intval', $this->cfg['hidden_groups']));
                $rows = $pdo->query("SELECT inicio, status, boss, jogadores, tempo_s, golpe_final FROM invasao_mvp_edicoes WHERE status <> 'cancelada' ORDER BY id DESC LIMIT 10")->fetchAll();
                foreach ($rows as $r) {
                    $out['invasoes'][] = [
                        'inicio' => date('c', strtotime($r['inicio'])), 'status' => $r['status'], 'boss' => $r['boss'],
                        'jogadores' => (int) $r['jogadores'], 'tempo_s' => $r['tempo_s'] === null ? null : (int) $r['tempo_s'],
                        'golpe_final' => $r['golpe_final'],
                    ];
                }
                $rows = $pdo->query(
                    "SELECT r.`nome`, r.`vitorias`, r.`golpes_finais`, r.`sobrevivencias`, r.`participacoes`
                       FROM `invasao_mvp_ranking` r
                       LEFT JOIN `login` l ON l.`account_id` = r.`account_id`
                      WHERE COALESCE(l.`group_id`, 0) NOT IN ($hidden)
                      ORDER BY r.`vitorias` DESC, r.`golpes_finais` DESC, r.`participacoes` ASC LIMIT 10"
                )->fetchAll();
                foreach ($rows as $r) {
                    $out['ranking'][] = ['nome' => $r['nome'], 'vitorias' => (int) $r['vitorias'], 'golpes_finais' => (int) $r['golpes_finais'],
                        'sobrevivencias' => (int) $r['sobrevivencias'], 'participacoes' => (int) $r['participacoes']];
                }
                $out['available'] = true;
            } catch (Throwable $e) {
                error_log('RagnaLive::invasao: ' . $e->getMessage());
            }
            return $out;
        });
    }

    /** Tesouro Perdido: ultimas 10 cacadas + top 10 cacadores (tabelas tesouro_*). */
    public function tesouro() {
        return $this->cached('tesouro', function () {
            $out = ['available' => false, 'cacadas' => [], 'ranking' => []];
            try {
                $pdo = $this->pdo();
                $hidden = implode(',', array_map('intval', $this->cfg['hidden_groups']));
                $rows = $pdo->query("SELECT inicio, status, mapa, tempo_s, achado_por, achadores FROM tesouro_edicoes WHERE status <> 'andamento' ORDER BY id DESC LIMIT 10")->fetchAll();
                foreach ($rows as $r) {
                    $out['cacadas'][] = [
                        'inicio' => date('c', strtotime($r['inicio'])), 'status' => $r['status'], 'mapa' => $r['mapa'],
                        'tempo_s' => $r['tempo_s'] === null ? null : (int) $r['tempo_s'],
                        'achado_por' => $r['achado_por'], 'achadores' => (int) $r['achadores'],
                    ];
                }
                $rows = $pdo->query(
                    "SELECT r.`nome`, r.`tesouros`, r.`premios`
                       FROM `tesouro_ranking` r
                       LEFT JOIN `login` l ON l.`account_id` = r.`account_id`
                      WHERE COALESCE(l.`group_id`, 0) NOT IN ($hidden)
                      ORDER BY r.`tesouros` DESC, r.`premios` DESC LIMIT 10"
                )->fetchAll();
                foreach ($rows as $r) {
                    $out['ranking'][] = ['nome' => $r['nome'], 'tesouros' => (int) $r['tesouros'], 'premios' => (int) $r['premios']];
                }
                $out['available'] = true;
            } catch (Throwable $e) {
                error_log('RagnaLive::tesouro: ' . $e->getMessage());
            }
            return $out;
        });
    }

    /** Ponto Quente: ultimas 10 disputas + top 10 reis (tabelas pontoquente_*). */
    public function pontoquente() {
        return $this->cached('pontoquente', function () {
            $out = ['available' => false, 'disputas' => [], 'ranking' => []];
            try {
                $pdo = $this->pdo();
                $hidden = implode(',', array_map('intval', $this->cfg['hidden_groups']));
                $rows = $pdo->query("SELECT inicio, status, mapa, jogadores, vencedor, pontos FROM pontoquente_edicoes WHERE status <> 'andamento' ORDER BY id DESC LIMIT 10")->fetchAll();
                foreach ($rows as $r) {
                    $out['disputas'][] = [
                        'inicio' => date('c', strtotime($r['inicio'])), 'status' => $r['status'], 'mapa' => $r['mapa'],
                        'jogadores' => (int) $r['jogadores'], 'vencedor' => $r['vencedor'],
                        'pontos' => $r['pontos'] === null ? null : (int) $r['pontos'],
                    ];
                }
                $rows = $pdo->query(
                    "SELECT r.`nome`, r.`vitorias`, r.`podios`, r.`participacoes`, r.`pontos_total`
                       FROM `pontoquente_ranking` r
                       LEFT JOIN `login` l ON l.`account_id` = r.`account_id`
                      WHERE COALESCE(l.`group_id`, 0) NOT IN ($hidden)
                      ORDER BY r.`vitorias` DESC, r.`podios` DESC, r.`pontos_total` DESC LIMIT 10"
                )->fetchAll();
                foreach ($rows as $r) {
                    $out['ranking'][] = ['nome' => $r['nome'], 'vitorias' => (int) $r['vitorias'], 'podios' => (int) $r['podios'],
                        'participacoes' => (int) $r['participacoes'], 'pontos_total' => (int) $r['pontos_total']];
                }
                $out['available'] = true;
            } catch (Throwable $e) {
                error_log('RagnaLive::pontoquente: ' . $e->getMessage());
            }
            return $out;
        });
    }

    /** Desafio Real: castelo da semana + dono, ultimos 10 desafios e top 10 guilds (tabelas castelo_real_*). */
    public function castelo() {
        return $this->cached('castelo', function () {
            $out = ['available' => false, 'castelo' => null, 'desafios' => [], 'ranking' => []];
            try {
                $pdo = $this->pdo();
                // ids de castelo da pre-renovacao (db/pre-re/castle_db.yml)
                $mapas = ['aldeg_cas01' => [0, 'Neuschwanstein'], 'aldeg_cas02' => [1, 'Hohenschwangau'], 'aldeg_cas03' => [2, 'Nuernberg'], 'aldeg_cas04' => [3, 'Wuerzburg'], 'aldeg_cas05' => [4, 'Rothenburg'],
                    'gefg_cas01' => [5, 'Repherion'], 'gefg_cas02' => [6, 'Eeyolbriggar'], 'gefg_cas03' => [7, 'Yesnelph'], 'gefg_cas04' => [8, 'Bergel'], 'gefg_cas05' => [9, 'Mersetzdeitz'],
                    'payg_cas01' => [10, 'Bright Arbor'], 'payg_cas02' => [11, 'Scarlet Palace'], 'payg_cas03' => [12, 'Holy Shadow'], 'payg_cas04' => [13, 'Sacred Altar'], 'payg_cas05' => [14, 'Bamboo Grove Hill'],
                    'prtg_cas01' => [15, 'Kriemhild'], 'prtg_cas02' => [16, 'Swanhild'], 'prtg_cas03' => [17, 'Fadhgridh'], 'prtg_cas04' => [18, 'Skoegul'], 'prtg_cas05' => [19, 'Gondul']];
                $mapa = 'prtg_cas01';
                $r = $pdo->query("SELECT `mapa` FROM `castelo_real_config` WHERE `id` = 1")->fetch();
                if ($r && isset($mapas[$r['mapa']])) $mapa = $r['mapa'];
                $st = $pdo->prepare("SELECT g.`name` FROM `guild_castle` c JOIN `guild` g ON g.`guild_id` = c.`guild_id` WHERE c.`castle_id` = ? AND c.`guild_id` > 0");
                $st->execute([$mapas[$mapa][0]]);
                $g = $st->fetch();
                $out['castelo'] = ['mapa' => $mapa, 'nome' => $mapas[$mapa][1], 'guild' => $g ? $g['name'] : null];
                $rows = $pdo->query("SELECT inicio, status, castelo, guild_nome, boss, jogadores, tempo_s FROM castelo_real_desafios WHERE status IN ('vitoria','derrota') ORDER BY id DESC LIMIT 10")->fetchAll();
                foreach ($rows as $r) {
                    $out['desafios'][] = [
                        'inicio' => date('c', strtotime($r['inicio'])), 'status' => $r['status'], 'castelo' => isset($mapas[$r['castelo']]) ? $mapas[$r['castelo']][1] : $r['castelo'],
                        'guild' => $r['guild_nome'], 'boss' => $r['boss'], 'jogadores' => (int) $r['jogadores'],
                        'tempo_s' => $r['tempo_s'] === null ? null : (int) $r['tempo_s'],
                    ];
                }
                $rows = $pdo->query("SELECT guild_nome, vitorias, derrotas, melhor_tempo_s FROM castelo_real_guilds ORDER BY vitorias DESC, derrotas ASC LIMIT 10")->fetchAll();
                foreach ($rows as $r) {
                    $out['ranking'][] = ['guild' => $r['guild_nome'], 'vitorias' => (int) $r['vitorias'], 'derrotas' => (int) $r['derrotas'],
                        'melhor_tempo_s' => $r['melhor_tempo_s'] === null ? null : (int) $r['melhor_tempo_s']];
                }
                $out['available'] = true;
            } catch (Throwable $e) {
                error_log('RagnaLive::castelo: ' . $e->getMessage());
            }
            return $out;
        });
    }

    /**
     * Ranking de MVP: periodo (mes), top 10 do mes com o visual do personagem, Hall da Fama
     * (top 3 do periodo anterior) e premios. Tabelas mvpladder / mvp_ranking_* (install-mvp-ranking.ps1).
     */
    public function mvp() {
        return $this->cached('mvp', function () {
            $out = ['available' => false, 'periodo' => null, 'ranking' => [], 'hall' => ['periodo' => null, 'top' => []]];
            try {
                $pdo = $this->pdo();
                $r = $pdo->query("SELECT `valor` FROM `mvp_ranking_meta` WHERE `chave` = 'periodo'")->fetch();
                $out['periodo'] = $r ? $r['valor'] : date('Y-m');
                // GM nao pontua no jogo, mas filtra pelo grupo tambem (mesma regra do top da home)
                $hidden = implode(',', array_map('intval', $this->cfg['hidden_groups']));
                $rows = $pdo->query(
                    "SELECT c.`name`, c.`class`, c.`base_level`, c.`sex`, c.`hair`, c.`hair_color`, c.`clothes_color`,
                            c.`head_top`, c.`head_mid`, c.`head_bottom`, c.`robe`, c.`weapon`, c.`shield`, g.`name` AS guild, SUM(m.`kills`) AS k,
                            (SELECT m2.`mob_id` FROM `mvpladder` m2 WHERE m2.`char_id` = c.`char_id` ORDER BY m2.`kills` DESC, m2.`ultima` DESC LIMIT 1) AS fav
                       FROM `mvpladder` m
                       JOIN `char` c ON c.`char_id` = m.`char_id`
                       JOIN `login` l ON l.`account_id` = c.`account_id`
                  LEFT JOIN `guild` g ON g.`guild_id` = c.`guild_id`
                      WHERE l.`group_id` NOT IN ($hidden)
                      GROUP BY c.`char_id`
                      ORDER BY k DESC, MAX(m.`ultima`) ASC
                      LIMIT 10"
                )->fetchAll();
                foreach ($rows as $i => $x) {
                    $look = ['sex' => $x['sex'], 'hair' => (int) $x['hair'], 'hair_color' => (int) $x['hair_color'], 'clothes_color' => (int) $x['clothes_color'],
                        'head_top' => (int) $x['head_top'], 'head_mid' => (int) $x['head_mid'], 'head_bottom' => (int) $x['head_bottom'], 'robe' => (int) $x['robe'],
                        'weapon' => (int) $x['weapon'], 'shield' => (int) $x['shield']];
                    $out['ranking'][] = [
                        'pos' => $i + 1, 'name' => $x['name'], 'class' => rv_job_name($x['class']), 'family' => rv_job_family($x['class']),
                        'level' => (int) $x['base_level'], 'guild' => $x['guild'], 'kills' => (int) $x['k'],
                        'fav' => $x['fav'] !== null ? (int) $x['fav'] : null, // MVP que ele mais matou no mes (id do monstro)
                        'look' => $look, 'img' => $i < 3 ? $this->spriteUrl($x['class'], $look) : null,
                    ];
                }
                $p = $pdo->query("SELECT `periodo` FROM `mvp_ranking_historico` ORDER BY `data` DESC LIMIT 1")->fetch();
                if ($p) {
                    $out['hall']['periodo'] = $p['periodo'];
                    // a foto do mes nao guarda arma/escudo: vem do personagem hoje (se ele ainda existir)
                    $st = $pdo->prepare("SELECT h.`posicao`, h.`nome`, h.`classe`, h.`sexo`, h.`cabelo`, h.`cor_cabelo`, h.`cor_roupa`, h.`topo`, h.`meio`, h.`baixo`, h.`robe`,
                                                h.`kills`, h.`premio`, COALESCE(c.`weapon`, 0) AS weapon, COALESCE(c.`shield`, 0) AS shield
                                           FROM `mvp_ranking_historico` h LEFT JOIN `char` c ON c.`char_id` = h.`char_id`
                                          WHERE h.`periodo` = ? ORDER BY h.`posicao`");
                    $st->execute([$p['periodo']]);
                    foreach ($st->fetchAll() as $x) {
                        $look = ['sex' => $x['sexo'], 'hair' => (int) $x['cabelo'], 'hair_color' => (int) $x['cor_cabelo'], 'clothes_color' => (int) $x['cor_roupa'],
                            'head_top' => (int) $x['topo'], 'head_mid' => (int) $x['meio'], 'head_bottom' => (int) $x['baixo'], 'robe' => (int) $x['robe'],
                            'weapon' => (int) $x['weapon'], 'shield' => (int) $x['shield']];
                        $out['hall']['top'][] = [
                            'pos' => (int) $x['posicao'], 'name' => $x['nome'], 'class' => rv_job_name($x['classe']), 'family' => rv_job_family($x['classe']),
                            'kills' => (int) $x['kills'], 'premio' => $x['premio'],
                            'look' => $look, 'img' => $this->spriteUrl($x['classe'], $look),
                        ];
                    }
                }
                $out['available'] = true;
            } catch (Throwable $e) {
                error_log('RagnaLive::mvp: ' . $e->getMessage());
            }
            return $out;
        });
    }

    /**
     * Ranking PvP (Arena PvP): periodo (mes), top 10 do mes com o visual, Hall da Fama (top 3 do periodo
     * anterior). Mesma ordem do jogo: vitorias, menos mortes, quem chegou primeiro.
     * Tabelas pvp_ranking / pvp_ranking_* (install-pvp-ranking.ps1); script server/npc/pvp_ranking.txt.
     */
    public function pvp() {
        return $this->cached('pvp', function () {
            $out = ['available' => false, 'periodo' => null, 'ranking' => [], 'hall' => ['periodo' => null, 'top' => []]];
            try {
                $pdo = $this->pdo();
                $r = $pdo->query("SELECT `valor` FROM `pvp_ranking_meta` WHERE `chave` = 'periodo'")->fetch();
                $out['periodo'] = $r ? $r['valor'] : date('Y-m');
                $hidden = implode(',', array_map('intval', $this->cfg['hidden_groups']));
                $rows = $pdo->query(
                    "SELECT c.`name`, c.`class`, c.`base_level`, c.`sex`, c.`hair`, c.`hair_color`, c.`clothes_color`,
                            c.`head_top`, c.`head_mid`, c.`head_bottom`, c.`robe`, c.`weapon`, c.`shield`, g.`name` AS guild,
                            p.`kills`, p.`mortes`, p.`seq_max`
                       FROM `pvp_ranking` p
                       JOIN `char` c ON c.`char_id` = p.`char_id`
                       JOIN `login` l ON l.`account_id` = c.`account_id`
                  LEFT JOIN `guild` g ON g.`guild_id` = c.`guild_id`
                      WHERE l.`group_id` NOT IN ($hidden) AND p.`kills` > 0
                      ORDER BY p.`kills` DESC, p.`mortes` ASC, p.`ultima` ASC
                      LIMIT 10"
                )->fetchAll();
                foreach ($rows as $i => $x) {
                    $look = ['sex' => $x['sex'], 'hair' => (int) $x['hair'], 'hair_color' => (int) $x['hair_color'], 'clothes_color' => (int) $x['clothes_color'],
                        'head_top' => (int) $x['head_top'], 'head_mid' => (int) $x['head_mid'], 'head_bottom' => (int) $x['head_bottom'], 'robe' => (int) $x['robe'],
                        'weapon' => (int) $x['weapon'], 'shield' => (int) $x['shield']];
                    $out['ranking'][] = [
                        'pos' => $i + 1, 'name' => $x['name'], 'class' => rv_job_name($x['class']), 'family' => rv_job_family($x['class']),
                        'level' => (int) $x['base_level'], 'guild' => $x['guild'], 'kills' => (int) $x['kills'],
                        'mortes' => (int) $x['mortes'], 'seq_max' => (int) $x['seq_max'],
                        // boneco do personagem (zrenderer) so no podio, igual ao Ranking de MVP
                        'look' => $look, 'img' => $i < 3 ? $this->spriteUrl($x['class'], $look) : null,
                    ];
                }
                $p = $pdo->query("SELECT `periodo` FROM `pvp_ranking_historico` ORDER BY `data` DESC LIMIT 1")->fetch();
                if ($p) {
                    $out['hall']['periodo'] = $p['periodo'];
                    // a foto do mes nao guarda arma/escudo: vem do personagem hoje (se ele ainda existir)
                    $st = $pdo->prepare("SELECT h.`posicao`, h.`nome`, h.`classe`, h.`sexo`, h.`cabelo`, h.`cor_cabelo`, h.`cor_roupa`, h.`topo`, h.`meio`, h.`baixo`, h.`robe`,
                                                h.`kills`, h.`mortes`, h.`premio`, COALESCE(c.`weapon`, 0) AS weapon, COALESCE(c.`shield`, 0) AS shield
                                           FROM `pvp_ranking_historico` h LEFT JOIN `char` c ON c.`char_id` = h.`char_id`
                                          WHERE h.`periodo` = ? ORDER BY h.`posicao`");
                    $st->execute([$p['periodo']]);
                    foreach ($st->fetchAll() as $x) {
                        $look = ['sex' => $x['sexo'], 'hair' => (int) $x['cabelo'], 'hair_color' => (int) $x['cor_cabelo'], 'clothes_color' => (int) $x['cor_roupa'],
                            'head_top' => (int) $x['topo'], 'head_mid' => (int) $x['meio'], 'head_bottom' => (int) $x['baixo'], 'robe' => (int) $x['robe'],
                            'weapon' => (int) $x['weapon'], 'shield' => (int) $x['shield']];
                        $out['hall']['top'][] = [
                            'pos' => (int) $x['posicao'], 'name' => $x['nome'], 'class' => rv_job_name($x['classe']), 'family' => rv_job_family($x['classe']),
                            'kills' => (int) $x['kills'], 'mortes' => (int) $x['mortes'], 'premio' => $x['premio'],
                            'look' => $look, 'img' => $this->spriteUrl($x['classe'], $look),
                        ];
                    }
                }
                $out['available'] = true;
            } catch (Throwable $e) {
                error_log('RagnaLive::pvp: ' . $e->getMessage());
            }
            return $out;
        });
    }

    /**
     * Destaques da home e do rodape: zeny em circulacao (soma do zeny dos personagens de jogadores)
     * e os campeoes (1o do Ranking de MVP do mes e 1o da Battleground por pontos), com o visual para o desenho.
     * Cada parte falha sozinha: se a tabela da BG nao existir, so o campeao da BG fica vazio.
     */
    public function destaques() {
        return $this->cached('destaques', function () {
            $out = ['zeny' => null, 'campeoes' => ['mvp' => null, 'bg' => null]];
            $hidden = implode(',', array_map('intval', $this->cfg['hidden_groups']));
            try {
                $pdo = $this->pdo();
                $r = $pdo->query(
                    "SELECT COALESCE(SUM(c.`zeny`), 0) AS z
                       FROM `char` c JOIN `login` l ON l.`account_id` = c.`account_id`
                      WHERE l.`group_id` NOT IN ($hidden)"
                )->fetch();
                $out['zeny'] = (int) $r['z'];
            } catch (Throwable $e) {
                error_log('RagnaLive::destaques zeny: ' . $e->getMessage());
                return $out;
            }
            $m = $this->mvp();
            if (!empty($m['ranking'][0])) { $out['campeoes']['mvp'] = $m['ranking'][0] + ['periodo' => $m['periodo']]; }
            try {
                $x = $pdo->query(
                    "SELECT c.`name`, c.`class`, c.`base_level`, c.`sex`, c.`hair`, c.`hair_color`, c.`clothes_color`,
                            c.`head_top`, c.`head_mid`, c.`head_bottom`, c.`robe`, c.`weapon`, c.`shield`, g.`name` AS guild,
                            cb.`points`, cb.`win`, cb.`lost`, cb.`tie`
                       FROM `char_bg` cb
                       JOIN `char` c ON c.`char_id` = cb.`char_id`
                       JOIN `login` l ON l.`account_id` = c.`account_id`
                  LEFT JOIN `guild` g ON g.`guild_id` = c.`guild_id`
                      WHERE l.`group_id` NOT IN ($hidden) AND (cb.`win` + cb.`lost` + cb.`tie`) > 0
                      ORDER BY cb.`points` DESC, cb.`win` DESC
                      LIMIT 1"
                )->fetch();
                if ($x) {
                    $look = ['sex' => $x['sex'], 'hair' => (int) $x['hair'], 'hair_color' => (int) $x['hair_color'], 'clothes_color' => (int) $x['clothes_color'],
                        'head_top' => (int) $x['head_top'], 'head_mid' => (int) $x['head_mid'], 'head_bottom' => (int) $x['head_bottom'], 'robe' => (int) $x['robe'],
                        'weapon' => (int) $x['weapon'], 'shield' => (int) $x['shield']];
                    $out['campeoes']['bg'] = [
                        'name' => $x['name'], 'class' => rv_job_name($x['class']), 'family' => rv_job_family($x['class']),
                        'level' => (int) $x['base_level'], 'guild' => $x['guild'],
                        'points' => (int) $x['points'], 'win' => (int) $x['win'], 'lost' => (int) $x['lost'], 'tie' => (int) $x['tie'],
                        'look' => $look, 'img' => $this->spriteUrl($x['class'], $look),
                    ];
                }
            } catch (Throwable $e) {
                error_log('RagnaLive::destaques bg: ' . $e->getMessage());
            }
            return $out;
        });
    }

    /**
     * Rankings da pagina rankings.html. tipo: nivel (com filtro de familia de classe), classes, ricos, corrida.
     * Sempre sem a equipe (live.hidden_groups), sem contas banidas e sem personagens apagados.
     * Nunca devolve conta, IP ou grupo: so nome do personagem, classe, guild e o numero do ranking.
     */
    public function rankings($tipo, $familia = '') {
        $tipos = ['nivel', 'classes', 'ricos', 'corrida'];
        if (!in_array($tipo, $tipos, true)) { $tipo = 'nivel'; }
        $fams = rv_job_families();
        if (!isset($fams[$familia])) { $familia = ''; }
        return $this->cached('rk-' . $tipo . ($familia ? '-' . $familia : ''), function () use ($tipo, $familia, $fams) {
            $out = ['available' => false, 'tipo' => $tipo, 'rows' => []];
            $hidden = implode(',', array_map('intval', $this->cfg['hidden_groups']));
            $base = "FROM `char` c JOIN `login` l ON l.`account_id` = c.`account_id`
                LEFT JOIN `guild` g ON g.`guild_id` = c.`guild_id`
                WHERE l.`state` = 0 AND l.`group_id` NOT IN ($hidden) AND (c.`delete_date` IS NULL OR c.`delete_date` = 0)";
            try {
                $pdo = $this->pdo();
                if ($tipo === 'nivel') {
                    $f = $familia ? ' AND c.`class` IN (' . implode(',', array_map('intval', $fams[$familia])) . ')' : '';
                    $rows = $pdo->query("SELECT c.`name`, c.`class`, c.`base_level`, c.`job_level`, g.`name` AS guild $base AND c.`base_level` > 1 $f
                        ORDER BY c.`base_level` DESC, c.`base_exp` DESC, c.`job_level` DESC, c.`job_exp` DESC LIMIT 50")->fetchAll();
                    foreach ($rows as $r) {
                        $out['rows'][] = ['name' => $r['name'], 'class' => rv_job_name($r['class']), 'level' => (int) $r['base_level'],
                            'job_level' => (int) $r['job_level'], 'guild' => $r['guild']];
                    }
                } elseif ($tipo === 'classes') {
                    // so personagens que sairam do nivel 1 (evita contar quem criou e nunca jogou)
                    $rows = $pdo->query("SELECT c.`class`, COUNT(*) AS n $base AND c.`base_level` > 1 GROUP BY c.`class`")->fetchAll();
                    $soma = [];
                    foreach ($rows as $r) { $n = rv_job_name($r['class']); $soma[$n] = ($soma[$n] ?? 0) + (int) $r['n']; }
                    arsort($soma);
                    foreach ($soma as $n => $q) { $out['rows'][] = ['class' => $n, 'count' => $q]; }
                } elseif ($tipo === 'ricos') {
                    $rows = $pdo->query("SELECT c.`name`, c.`class`, c.`base_level`, c.`zeny`, g.`name` AS guild $base AND c.`zeny` > 0
                        ORDER BY c.`zeny` DESC LIMIT 20")->fetchAll();
                    foreach ($rows as $r) {
                        $out['rows'][] = ['name' => $r['name'], 'class' => rv_job_name($r['class']), 'level' => (int) $r['base_level'],
                            'zeny' => (int) $r['zeny'], 'guild' => $r['guild']];
                    }
                } else {
                    // Corrida ao 99: tabela gravada pelo NPC server/npc/corrida99.txt. Sem a tabela: available = false e ligado = false.
                    $out['ligado'] = false;
                    $t = $pdo->query("SHOW TABLES LIKE 'corrida99'")->fetch();
                    if (!$t) { $out['available'] = true; return $out; }
                    $out['ligado'] = true;
                    $rows = $pdo->query("SELECT c.`name`, k.`classe`, k.`tipo`, k.`data`, g.`name` AS guild
                        FROM `corrida99` k JOIN `char` c ON c.`char_id` = k.`char_id` JOIN `login` l ON l.`account_id` = c.`account_id`
                        LEFT JOIN `guild` g ON g.`guild_id` = c.`guild_id`
                        WHERE l.`group_id` NOT IN ($hidden)
                        ORDER BY k.`data` ASC LIMIT 100")->fetchAll();
                    foreach ($rows as $r) {
                        $out['rows'][] = ['name' => $r['name'], 'class' => rv_job_name($r['classe']), 'tipo' => $r['tipo'],
                            'at' => date('c', strtotime($r['data'])), 'guild' => $r['guild']];
                    }
                }
                $out['available'] = true;
            } catch (Throwable $e) {
                error_log('RagnaLive::rankings ' . $tipo . ': ' . $e->getMessage());
            }
            return $out;
        });
    }

    /**
     * Chance real de um drop, na escala do rAthena (10000 = 100%): chance do mob_db x rate do tipo do item,
     * com o minimo e o maximo da configuracao. Mesma escolha de rate do map-server (mob.cpp): cura, usavel,
     * equipamento, carta ou comum; e a variante _boss / _mvp conforme o monstro.
     */
    private function dropChance(array $conf, $base, $itemType, $mvp, $boss) {
        $t = strtolower((string) $itemType);
        if ($t === 'healing') { $k = 'heal'; }
        elseif ($t === 'usable' || $t === 'cash') { $k = 'use'; }
        elseif ($t === 'weapon' || $t === 'armor' || $t === 'petarmor' || $t === 'shadowgear') { $k = 'equip'; }
        elseif ($t === 'card') { $k = 'card'; }
        else { $k = 'common'; }
        $suf = $mvp ? '_mvp' : ($boss ? '_boss' : '');
        $rate = isset($conf["item_rate_$k$suf"]) ? (int) $conf["item_rate_$k$suf"] : 100;
        $min = isset($conf["item_drop_{$k}_min"]) ? (int) $conf["item_drop_{$k}_min"] : 1;
        $max = isset($conf["item_drop_{$k}_max"]) ? (int) $conf["item_drop_{$k}_max"] : 10000;
        return max($min, min($max, (int) floor($base * $rate / 100)));
    }

    public function drops($limit = 5) {
        $limit = max(1, min(20, (int) $limit));
        return $this->cached('drops' . $limit, function () use ($limit) {
            $out = ['available' => false, 'drops' => []];
            try {
                $pdo = $this->pdo();
                $hidden = implode(',', array_map('intval', $this->cfg['hidden_groups']));
                // "Raro" = chance REAL de ate 1%: a chance do mob_db multiplicada pela rate do servidor (lida da configuracao
                // do rAthena). Vale para o premio de MVP e para qualquer item que o monstro solta (equipamentos, etc.).
                // Cartas entram sempre. A mesma regra esta no painel: ragnarok-vps/fluxcp-fase2/modules/drops/index.php.
                $bc = $this->battleConf();
                $mvpRate = ($bc && isset($bc['item_rate_mvp'])) ? (int) $bc['item_rate_mvp'] : 100;
                $raroMax = 100;   // 1%, na escala do rAthena (10000 = 100%)
                $rows = $pdo->query(
                    "SELECT m.`mvp_date` AS dt, c.`name` AS char_name, i.`id` AS item_id, i.`name_english` AS item_name, mo.`name_english` AS mob_name, 'MVP' AS kind
                       FROM `mvplog` m
                       JOIN `char` c ON c.`char_id` = m.`kill_char_id`
                       JOIN `login` l ON l.`account_id` = c.`account_id`
                       JOIN `item_db` i ON i.`id` = m.`prize`
                       JOIN `mob_db` mo ON mo.`id` = m.`monster_id`
                      WHERE m.`prize` > 0 AND l.`group_id` NOT IN ($hidden)
                        AND (CASE WHEN mo.`mvpdrop1_item` = i.`name_aegis` THEN mo.`mvpdrop1_rate`
                                  WHEN mo.`mvpdrop2_item` = i.`name_aegis` THEN mo.`mvpdrop2_rate`
                                  WHEN mo.`mvpdrop3_item` = i.`name_aegis` THEN mo.`mvpdrop3_rate` END) * $mvpRate / 100 <= $raroMax
                      ORDER BY m.`mvp_date` DESC LIMIT $limit"
                )->fetchAll();
                $cards = $pdo->query(
                    "SELECT p.`time` AS dt, c.`name` AS char_name, i.`id` AS item_id, i.`name_english` AS item_name,
                            (SELECT mo.`name_english` FROM `picklog` d JOIN `mob_db` mo ON mo.`id` = d.`char_id`
                              WHERE d.`type` = 'M' AND d.`nameid` = p.`nameid` AND d.`map` = p.`map`
                                AND d.`time` <= p.`time` AND d.`time` >= p.`time` - INTERVAL 120 SECOND
                              ORDER BY d.`time` DESC LIMIT 1) AS mob_name,
                            'Carta' AS kind
                       FROM `picklog` p
                       JOIN `item_db` i ON i.`id` = p.`nameid` AND i.`type` = 'Card'
                       JOIN `char` c ON c.`char_id` = p.`char_id`
                       JOIN `login` l ON l.`account_id` = c.`account_id`
                      WHERE p.`type` = 'P' AND p.`amount` > 0 AND l.`group_id` NOT IN ($hidden)
                      ORDER BY p.`time` DESC LIMIT $limit"
                )->fetchAll();
                foreach ($cards as $r) { if ($r['mob_name']) { $rows[] = $r; } }   // so quando da para saber o monstro

                // Itens raros que nao sao carta (equipamentos etc.): o log do jogo so grava itens cuja melhor chance de drop
                // e baixa (log_filter 2048 + rare_items_log). Aqui entra so o que caiu de um monstro com chance real <= $raroMax.
                $itens = $pdo->query(
                    "SELECT p.`time` AS dt, c.`name` AS char_name, i.`id` AS item_id, i.`name_english` AS item_name,
                            i.`name_aegis` AS aegis, i.`type` AS item_type,
                            (SELECT d.`char_id` FROM `picklog` d
                              WHERE d.`type` = 'M' AND d.`nameid` = p.`nameid` AND d.`map` = p.`map`
                                AND d.`time` <= p.`time` AND d.`time` >= p.`time` - INTERVAL 120 SECOND
                              ORDER BY d.`time` DESC LIMIT 1) AS mob_id
                       FROM `picklog` p
                       JOIN `item_db` i ON i.`id` = p.`nameid` AND i.`type` <> 'Card'
                       JOIN `char` c ON c.`char_id` = p.`char_id`
                       JOIN `login` l ON l.`account_id` = c.`account_id`
                      WHERE p.`type` = 'P' AND p.`amount` > 0 AND l.`group_id` NOT IN ($hidden)
                      ORDER BY p.`time` DESC LIMIT 300"
                )->fetchAll();
                $mobIds = [];
                foreach ($itens as $r) { if ($r['mob_id']) { $mobIds[(int) $r['mob_id']] = true; } }
                $mobs = [];
                if ($mobIds) {
                    foreach ($pdo->query("SELECT * FROM `mob_db` WHERE `id` IN (" . implode(',', array_keys($mobIds)) . ")")->fetchAll() as $m) { $mobs[(int) $m['id']] = $m; }
                }
                foreach ($itens as $r) {
                    $m = $r['mob_id'] && isset($mobs[(int) $r['mob_id']]) ? $mobs[(int) $r['mob_id']] : null;
                    if (!$m) { continue; }
                    $base = 0;   // chance do mob_db deste item neste monstro (a maior, se aparecer em mais de uma posicao)
                    for ($n = 1; $n <= 10; $n++) {
                        if (isset($m["drop{$n}_item"]) && $m["drop{$n}_item"] === $r['aegis']) { $base = max($base, (int) $m["drop{$n}_rate"]); }
                    }
                    if ($base < 1) { continue; }
                    $ehMvp = !empty($m['mode_mvp']) || (int) ($m['mvp_exp'] ?? 0) > 0;
                    $ehBoss = isset($m['class']) && strcasecmp((string) $m['class'], 'Boss') === 0;
                    if ($this->dropChance($bc ?: [], $base, $r['item_type'], $ehMvp, $ehBoss) > $raroMax) { continue; }
                    $r['mob_name'] = $m['name_english'];
                    $r['kind'] = in_array(strtolower((string) $r['item_type']), ['weapon', 'armor', 'shadowgear'], true) ? 'Equipamento' : 'Item';
                    $rows[] = $r;
                }
                usort($rows, function ($a, $b) { return strcmp($b['dt'], $a['dt']); });
                foreach (array_slice($rows, 0, $limit) as $r) {
                    $out['drops'][] = [
                        'character' => $r['char_name'],
                        'item' => $r['item_name'],
                        'item_id' => (int) $r['item_id'],
                        'monster' => $r['mob_name'],
                        'kind' => $r['kind'],
                        'at' => date('c', strtotime($r['dt'])),
                    ];
                }
                $out['available'] = true;
            } catch (Throwable $e) {
                error_log('RagnaLive::drops: ' . $e->getMessage());
            }
            return $out;
        });
    }

}
