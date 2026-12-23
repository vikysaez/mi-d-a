// Guarda la app en el móvil para que abra sin conexión.
const V='midia-v10';
const SHELL=['./','index.html','config.js','supabase.js','manifest.webmanifest','icon.svg','icon-180.png','icon-192.png','icon-512.png','zxing.js'];
self.addEventListener('install',e=>{e.waitUntil(caches.open(V).then(c=>c.addAll(SHELL)).then(()=>self.skipWaiting()))});
self.addEventListener('activate',e=>{e.waitUntil(caches.keys().then(ks=>Promise.all(ks.filter(k=>k!==V).map(k=>caches.delete(k)))).then(()=>self.clients.claim()))});
self.addEventListener('fetch',e=>{
  const r=e.request,u=new URL(r.url);
  if(r.method!=='GET')return;
  const same=u.origin===location.origin,font=/fonts\.(googleapis|gstatic)\.com$/.test(u.hostname);
  if(!same&&!font)return; // datos de Supabase: siempre por red
  // Primero la red (para recibir actualizaciones), si no hay conexión, lo guardado.
  e.respondWith(fetch(same?new Request(r.url,{cache:'no-store'}):r).then(res=>{if(res.ok||res.type==='opaque'){const cp=res.clone();caches.open(V).then(c=>c.put(r,cp))}return res})
    .catch(()=>caches.match(r,{ignoreSearch:true}).then(m=>m||(r.mode==='navigate'?caches.match('index.html'):undefined))));
});
