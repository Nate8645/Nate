// OMNI Command Center service worker — minimal offline shell, NEVER caches API state.
const C = 'omni-v1';
const SHELL = ['dashboard.html', 'manifest.json'];
self.addEventListener('install', e => { self.skipWaiting(); e.waitUntil(caches.open(C).then(c => c.addAll(SHELL)).catch(()=>{})); });
self.addEventListener('activate', e => { e.waitUntil(caches.keys().then(k => Promise.all(k.filter(x=>x!==C).map(x=>caches.delete(x))))); });
self.addEventListener('fetch', e => {
  const u = new URL(e.request.url);
  if (u.pathname.includes('/api/')) return;              // live data: always network, never cache
  e.respondWith(caches.match(e.request).then(r => r || fetch(e.request)).catch(()=>caches.match('dashboard.html')));
});
