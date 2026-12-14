// Gera os banners dos eventos (assets/eventos/<slug>.webp) a partir de cenas montadas com sprites do jogo.
// Uso, na raiz do repo:
//   python3 -m http.server 8765 &        (serve o repo: fontes do site e sprites desta pasta)
//   node tools/banners/gerar.js           (gera PNGs em tools/banners/saida/)
//   python3 tools/banners/webp.py         (converte para assets/eventos/*.webp)
// Sprites em tools/banners/sprites/<id>.png: tirados do painel do servidor (/fluxcp/data/monsters/<id>.gif).
// Os horarios NAO vao na imagem (ficam no HTML), para o banner nao ficar velho se a agenda mudar.
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');

const W = 960, H = 400;
const S = '/tools/banners/sprites/';
const J = '/assets/jogo/';

// m(id, x, base, escala, opcoes): sprite com o pe em (x, base), medido da esquerda e de baixo.
const m = (id, x, b, s, o = {}) => ({ id, x, b, s, ...o });
const it = (arq, x, b, s, o = {}) => ({ src: J + arq, x, b, s, ...o });

const CENAS = [
  { slug: 'poring-premiado', nome: 'Poring Premiado', sub: 'Ache o Poring verdadeiro',
    cor: ['#ff6fa8', '#ffb224'], extra: 'raios',
    spr: [
      m(1002, 520, 250, 1.6, { o: .55 }), m(1002, 600, 262, 1.5, { o: .5, f: 1 }), m(1002, 690, 255, 1.6, { o: .55 }), m(1002, 790, 262, 1.5, { o: .5, f: 1 }), m(1002, 875, 252, 1.6, { o: .55 }),
      m(1002, 560, 175, 2, { o: .8, f: 1 }), m(1002, 900, 170, 2, { o: .8 }), m(1002, 820, 120, 2.2, { f: 1 }),
      m(1002, 715, 70, 4.2, { glow: '#ffd36b' }),
      m(1002, 560, 60, 2.4), m(1002, 905, 50, 2.6, { f: 1 }),
      it('poring-coin.png', 640, 230, 2.2, { rot: -15 }), it('poring-coin.png', 805, 215, 1.8, { rot: 20 }), it('poring-coin.png', 860, 300, 1.5, { rot: -8 }),
    ] },
  { slug: 'dice', nome: 'Dice', sub: 'Escolha de 1 a 4. O último vence',
    cor: ['#9b6bff', '#38d9a0'], extra: 'dados',
    spr: [ m(1110, 735, 60, 3.6, { glow: '#b58cff' }), m(1063, 560, 55, 2.4), m(1002, 905, 55, 2.2, { f: 1 }) ] },
  { slug: 'corrida-dos-porings', nome: 'Corrida dos Porings', sub: 'Aposte no Poring mais rápido',
    cor: ['#5fd3ff', '#9dff7a'], extra: 'pistas',
    spr: [
      m(1096, 820, 262, 2.2, { rastro: 1 }), m(1031, 700, 196, 2.4, { rastro: 1 }), m(1002, 760, 128, 2.6, { rastro: 1 }), m(1242, 620, 58, 2.8, { rastro: 1 }), m(1113, 860, 58, 2.6, { rastro: 1 }),
    ] },
  { slug: 'sortudo', nome: 'Sortudo', sub: 'Abra o Baú da Sorte',
    cor: ['#ffb224', '#ff8a3d'], extra: 'raios',
    spr: [
      m(1191, 720, 70, 5.2, { glow: '#ffcf5a' }),
      it('moeda-ouro.png', 600, 250, 2.4, { rot: -20 }), it('moeda-prata.png', 850, 270, 2.2, { rot: 15 }), it('moeda-bronze.png', 560, 120, 2, { rot: 10 }),
      it('moeda-ouro.png', 900, 150, 2.6, { rot: -10 }), it('poring-coin.png', 680, 300, 2, { rot: 25 }), it('chiclete.png', 790, 320, 1.8, { rot: -25 }),
    ] },
  { slug: 'corrida-maluca', nome: 'Corrida Maluca', sub: 'Desvie das armadilhas e chegue primeiro',
    cor: ['#ff8a3d', '#ffe29a'], extra: 'faixas',
    spr: [ m(1019, 830, 60, 2.4, { rastro: 1 }), m(1049, 690, 70, 4, { rastro: 1 }), m(1049, 590, 160, 3, { rastro: 1, o: .9 }), m(1050, 905, 200, 2.6), m(1047, 520, 60, 2.6) ] },
  { slug: 'poring-bomba', nome: 'Poring Bomba', sub: 'Fuja das explosões por 5 rodadas',
    cor: ['#ff4d4d', '#ffb224'], extra: 'explosao',
    spr: [
      m(1904, 735, 110, 4.4, { glow: '#ff9a3d' }), m(1904, 585, 60, 2.6), m(1904, 875, 60, 2.6, { f: 1 }), m(1904, 860, 250, 2, { rot: 18 }),
      m(1002, 520, 210, 2, { f: 1, o: .9 }), m(1031, 910, 290, 1.6, { o: .8 }),
    ] },
  { slug: 'taro', nome: 'Tarô', sub: 'Tire uma carta e teste a sorte',
    cor: ['#7b6bff', '#d47bff'], extra: 'cartas',
    spr: [ m(1120, 735, 70, 3.8, { glow: '#c9a8ff', o: .95 }) ] },
  { slug: 'arena-de-caca', nome: 'Arena de Caça', sub: 'Cace, junte pontos, troque por itens',
    cor: ['#5fbf6a', '#ffb224'], extra: 'arena',
    spr: [ m(1023, 740, 60, 2.6, { glow: '#9be07a' }), m(1273, 600, 60, 2.2, { f: 1 }), m(1013, 895, 60, 2.2), m(1011, 525, 170, 2.2, { f: 1, o: .85 }), m(1179, 900, 200, 1.8, { o: .85 }) ] },
  { slug: 'mvp-vs-mvp', nome: 'MVP vs MVP', sub: 'Dois chefes na arena. Em quem você aposta?',
    cor: ['#ff4d4d', '#5f8bff'], extra: 'versus',
    spr: [ m(1039, 590, 50, 2.1, { glow: '#ff6b5b', f: 1 }), m(1087, 860, 45, 1.6, { glow: '#6b9bff' }) ] },
  { slug: 'devil-square', nome: 'Devil Square', sub: 'Sobreviva às ondas até os baús',
    cor: ['#d4243a', '#7b2bff'], extra: 'inferno',
    spr: [ m(1272, 750, 95, 2.1, { o: .6, glow: '#ff2b4a' }), m(1101, 610, 50, 3, { glow: '#ff6b5b', f: 1 }), m(1109, 860, 55, 3), m(1101, 900, 200, 1.8, { o: .8 }), m(1109, 520, 210, 1.9, { f: 1, o: .8 }) ] },
];

