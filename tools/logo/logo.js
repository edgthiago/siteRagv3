// Gera o logo do RagnaVerse (assets/logo.png) e os icones (assets/icon-*.png) a partir de SVG.
// Uso, na raiz do repo: python3 -m http.server 8765 &  e  node tools/logo/logo.js
// Estilo: letras serifadas douradas com contorno escuro (Cinzel, fonte do site) e um cristal com asas.
// Arte original (nao copia o logo oficial do jogo).
const { chromium } = require('playwright');
const path = require('path');
const raiz = path.join(__dirname, '..', '..');

const defs = `
<defs>
  <linearGradient id="ouro" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#fffbe8"/><stop offset=".38" stop-color="#ffe29a"/><stop offset=".55" stop-color="#ffb224"/>
    <stop offset=".8" stop-color="#e07e10"/><stop offset="1" stop-color="#a85508"/>
  </linearGradient>
  <linearGradient id="prata" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#ffffff"/><stop offset=".5" stop-color="#e3ebff"/><stop offset="1" stop-color="#9fb0e0"/>
  </linearGradient>
  <linearGradient id="pena" x1="0" y1="0" x2="1" y2="1">
    <stop offset="0" stop-color="#ffffff"/><stop offset=".55" stop-color="#fff1c8"/><stop offset="1" stop-color="#f0b44a"/>
  </linearGradient>
  <linearGradient id="cristalE" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffd36b"/><stop offset="1" stop-color="#e88a0c"/></linearGradient>
  <linearGradient id="cristalD" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffe9a8"/><stop offset="1" stop-color="#ffaa22"/></linearGradient>
  <radialGradient id="brilho"><stop offset="0" stop-color="#ffd36b" stop-opacity=".55"/><stop offset="1" stop-color="#ffd36b" stop-opacity="0"/></radialGradient>
  <filter id="sombra" x="-20%" y="-20%" width="140%" height="150%"><feDropShadow dx="0" dy="5" stdDeviation="4" flood-color="#000" flood-opacity=".55"/></filter>
</defs>`;

// Asa: penas em leque, desenhadas do ombro (0,0) para a esquerda; espelhada para a direita.
function asa() {
  const penas = [
    { r: 44, c: 150, l: 24 }, { r: 31, c: 158, l: 25 }, { r: 18, c: 148, l: 24 },
    { r: 5, c: 128, l: 22 }, { r: -8, c: 104, l: 20 }, { r: -21, c: 80, l: 18 },
  ];
  return penas.map(p => `<path transform="rotate(${p.r})" d="M0 0 C ${-p.c * .3} ${-p.l}, ${-p.c * .8} ${-p.l * 1.05}, ${-p.c} ${-p.l * .25} C ${-p.c * .8} ${p.l * .5}, ${-p.c * .3} ${p.l * .45}, 0 0 Z"
    fill="url(#pena)" stroke="#5a2d00" stroke-width="5" stroke-linejoin="round"/>`).reverse().join('');
}

// Emblema: cristal (a marca do RagnaVerse) entre duas asas. Centro em (0,0), cerca de 300 x 250.
function emblema() {
  return `<g filter="url(#sombra)">
    <circle r="120" fill="url(#brilho)"/>
    <g transform="translate(-26,-30)">${asa()}</g>
    <g transform="translate(26,-30) scale(-1,1)">${asa()}</g>
    <g stroke="#4a2200" stroke-width="6" stroke-linejoin="round">
      <polygon points="0,-112 -46,-42 0,118" fill="url(#cristalE)"/>
      <polygon points="0,-112 46,-42 0,118" fill="url(#cristalD)"/>
      <polygon points="-46,-42 0,-112 46,-42 0,-28" fill="#ffe9a8" stroke-width="4"/>
    </g>
    <polygon points="0,-104 -14,-48 0,-34" fill="#fffbe8" opacity=".9"/>
  </g>`;
}

// Texto: RAGNAVERSE em Cinzel, R e V maiores, ouro com contorno marrom-escuro e brilho.
function texto(x, base, tam) {
  const t = (s, cls) => `<tspan class="${cls}">${s}</tspan>`;
  const corpo = t('R', 'g') + t('AGNA', 'p') + t('V', 'g') + t('ERSE', 'p');
  return `<style>
    .txt { font-family: 'Cinzel'; font-weight: 900; letter-spacing: 2px; }
    .g { font-size: ${tam * 1.24}px; } .p { font-size: ${tam}px; }
  </style>
  <g filter="url(#sombra)">
    <text class="txt" x="${x}" y="${base}" fill="none" stroke="#2a1200" stroke-width="${tam * .14}" stroke-linejoin="round">${corpo}</text>
    <text class="txt" x="${x}" y="${base}" fill="url(#ouro)">${corpo}</text>
  </g>`;
}

const pagina = (w, h, svg) => `<!DOCTYPE html><html><head><meta charset="utf-8"><style>
@font-face { font-family: 'Cinzel'; font-weight: 400 900; src: url(/assets/fonts/cinzel-latin.woff2) format('woff2'); }
html, body { margin: 0; background: transparent; } svg { display: block; }
</style></head><body><svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}">${defs}${svg}</svg></body></html>`;

(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ deviceScaleFactor: 1 });
  const fazer = async (arq, w, h, svg, fundo) => {
    await p.setViewportSize({ width: w, height: h });
    await p.goto('http://localhost:8765/404-inexistente');
    await p.setContent(pagina(w, h, svg).replace("url(/assets", "url(http://localhost:8765/assets"));
    await p.evaluate(() => document.fonts.ready);
    await p.waitForTimeout(200);
    await p.screenshot({ path: path.resolve(raiz, arq), omitBackground: true });
    console.log('ok', arq);
  };
  // Logo horizontal 1540 x 294 (5,24:1, a mesma proporcao do logo anterior: o HTML continua com width=188 height=36)
  const logo = `<g transform="translate(168,158) scale(.86)">${emblema()}</g>${texto(345, 212, 138)}`;
  await fazer(process.argv[2] || 'assets/logo.png', 1540, 294, logo);
  // Icones: emblema sobre fundo azul-marinho arredondado (o 180, do iPhone, e quadrado: o proprio iOS arredonda)
  const icone = n => `<rect x="0" y="0" width="${n}" height="${n}" rx="${n === 180 ? 0 : n * .2}" fill="#0a0f24"/><rect x="${n * .02}" y="${n * .02}" width="${n * .96}" height="${n * .96}" rx="${n * .19}" fill="none" stroke="#ffb224" stroke-opacity=".35" stroke-width="${n * .012}"/>
    <g transform="translate(${n / 2},${n * .55}) scale(${n / 380})">${emblema()}</g>`;
  if (!process.argv[2]) {
    for (const n of [512, 192, 180, 32]) await fazer(`assets/icon-${n}.png`, n, n, icone(n), true);
  }
  await b.close();
})();
