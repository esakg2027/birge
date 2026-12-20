const CACHE='birge-shell-v4';const ASSETS=['/','/manifest.webmanifest','/birge-icon.svg'];
self.addEventListener('install',e=>{self.skipWaiting();e.waitUntil(caches.open(CACHE).then(c=>c.addAll(ASSETS)))});
self.addEventListener('activate',e=>e.waitUntil(caches.keys().then(keys=>Promise.all(keys.filter(k=>k!==CACHE).map(k=>caches.delete(k)))).then(()=>self.clients.claim())));
self.addEventListener('fetch',e=>{
 const u=new URL(e.request.url);
 if(e.request.method!=='GET'||u.origin!==location.origin)return;
 // Pages: network first so a new deploy (incl. security fixes) reaches users at once; cache only as offline fallback.
 if(e.request.mode==='navigate'){
  e.respondWith(fetch(e.request).then(r=>{if(r.ok){const copy=r.clone();caches.open(CACHE).then(c=>c.put('/',copy))}return r}).catch(()=>caches.match('/')));
  return;
 }
 // Other same-origin files: serve cache instantly, refresh it in the background.
 e.respondWith(caches.match(e.request).then(cached=>{
  const net=fetch(e.request).then(r=>{if(r.ok){const copy=r.clone();caches.open(CACHE).then(c=>c.put(e.request,copy))}return r}).catch(()=>cached);
  if(cached){e.waitUntil(net.catch(()=>{}));return cached}
  return net;
 }));
});