// Battleground: time azul = sprite com hue-rotate (o original e avermelhado); time vermelho = cor original.
const AZ = { hue: 220, sat: 1.4, glow: '#5fa8ff' }, VM = { glow: '#ff5b5b' };
const K = 'Battleground';
CENAS.push(
  { slug: 'bg-battleground', kick: 'Time contra time', nome: 'Battleground', sub: 'Oito modos de batalha. Entre com @joinbg',
    cor: ['#5f8bff', '#ff4d4d'], extra: 'times',
    spr: [ m(1911, 590, 70, .85, { ...AZ, hue: 190 }), m(1912, 905, 70, .85, VM),
      m(1219, 750, 40, 1.05, { glow: '#ffcf5a' }),
      m(1163, 640, 35, 1.6, { ...AZ, f: 1 }), m(1163, 860, 35, 1.6, VM) ] },
  { slug: 'bg-td', kick: K, nome: 'Team DeathMatch', sub: '50 vidas por time. Zere o adversário',
    cor: ['#5f8bff', '#ff4d4d'], extra: 'times-vs',
    spr: [ m(1268, 615, 50, 1.3, { ...AZ, f: 1 }), m(1163, 535, 170, 1.3, { ...AZ, f: 1, o: .85 }),
      m(1268, 870, 50, 1.3, VM), m(1163, 925, 170, 1.3, { ...VM, o: .85 }) ] },
  { slug: 'bg-dom', kick: K, nome: 'Domination', sub: 'Capture e segure as bases Norte, Central e Sul',
    cor: ['#ffb224', '#5f8bff'], extra: 'bases',
    spr: [ m(1911, 570, 115, .65, { ...AZ, hue: 190 }), m(1911, 740, 115, .75, { glow: '#ffcf5a', sat: .4 }), m(1912, 905, 115, .65, VM),
      m(1163, 640, 30, 1.4, { ...AZ, f: 1 }), m(1163, 830, 30, 1.4, VM) ] },
  { slug: 'bg-ctf', kick: K, nome: 'Capture the Flag', sub: 'Leve a bandeira inimiga até a sua base',
    cor: ['#5f8bff', '#ff4d4d'], extra: 'times',
    spr: [ m(1912, 890, 70, .9, VM), m(1911, 560, 70, .7, { ...AZ, hue: 190, o: .9 }),
      m(1251, 740, 45, 1.25, { ...AZ, rastro: 1 }), m(1163, 835, 40, 1.4, { ...VM, f: 1 }) ] },
  { slug: 'bg-cq', kick: K, nome: 'Conquest', sub: 'Pedras Guardiãs, portões e, por fim, o Emperium',
    cor: ['#ffb224', '#ff4d4d'], extra: 'castelo',
    spr: [ it('emperium.png', 770, 150, 4, { glow: '#ffe29a' }),
      m(1907, 640, 50, 1.3, { glow: '#c9a8ff' }), m(1907, 910, 50, 1.3, { glow: '#c9a8ff' }),
      m(1905, 705, 30, 1.05), m(1906, 840, 30, 1.05), m(1268, 575, 25, 1, { ...AZ, f: 1, o: .95 }) ] },
  { slug: 'bg-sc', kick: K, nome: 'Stone Control', sub: 'Controle mais pedras que o adversário',
    cor: ['#5f8bff', '#ff4d4d'], extra: 'times',
    spr: [ m(1914, 600, 80, 1.3, { glow: '#7fb8ff' }), m(1914, 520, 200, .95, { glow: '#7fb8ff', o: .8 }),
      m(1915, 880, 80, 1.3, { glow: '#ff7f7f' }), m(1915, 940, 210, .95, { glow: '#ff7f7f', o: .8 }),
      m(1907, 745, 150, 1.3, { glow: '#ffe29a' }), m(1163, 690, 35, 1.7, { ...AZ, f: 1, rastro: 1 }), m(1163, 800, 35, 1.7, { ...VM }) ] },
  { slug: 'bg-boss', kick: K, nome: 'Bossnia', sub: 'Proteja o seu guardião até o fim',
    cor: ['#ff4d4d', '#9b6bff'], extra: 'inferno',
    spr: [ m(1373, 845, 40, 1, { glow: '#bfc8ff' }), m(1039, 610, 40, 1.5, { glow: '#ff6b5b', f: 1 }),
      m(1912, 735, 150, .7, { glow: '#ffe29a', sat: .3 }) ] },
  { slug: 'bg-rush', kick: K, nome: 'Rush', sub: 'Quem quebrar o Emperium primeiro defende',
    cor: ['#ffb224', '#5f8bff'], extra: 'castelo',
    spr: [ it('emperium.png', 860, 110, 4, { glow: '#ffe29a' }),
      m(1251, 720, 40, 1.2, { ...AZ, rastro: 1 }), m(1219, 590, 35, .9, { ...VM, rastro: 1 }), m(1163, 680, 210, 1.2, { ...AZ, rastro: 1, o: .85 }) ] },
  { slug: 'bg-ti', kick: K, nome: 'Double Inferno', sub: 'Sacrifique as caveiras do inimigo no seu totem',
    cor: ['#ff6b2b', '#5f8bff'], extra: 'caveiras',
    spr: [ m(1192, 745, 60, 1.6, { glow: '#ff9a3d' }), m(1028, 590, 40, 1.7, { ...AZ, f: 1 }), m(1028, 900, 40, 1.7, VM) ] },
);

