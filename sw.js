/**
 * Service Worker Simples para RagnaVerse
 * Cache básico para performance
 */

const CACHE_NAME = 'ragnaverse-simple-v1.0';
const ASSETS_TO_CACHE = [
  '/',
  '/index.html',
  '/css/common.css',
  '/css/home.css',
  '/js/home.js',
  '/css/style.css',
  '/js/common.js',
  '/js/main.js',
  '/js/analytics.js',
  '/js/simple-notifications.js',
  '/assets/logo.png',
  '/assets/banner1.webp',
  '/assets/banner2.webp',
  '/assets/banner3.webp',
  '/assets/hero-bg.webp'
];

// Instalar e cachear
self.addEventListener('install', event => {
  event.waitUntil(
    caches.open(CACHE_NAME)
      .then(cache => cache.addAll(ASSETS_TO_CACHE))
      .catch(() => {}) // Falha silenciosa
  );
  self.skipWaiting();
});

// Servir do cache primeiro
self.addEventListener('fetch', event => {
  event.respondWith(
    caches.match(event.request)
      .then(response => response || fetch(event.request))
      .catch(() => {}) // Falha silenciosa
  );
});

// Limpar cache antigo
self.addEventListener('activate', event => {
  event.waitUntil(
    caches.keys().then(names => 
      Promise.all(
        names.map(name => 
          name !== CACHE_NAME ? caches.delete(name) : null
        )
      )
    )
  );
  self.clients.claim();
});
