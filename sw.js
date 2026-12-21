/**
 * Service Worker do RagnaVerse
 * - HTML, CSS e JS: rede primeiro (visitantes sempre recebem a versão nova; cache só como fallback offline).
 *   A busca na rede usa cache: 'no-cache' (pergunta ao servidor se mudou; se nao mudou, volta 304 e nao baixa de novo).
 *   Sem isso o navegador podia servir HTML/CSS velhos do proprio cache HTTP, porque o servidor nao manda Cache-Control.
 * - Imagens e fontes: cache primeiro
 * Ao alterar assets, incremente CACHE_NAME.
 */

const CACHE_NAME = 'ragnaverse-v74';
const ASSETS_TO_CACHE = [
  '/',
  '/index.html',
  '/css/v2.css',
  '/css/fonts.css',
  '/assets/fonts/bricolagegrotesque-a97232.woff2',
  '/assets/fonts/figtree-dab710.woff2',
  '/assets/fonts/cinzel-latin.woff2',
  '/js/site-config.js',
  '/js/v2.js',
  '/assets/logo-440.webp',
  '/assets/cta-midgard.webp',
  '/assets/slime.webp'
];

self.addEventListener('install', event => {
  event.waitUntil(
    caches.open(CACHE_NAME)
      .then(cache => Promise.allSettled(ASSETS_TO_CACHE.map(url => cache.add(url))))
  );
  self.skipWaiting();
});

self.addEventListener('fetch', event => {
  const req = event.request;
  if (req.method !== 'GET' || new URL(req.url).origin !== self.location.origin) return;

  if (new URL(req.url).pathname.startsWith('/api/')) return;
  const isCode = req.mode === 'navigate' || /\.(?:html|css|js)$/.test(new URL(req.url).pathname);
  if (isCode) {
    event.respondWith(
      fetch(req.url, { cache: 'no-cache', credentials: 'same-origin' })
        .then(res => {
          // Navegacao que foi redirecionada (ex.: /fluxcp -> /fluxcp/): manda o navegador para o endereco final
          if (res.redirected && req.mode === 'navigate') return Response.redirect(res.url, 302);
          if (!res.ok) return res;
          const copy = res.clone();
          caches.open(CACHE_NAME).then(c => c.put(req, copy));
          return res;
        })
        .catch(() => caches.match(req).then(hit => hit || Response.error()))
    );
  } else {
    event.respondWith(
      caches.match(req).then(hit => hit || fetch(req).then(res => {
        const copy = res.clone();
        caches.open(CACHE_NAME).then(c => c.put(req, copy));
        return res;
      }))
    );
  }
});

self.addEventListener('activate', event => {
  event.waitUntil(
    caches.keys().then(names => Promise.all(names.filter(n => n !== CACHE_NAME).map(n => caches.delete(n))))
  );
  self.clients.claim();
});