// Wiki: slug wiki-* (webp.py grava em assets/wiki/). Sem numeros que mudam (rates, precos): a arte nao envelhece.
// Download: slug dl-* (webp.py grava em assets/download/). Os passos (soArte) nao tem texto: ficam pequenos na pagina.
// Honestidade: o cliente ainda nao foi publicado, entao a arte nao diz "baixe agora".
CENAS.push(
  { slug: 'dl-cliente', kick: 'Download', nome: 'Cliente do RagnaVerse', sub: 'Pré-Renovação · versão 2022-04-06',
    cor: ['#5f8bff', '#ffb224'], extra: 'monitor',
    spr: [ m(1096, 905, 250, 1.9, { f: 1 }), m(1113, 520, 40, 2.2, { f: 1 }), m(1031, 900, 40, 2) ] },
  { slug: 'dl-baixe', soArte: 1, cor: ['#5f8bff', '#38d9a0'], extra: 'seta',
    spr: [ m(1002, 330, 60, 3.2, { f: 1 }), m(1113, 640, 60, 3) ] },
  { slug: 'dl-extraia', soArte: 1, cor: ['#ffb224', '#ff8a3d'], extra: 'raios',
    spr: [ m(1191, 480, 70, 4.6, { glow: '#ffcf5a' }), m(1002, 300, 210, 2.2, { rot: -15 }), m(1031, 660, 230, 2.2, { rot: 15, f: 1 }), m(1113, 560, 300, 1.8) ] },
  { slug: 'dl-abra', soArte: 1, cor: ['#38d9a0', '#5f8bff'], extra: 'janela',
    spr: [ m(1002, 480, 150, 2.8, { glow: '#ffe29a' }) ] },
  { slug: 'dl-entre', soArte: 1, cor: ['#ffb224', '#ff6fa8'], extra: 'login',
    spr: [ m(1096, 700, 120, 3, { f: 1 }), m(1002, 250, 50, 3) ] },
);

const KW = 'Wiki do RagnaVerse';
CENAS.push(
  { slug: 'wiki-comandos', kick: KW, nome: 'Comandos do jogador', sub: 'Tudo o que você pode digitar no chat',
    cor: ['#5fd3ff', '#ffb224'], extra: 'chat',
    spr: [ m(1063, 905, 40, 2.4, { f: 1 }), it('manual-de-combate.png', 880, 200, 3, { rot: 12, glow: '#ffe29a' }) ] },
  { slug: 'wiki-vip', kick: KW, nome: 'VIP', sub: 'Bônus e conforto. Opcional',
    cor: ['#ffb224', '#ff6fa8'], extra: 'raios',
    spr: [ it('coroa.png', 735, 170, 5.2, { glow: '#ffe29a' }), m(1096, 600, 50, 2.6, { f: 1 }), m(1090, 880, 50, 2.4),
      it('moeda-ouro.png', 560, 230, 1.8, { rot: -15 }), it('moeda-ouro.png', 910, 250, 2, { rot: 12 }) ] },
  { slug: 'wiki-servidor', kick: KW, nome: 'Ficha do servidor', sub: 'Modo, rates e mecânicas, lidos do servidor',
    cor: ['#5f8bff', '#ffb224'], extra: 'ficha',
    spr: [ it('emperium.png', 870, 120, 3.6, { glow: '#ffe29a' }), m(1002, 905, 40, 2.2, { f: 1 }) ] },
  { slug: 'wiki-upar', kick: KW, nome: 'Onde upar do 1 ao 99', sub: 'Os melhores mapas de cada faixa de nível',
    cor: ['#38d9a0', '#ffb224'], extra: 'escada',
    spr: [ m(1002, 530, 30, 1.8), m(1113, 630, 75, 1.9), m(1063, 730, 120, 1.8), m(1023, 830, 165, 1.1), m(1219, 920, 210, .5, { glow: '#ffcf5a' }) ] },
  { slug: 'wiki-rankings', kick: KW, nome: 'Rankings', sub: 'Quem está no topo do servidor',
    cor: ['#ffb224', '#5f8bff'], extra: 'podio',
    spr: [ m(1002, 735, 175, 2.6, { glow: '#ffd36b' }), m(1113, 610, 128, 2.2, { f: 1 }), m(1031, 860, 100, 2.2),
      it('coroa.png', 735, 285, 3, { glow: '#ffe29a' }) ] },
  { slug: 'wiki-pvp', kick: KW, nome: 'Arena PvP', sub: 'Entre com @arena e suba no ranking',
    cor: ['#ff4d4d', '#ffb224'], extra: 'versus',
    spr: [ m(1132, 600, 45, 1.5, { glow: '#ff6b5b', f: 1 }), m(1268, 875, 45, 1.4, { glow: '#ffb224' }) ] },
);

