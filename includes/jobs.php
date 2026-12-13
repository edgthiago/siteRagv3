<?php
/**
 * Nomes das classes (job id do rAthena, pre-renovacao) em portugues.
 * Ids fora da lista caem em "Aventureiro".
 */
function rv_job_name($id) {
    static $jobs = [
        0 => 'Aprendiz', 1 => 'Espadachim', 2 => 'Mago', 3 => 'Arqueiro', 4 => 'Noviço', 5 => 'Mercador', 6 => 'Gatuno',
        7 => 'Cavaleiro', 8 => 'Sacerdote', 9 => 'Bruxo', 10 => 'Ferreiro', 11 => 'Caçador', 12 => 'Assassino', 13 => 'Cavaleiro',
        14 => 'Templário', 15 => 'Monge', 16 => 'Sábio', 17 => 'Arruaceiro', 18 => 'Alquimista', 19 => 'Bardo', 20 => 'Odalisca',
        21 => 'Templário', 23 => 'Super Aprendiz', 24 => 'Artilheiro', 25 => 'Ninja',
        4001 => 'Aprendiz', 4002 => 'Espadachim', 4003 => 'Mago', 4004 => 'Arqueiro', 4005 => 'Noviço', 4006 => 'Mercador', 4007 => 'Gatuno',
        4008 => 'Lorde', 4009 => 'Sumo Sacerdote', 4010 => 'Arquimago', 4011 => 'Mestre-Ferreiro', 4012 => 'Atirador de Elite',
        4013 => 'Algoz', 4014 => 'Lorde', 4015 => 'Paladino', 4016 => 'Mestre', 4017 => 'Professor', 4018 => 'Desordeiro',
        4019 => 'Criador', 4020 => 'Menestrel', 4021 => 'Cigana', 4022 => 'Paladino',
        4023 => 'Bebê', 4024 => 'Bebê Espadachim', 4025 => 'Bebê Mago', 4026 => 'Bebê Arqueiro', 4027 => 'Bebê Noviço',
        4028 => 'Bebê Mercador', 4029 => 'Bebê Gatuno', 4030 => 'Bebê Cavaleiro', 4031 => 'Bebê Sacerdote', 4032 => 'Bebê Bruxo',
        4033 => 'Bebê Ferreiro', 4034 => 'Bebê Caçador', 4035 => 'Bebê Assassino', 4036 => 'Bebê Cavaleiro', 4037 => 'Bebê Templário',
        4038 => 'Bebê Monge', 4039 => 'Bebê Sábio', 4040 => 'Bebê Arruaceiro', 4041 => 'Bebê Alquimista', 4042 => 'Bebê Bardo',
        4043 => 'Bebê Odalisca', 4044 => 'Bebê Templário', 4045 => 'Super Bebê',
        4046 => 'Taekwon', 4047 => 'Gladiador Estelar', 4048 => 'Gladiador Estelar', 4049 => 'Ligador de Almas',
    ];
    return $jobs[(int) $id] ?? 'Aventureiro';
}

/** Familia visual da classe (para o desenho do personagem no site): novice, sword, mage, archer, acolyte, merchant, thief, special. */
function rv_job_family($id) {
    $fam = rv_job_families();
    foreach ($fam as $name => $ids) { if (in_array((int) $id, $ids, true)) { return $name; } }
    return 'novice';
}

/** Ids de classe por familia (aprendiz = novice: 0, 4001, 4023). */
function rv_job_families() {
    static $fam = [
        'sword' => [1, 7, 13, 14, 21, 4002, 4008, 4014, 4015, 4022, 4024, 4030, 4036, 4037, 4044],
        'mage' => [2, 9, 16, 4003, 4010, 4017, 4025, 4032, 4039],
        'archer' => [3, 11, 19, 20, 4004, 4012, 4020, 4021, 4026, 4034, 4042, 4043],
        'acolyte' => [4, 8, 15, 4005, 4009, 4016, 4027, 4031, 4038],
        'merchant' => [5, 10, 18, 4006, 4011, 4019, 4028, 4033, 4041],
        'thief' => [6, 12, 17, 4007, 4013, 4018, 4029, 4035, 4040],
        'special' => [23, 24, 25, 4046, 4047, 4048, 4049],
        'novice' => [0, 4001, 4023, 4045],
    ];
    return $fam;
}