const extras = {
  raios: c => `<div class="raios" style="--c:${c[1]}"></div>`,
  dados: () => {
    const d = (x, y, r, n, s) => `<div class="dado" style="left:${x}px;top:${y}px;transform:rotate(${r}deg) scale(${s})">${'<i></i>'.repeat(n)}</div>`.replace('class="dado"', `class="dado d${n}"`);
    return d(560, 70, -14, 1, 1) + d(835, 50, 12, 2, .9) + d(600, 230, 8, 3, .8) + d(840, 200, -10, 4, 1.05);
  },
  pistas: () => [92, 160, 228, 296].map(y => `<div class="pista" style="top:${H - y}px"></div>`).join('') + '<div class="chegada"></div>',
  faixas: () => '<div class="barreira" style="left:470px;bottom:40px;transform:rotate(-6deg)"></div><div class="barreira" style="left:850px;bottom:250px;transform:rotate(8deg) scale(.6)"></div><div class="velocidade"></div>',
  explosao: () => '<div class="boom"></div><div class="boom b2"></div>',
  cartas: () => ['☀', '☾', '★'].map((s, i) => `<div class="carta" style="left:${575 + i * 112}px;transform:rotate(${(i - 1) * 14}deg) translateY(${i === 1 ? -22 : 0}px)"><b>${s}</b></div>`).join(''),
  arena: () => '<div class="alvo"></div>',
  versus: () => '<div class="vs">VS</div><div class="raio-vs"></div>',
  times: () => '<div class="lado az"></div><div class="lado vm"></div>',
  'times-vs': () => '<div class="lado az"></div><div class="lado vm"></div><div class="vs">VS</div><div class="raio-vs"></div>',
  bases: () => '<div class="lado az"></div><div class="lado vm"></div>' + [560, 735, 910].map(x => `<div class="base" style="left:${x}px"></div>`).join(''),
  castelo: () => '<div class="muralha"></div><div class="raios" style="--c:#ffd36b"></div>',
  caveiras: () => '<div class="fogo"></div>' + [[540, 250, '#7fb8ff'], [640, 300, '#7fb8ff'], [840, 290, '#ff7f7f'], [930, 230, '#ff7f7f'], [700, 200, '#7fb8ff']].map(([x, y, c]) => `<div class="cav" style="left:${x}px;top:${400 - y}px;--c:${c}">☠</div>`).join(''),
  chat: () => '<div class="chat">' + ['@eventos', '@joinbg', '@arena', '@mvpjoin'].map((c, i) => `<p style="--i:${i}"><b>${c}</b></p>`).join('') + '</div>',
  ficha: () => '<div class="ficha">' + ['Modo', 'Rates', 'Status', 'ASPD'].map((l, i) => `<p><span>${l}</span><i style="width:${[78, 92, 64, 70][i]}%"></i></p>`).join('') + '</div>',
  escada: () => [0, 1, 2, 3, 4].map(i => `<div class="degrau" style="left:${480 + i * 100}px;height:${30 + i * 45}px"></div>`).join('') + '<div class="seta-99">1 → 99</div>',
  podio: () => '<div class="podio p2"><b>2</b></div><div class="podio p1"><b>1</b></div><div class="podio p3"><b>3</b></div>',
  monitor: () => '<div class="monitor"><div class="tela"><img src="/assets/jogo/mob/1002.png"><img src="/assets/jogo/mob/1113.png"><img src="/assets/jogo/mob/1031.png"></div></div><div class="pe-monitor"></div>',
  seta: () => '<div class="seta-dl"></div><div class="barra"><i></i></div>',
  janela: () => '<div class="janela"><p class="jt">RagnaVerse</p><div class="btn-play">Jogar</div></div>',
  login: () => '<div class="login"><p class="jt">Entrar</p><i></i><i class="pw"></i><div class="btn-play">OK</div></div>',
  inferno: () => '<div class="fogo"></div>',
};

function sprite(p) {
  const src = p.src || S + p.id + '.png';
  const st = [`left:${p.x}px`, `bottom:${p.b}px`, `--s:${p.s}`, p.o ? `opacity:${p.o}` : '', p.glow ? `--g:${p.glow}` : '', p.hue != null ? `--h:${p.hue}deg` : '', p.sat ? `--sat:${p.sat}` : ''].filter(Boolean).join(';');
  const cls = ['spr', p.f ? 'flip' : '', p.glow ? 'glow' : '', p.rastro ? 'rastro' : '', p.src ? 'item' : ''].filter(Boolean).join(' ');
  return `<div class="${cls}" style="${st}"><img src="${src}" style="${p.rot ? `--r:${p.rot}deg` : ''}"></div>`;
}

function pagina(c, arte) {
  return `<!DOCTYPE html><html><head><meta charset="utf-8"><link rel="stylesheet" href="/css/fonts.css">
<style>
@font-face { font-family: 'Cinzel'; font-weight: 400 900; src: url(/assets/fonts/cinzel-latin.woff2) format('woff2'); }
* { box-sizing: border-box; margin: 0; }
body { width: ${W}px; height: ${H}px; overflow: hidden; background: #0a0f24; }
.b { position: relative; width: ${W}px; height: ${H}px; overflow: hidden;
  background:
    radial-gradient(520px 340px at 72% 46%, color-mix(in srgb, ${c.cor[0]} 34%, transparent), transparent 70%),
    radial-gradient(420px 260px at 92% 8%, color-mix(in srgb, ${c.cor[1]} 22%, transparent), transparent 70%),
    radial-gradient(700px 380px at 0% 100%, rgba(255,178,36,.10), transparent 70%),
    linear-gradient(180deg, #121a44 0%, #0b1130 60%, #080c22 100%); }
.estrelas { position: absolute; inset: 0; background-image:
  radial-gradient(1.4px 1.4px at 12% 18%, #fff8, transparent), radial-gradient(1.2px 1.2px at 28% 62%, #fff6, transparent),
  radial-gradient(1.6px 1.6px at 44% 12%, #fff9, transparent), radial-gradient(1.2px 1.2px at 58% 80%, #fff5, transparent),
  radial-gradient(1.4px 1.4px at 66% 22%, #fff8, transparent), radial-gradient(1.2px 1.2px at 81% 40%, #fff6, transparent),
  radial-gradient(1.6px 1.6px at 93% 70%, #fff8, transparent), radial-gradient(1.2px 1.2px at 6% 48%, #fff5, transparent),
  radial-gradient(1.3px 1.3px at 36% 34%, #fff6, transparent), radial-gradient(1.3px 1.3px at 75% 90%, #fff5, transparent); }
.chao { position: absolute; left: 380px; right: -40px; bottom: -70px; height: 170px; border-radius: 50%;
  background: radial-gradient(closest-side, color-mix(in srgb, ${c.cor[0]} 26%, transparent), transparent); }
.spr { position: absolute; transform: translateX(-50%); }
.spr img { display: block; image-rendering: pixelated; transform: scale(var(--s)) rotate(var(--r, 0deg)); transform-origin: 50% 100%;
  filter: hue-rotate(var(--h, 0deg)) saturate(var(--sat, 1)) drop-shadow(0 2px 2px rgba(0,0,0,.6)); }
.spr.flip img { transform: scaleX(-1) scale(var(--s)) rotate(var(--r, 0deg)); }
.spr.glow img { filter: hue-rotate(var(--h, 0deg)) saturate(var(--sat, 1)) drop-shadow(0 0 3px var(--g)) drop-shadow(0 2px 2px rgba(0,0,0,.6)); }
.spr:not(.item)::after { content: ''; position: absolute; left: 50%; bottom: -6px; width: calc(30px * var(--s)); height: calc(7px * var(--s));
  transform: translateX(-50%); border-radius: 50%; background: radial-gradient(closest-side, rgba(0,0,0,.55), transparent); z-index: -1; }
.spr.rastro::before { content: ''; position: absolute; right: 60%; bottom: calc(8px * var(--s)); width: calc(70px * var(--s)); height: calc(10px * var(--s));
  background: repeating-linear-gradient(180deg, rgba(255,255,255,.55) 0 2px, transparent 2px 6px);
  -webkit-mask: linear-gradient(90deg, transparent, #000); mask: linear-gradient(90deg, transparent, #000); opacity: .7; }
.titulo { position: absolute; left: 44px; bottom: 44px; max-width: 470px; z-index: 5; }
.kicker { font: 800 15px/1 'Bricolage Grotesque', sans-serif; letter-spacing: .22em; text-transform: uppercase; color: #ffb224; display: flex; align-items: center; gap: 12px; }
.kicker::before { content: ''; width: 34px; height: 2px; background: linear-gradient(90deg, transparent, #ffb224); }
h1 { font: 900 ${(c.nome || '').length > 14 ? 54 : (c.nome || '').length > 10 ? 58 : 66}px/1.02 'Cinzel', serif; margin: 14px 0 14px; letter-spacing: .01em;
  background: linear-gradient(180deg, #fff6dc 0%, #ffe29a 45%, #ffb224 100%); -webkit-background-clip: text; background-clip: text; color: transparent;
  filter: drop-shadow(0 3px 0 rgba(60,25,0,.85)) drop-shadow(0 0 18px rgba(255,178,36,.35)); }
.sub { font: 500 21px/1.3 'Figtree', sans-serif; color: #dfe6ff; text-shadow: 0 2px 6px rgba(0,0,0,.7); }
.veu { position: absolute; inset: 0; background: linear-gradient(90deg, rgba(8,12,34,.92) 0%, rgba(8,12,34,.7) 34%, transparent 56%); z-index: 4; pointer-events: none; }
.moldura { position: absolute; inset: 0; box-shadow: inset 0 0 0 1px rgba(255,198,82,.35), inset 0 0 90px rgba(0,0,0,.55); z-index: 6; }
.linha { position: absolute; left: 0; right: 0; bottom: 0; height: 3px; background: linear-gradient(90deg, transparent, rgba(255,198,82,.8) 30%, #ffe29a 50%, rgba(255,198,82,.8) 70%, transparent); z-index: 6; }
/* extras */
.raios { position: absolute; left: 735px; top: 210px; width: 900px; height: 900px; transform: translate(-50%, -50%);
  background: repeating-conic-gradient(from 0deg, color-mix(in srgb, var(--c) 22%, transparent) 0 6deg, transparent 6deg 18deg);
  -webkit-mask: radial-gradient(closest-side, #000 10%, transparent 70%); mask: radial-gradient(closest-side, #000 10%, transparent 70%); }
.dado { position: absolute; width: 74px; height: 74px; border-radius: 14px; background: linear-gradient(145deg, #fff, #d8dcf0);
  box-shadow: 0 8px 18px rgba(0,0,0,.5), inset 0 -5px 0 rgba(0,0,0,.12); display: grid; padding: 12px; gap: 6px; }
.dado i { width: 14px; height: 14px; border-radius: 50%; background: #c0283c; align-self: center; justify-self: center; }
.d1 { place-items: center; } .d1 i { width: 18px; height: 18px; }
.d2 { grid-template: 1fr 1fr / 1fr 1fr; } .d2 i:nth-child(1) { grid-area: 1/1; } .d2 i:nth-child(2) { grid-area: 2/2; }
.d3 { grid-template: repeat(3, 1fr) / repeat(3, 1fr); } .d3 i:nth-child(1) { grid-area: 1/1; } .d3 i:nth-child(2) { grid-area: 2/2; } .d3 i:nth-child(3) { grid-area: 3/3; }
.d4 { grid-template: 1fr 1fr / 1fr 1fr; }
.pista { position: absolute; left: 360px; right: 0; height: 2px; background: repeating-linear-gradient(90deg, rgba(255,255,255,.28) 0 26px, transparent 26px 44px); }
.chegada { position: absolute; right: 34px; top: 70px; bottom: 30px; width: 26px;
  background: repeating-conic-gradient(#fff 0 25%, #1a1f3a 0 50%) 0 0 / 13px 13px; box-shadow: 0 0 18px rgba(255,255,255,.35); opacity: .9; }
.barreira { position: absolute; width: 120px; height: 34px; border-radius: 6px; z-index: 1;
  background: repeating-linear-gradient(-45deg, #ffb224 0 14px, #1d1300 14px 28px); box-shadow: 0 6px 14px rgba(0,0,0,.5); }
.velocidade { position: absolute; left: 380px; right: 0; top: 60px; bottom: 60px;
  background: repeating-linear-gradient(180deg, transparent 0 22px, rgba(255,226,154,.16) 22px 24px); -webkit-mask: linear-gradient(90deg, transparent, #000 40%, transparent); mask: linear-gradient(90deg, transparent, #000 40%, transparent); }
.boom { position: absolute; left: 735px; top: 190px; width: 520px; height: 520px; transform: translate(-50%, -50%);
  background: radial-gradient(closest-side, #fff7c2 0%, #ffcf5a 18%, #ff7a2b 38%, rgba(255,60,40,.35) 58%, transparent 72%);
  -webkit-mask: repeating-conic-gradient(#000 0 9deg, rgba(0,0,0,.55) 9deg 18deg); mask: repeating-conic-gradient(#000 0 9deg, rgba(0,0,0,.55) 9deg 18deg); opacity: .85; }
.boom.b2 { width: 300px; height: 300px; left: 860px; top: 150px; opacity: .5; }
.carta { position: absolute; bottom: 120px; width: 112px; height: 170px; border-radius: 12px; transform-origin: 50% 120%;
  background: linear-gradient(160deg, #2b2470, #171245); border: 3px solid #ffd36b; box-shadow: 0 10px 24px rgba(0,0,0,.55), 0 0 26px rgba(201,168,255,.35), inset 0 0 0 6px rgba(255,211,107,.18);
  display: grid; place-items: center; }
.carta b { font: 400 58px/1 serif; color: #ffe29a; text-shadow: 0 0 14px rgba(255,211,107,.8); }
.alvo { position: absolute; left: 740px; top: 200px; width: 360px; height: 360px; transform: translate(-50%, -50%); border-radius: 50%;
  background: repeating-radial-gradient(circle, rgba(255,178,36,.20) 0 18px, transparent 18px 40px); -webkit-mask: radial-gradient(closest-side, #000 60%, transparent); mask: radial-gradient(closest-side, #000 60%, transparent); }
.vs { position: absolute; left: 728px; top: 110px; transform: translate(-50%, -50%) rotate(-8deg); z-index: 3;
  font: 900 92px/1 'Cinzel', serif; color: #fff2c4; -webkit-text-stroke: 3px #7a1d00;
  text-shadow: 0 0 22px #ff7a2b, 0 0 44px rgba(255,80,40,.7), 0 6px 0 #3a0d00; }
.raio-vs { position: absolute; left: 745px; top: 0; bottom: 0; width: 6px; transform: skewX(-12deg);
  background: linear-gradient(180deg, transparent, #ffe29a 30%, #fff 50%, #ffe29a 70%, transparent); box-shadow: 0 0 24px #ffb224; opacity: .55; }
.fogo { position: absolute; left: 340px; right: 0; bottom: -40px; height: 230px;
  background: radial-gradient(60px 120px at 10% 100%, rgba(255,80,40,.55), transparent 70%), radial-gradient(70px 150px at 30% 100%, rgba(255,120,40,.5), transparent 70%),
    radial-gradient(60px 130px at 52% 100%, rgba(255,70,40,.55), transparent 70%), radial-gradient(80px 160px at 74% 100%, rgba(255,130,40,.5), transparent 70%),
    radial-gradient(60px 120px at 94% 100%, rgba(255,70,40,.55), transparent 70%); filter: blur(4px); }
.lado { position: absolute; top: 0; bottom: 0; width: 360px; }
.lado.az { left: 400px; background: radial-gradient(300px 260px at 40% 60%, rgba(80,140,255,.30), transparent 70%); }
.lado.vm { right: 0; background: radial-gradient(300px 260px at 60% 60%, rgba(255,70,70,.30), transparent 70%); }
.base { position: absolute; bottom: 95px; width: 130px; height: 46px; transform: translateX(-50%); border-radius: 50%;
  border: 3px solid rgba(255,226,154,.55); box-shadow: 0 0 22px rgba(255,178,36,.45), inset 0 0 18px rgba(255,178,36,.35); }
.muralha { position: absolute; left: 420px; right: 0; bottom: 0; height: 120px; opacity: .55;
  background: linear-gradient(180deg, transparent 0 22px, #2a2350 22px), repeating-linear-gradient(90deg, #2a2350 0 36px, transparent 36px 60px);
  background-size: 100% 100%, 100% 22px; background-repeat: no-repeat; }
.cav { position: absolute; transform: translate(-50%, -50%); font: 400 54px/1 'DejaVu Sans', sans-serif; color: var(--c); z-index: 2;
  text-shadow: 0 0 14px var(--c), 0 0 30px var(--c), 0 3px 0 rgba(0,0,0,.6); }
.chat { position: absolute; left: 560px; top: 70px; width: 260px; padding: 14px 18px; border-radius: 14px; z-index: 3;
  background: rgba(8,12,34,.82); border: 1px solid rgba(95,211,255,.45); box-shadow: 0 14px 30px rgba(0,0,0,.5), 0 0 24px rgba(95,211,255,.2); }
.chat p { font: 700 24px/1.55 'DejaVu Sans Mono', monospace; color: #cfe9ff; }
.chat p::before { content: '> '; color: #5fd3ff; } .chat b { color: #ffc652; }
.ficha { position: absolute; left: 520px; top: 80px; width: 300px; padding: 18px 20px; border-radius: 14px; z-index: 3;
  background: rgba(8,12,34,.82); border: 1px solid rgba(255,198,82,.4); box-shadow: 0 14px 30px rgba(0,0,0,.5); display: grid; gap: 14px; }
.ficha p { display: grid; grid-template-columns: 70px 1fr; align-items: center; gap: 12px; font: 700 17px/1 'Figtree', sans-serif; color: #dfe6ff; }
.ficha i { display: block; height: 12px; border-radius: 6px; background: linear-gradient(90deg, #ffb224, #ffe29a); box-shadow: 0 0 10px rgba(255,178,36,.5); }
.degrau { position: absolute; bottom: 0; width: 100px; background: linear-gradient(180deg, #2b3a7a, #18204a); border-top: 3px solid #38d9a0; box-shadow: inset 0 0 0 1px rgba(160,180,255,.15); }
.seta-99 { position: absolute; left: 520px; top: 60px; font: 900 40px/1 'Cinzel', serif; color: #ffe29a; text-shadow: 0 0 16px rgba(255,178,36,.6), 0 3px 0 #3a1d00; }
.podio { position: absolute; bottom: 0; width: 130px; transform: translateX(-50%); background: linear-gradient(180deg, #2b3a7a, #141b42);
  border-top: 4px solid var(--c); display: grid; justify-items: center; padding-top: 10px; box-shadow: 0 0 30px rgba(0,0,0,.4); }
.podio b { font: 900 34px/1 'Cinzel', serif; color: var(--c); text-shadow: 0 0 12px var(--c); }
.p1 { left: 735px; height: 175px; --c: #ffd36b; } .p2 { left: 610px; height: 128px; --c: #d6deff; } .p3 { left: 860px; height: 100px; --c: #ff9a5b; }
.monitor { position: absolute; left: 545px; top: 60px; width: 300px; height: 200px; border-radius: 14px; padding: 12px; z-index: 2;
  background: linear-gradient(180deg, #2b3566, #161c3f); box-shadow: 0 18px 40px rgba(0,0,0,.55), 0 0 30px rgba(95,139,255,.3); }
.tela { width: 100%; height: 100%; border-radius: 8px; display: flex; align-items: flex-end; justify-content: space-around; padding-bottom: 18px;
  background: linear-gradient(180deg, #7ec8ff 0%, #bde4ff 55%, #6fbf5a 56%, #4f9a3e 100%); }
.tela img { image-rendering: pixelated; transform: scale(1.6); transform-origin: 50% 100%; }
.pe-monitor { position: absolute; left: 665px; top: 260px; width: 60px; height: 50px; background: linear-gradient(180deg, #232b58, #121735); z-index: 1;
  box-shadow: 0 0 0 1px rgba(160,180,255,.1); } .pe-monitor::after { content: ''; position: absolute; left: -40px; bottom: -8px; width: 140px; height: 12px; border-radius: 6px; background: #1b2350; }
.seta-dl { position: absolute; left: 480px; top: 40px; width: 120px; height: 190px; transform: translateX(-50%); z-index: 2;
  background: linear-gradient(180deg, #ffe29a, #ffb224); clip-path: polygon(30% 0, 70% 0, 70% 55%, 100% 55%, 50% 100%, 0 55%, 30% 55%);
  filter: drop-shadow(0 0 18px rgba(255,178,36,.7)); }
.barra { position: absolute; left: 240px; right: 240px; bottom: 40px; height: 22px; border-radius: 11px; background: rgba(8,12,34,.8); border: 1px solid rgba(255,198,82,.4); z-index: 2; }
.barra i { display: block; width: 68%; height: 100%; border-radius: 11px; background: linear-gradient(90deg, #38d9a0, #ffe29a); box-shadow: 0 0 14px rgba(56,217,160,.6); }
.janela, .login { position: absolute; left: 480px; top: 50px; transform: translateX(-50%); width: 420px; height: 290px; border-radius: 14px;
  background: linear-gradient(180deg, #1d2656, #10163a); border: 1px solid rgba(255,198,82,.4); box-shadow: 0 18px 40px rgba(0,0,0,.55); overflow: hidden; }
.jt { height: 44px; padding: 0 16px; display: flex; align-items: center; font: 800 20px/1 'Cinzel', serif; color: #ffe29a; background: linear-gradient(90deg, #2b3a7a, #1a2350); }
.btn-play { position: absolute; left: 50%; bottom: 26px; transform: translateX(-50%); padding: 12px 34px; border-radius: 10px; z-index: 3;
  font: 800 22px/1 'Bricolage Grotesque', sans-serif; color: #2a1600; background: linear-gradient(180deg, #ffe29a, #ffb224); box-shadow: 0 0 20px rgba(255,178,36,.6); }
.login i { display: block; margin: 30px auto 0; width: 280px; height: 34px; border-radius: 8px; background: rgba(255,255,255,.1); border: 1px solid rgba(160,180,255,.3); }
.login i.pw { margin-top: 16px; background: rgba(255,255,255,.1) radial-gradient(circle, #dfe6ff 3px, transparent 4px) 12px 50% / 18px 18px repeat-x; }
</style></head><body><div class="b">
<div class="estrelas"></div>${(extras[c.extra] || (() => ''))(c.cor)}<div class="chao"></div>
${c.spr.map(sprite).join('\n')}
${c.soArte ? '' : `<div class="veu"></div>
${arte ? '' : `<div class="titulo"><div class="kicker">${c.kick || 'Evento diário'}</div><h1>${c.nome}</h1><p class="sub">${c.sub}</p></div>`}`}
<div class="moldura"></div><div class="linha"></div>
</div></body></html>`;
}

(async () => {
  const saida = path.join(__dirname, 'saida');
  fs.mkdirSync(saida, { recursive: true });
  const so = process.argv.slice(2);
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: W, height: H }, deviceScaleFactor: 1 });
  // Duas versoes por cena: <slug>.png (com o titulo na imagem; usada no painel FluxCP) e <slug>-arte.png
  // (so a arte; no site o titulo vai por cima em HTML, legivel em qualquer tela).
  for (const c of CENAS) {
    if (so.length && !so.includes(c.slug)) continue;
    for (const arte of c.soArte ? [false] : [false, true]) {
      const nome = c.slug + (arte ? '-arte' : '');
      fs.writeFileSync(path.join(saida, nome + '.html'), pagina(c, arte));
      await p.goto('http://localhost:8765/tools/banners/saida/' + nome + '.html', { waitUntil: 'networkidle' });
      await p.evaluate(() => document.fonts.ready);
      // Nenhum monstro cortado: empurra para dentro da imagem o sprite que passar da borda (margem de 28px: o canto arredondado do cartao corta a borda).
      const movidos = await p.evaluate(([w, h]) => {
        let n = 0;
        document.querySelectorAll('.spr').forEach(el => {
          const r = el.querySelector('img').getBoundingClientRect();
          let dx = 0, dy = 0;
          if (r.left < 28) dx = 28 - r.left; else if (r.right > w - 28) dx = w - 28 - r.right;
          if (r.top < 16) dy = r.top - 16;
          if (dx || dy) { el.style.left = (parseFloat(el.style.left) + dx) + 'px'; el.style.bottom = (parseFloat(el.style.bottom) + dy) + 'px'; n++; }
        });
        return n;
      }, [W, H]);
      await p.screenshot({ path: path.join(saida, nome + '.png') });
      console.log('ok', nome, movidos ? `(${movidos} sprite(s) puxado(s) para dentro)` : '');
    }
  }
  await b.close();
})();
