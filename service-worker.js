/* Inventaire maison — service worker
 * Fonctionnement hors connexion complet.
 * Pour publier une mise à jour : incrémenter APP_VERSION ci-dessous
 * (et, idéalement, la constante APP_VERSION dans index.html).
 */
const APP_VERSION = "1.0.0";
const CACHE = "inventaire-maison-v" + APP_VERSION;

/* Chemins relatifs : fonctionne aussi bien à la racine d'un domaine
   que dans un sous-dossier GitHub Pages (/inventaire-maison/). */
const CORE = [
  "./",
  "./index.html",
  "./manifest.json",
  "./icons/icon-192.png",
  "./icons/icon-512.png",
  "./icons/icon-192-maskable.png",
  "./icons/icon-512-maskable.png",
  "./icons/apple-touch-icon.png",
  "./icons/favicon-32.png"
];

/* --- Installation : mise en cache du cœur de l'application --- */
self.addEventListener("install", event => {
  event.waitUntil(
    caches.open(CACHE)
      .then(cache => Promise.all(
        // addAll() échoue en bloc si une seule ressource manque : on tolère les absences.
        CORE.map(url => cache.add(new Request(url, { cache: "reload" })).catch(err =>
          console.warn("[SW] non mis en cache :", url, err)
        ))
      ))
      .then(() => self.skipWaiting())
  );
});

/* --- Activation : suppression des anciens caches --- */
self.addEventListener("activate", event => {
  event.waitUntil(
    caches.keys()
      .then(keys => Promise.all(
        keys.filter(k => k.startsWith("inventaire-maison-") && k !== CACHE)
            .map(k => caches.delete(k))
      ))
      .then(() => self.clients.claim())
  );
});

/* --- Mise à jour immédiate demandée par la page --- */
self.addEventListener("message", event => {
  if (event.data && event.data.type === "SKIP_WAITING") self.skipWaiting();
});

/* --- Interception des requêtes --- */
self.addEventListener("fetch", event => {
  const req = event.request;

  // On ne gère que les GET de même origine (pas de POST, pas de CDN externe).
  if (req.method !== "GET") return;
  let url;
  try { url = new URL(req.url); } catch (e) { return; }
  if (url.origin !== self.location.origin) return;

  const isDocument = req.mode === "navigate" || (req.headers.get("accept") || "").includes("text/html");

  if (isDocument) {
    /* Documents HTML : réseau d'abord (pour récupérer les mises à jour),
       repli sur le cache si hors connexion. */
    event.respondWith(
      fetch(req)
        .then(res => {
          const copy = res.clone();
          caches.open(CACHE).then(c => c.put(req, copy)).catch(() => {});
          return res;
        })
        .catch(() => caches.match(req)
          .then(hit => hit || caches.match("./index.html"))
          .then(hit => hit || new Response(
            "<!doctype html><meta charset=utf-8><h1>Hors connexion</h1><p>Ouvre l’application une fois en ligne pour l’installer.</p>",
            { headers: { "Content-Type": "text/html; charset=utf-8" } }
          ))
        )
    );
    return;
  }

  /* Autres ressources (icônes, manifest, splash…) : cache d'abord,
     puis rafraîchissement silencieux en arrière-plan. */
  event.respondWith(
    caches.match(req).then(hit => {
      const network = fetch(req)
        .then(res => {
          if (res && res.status === 200 && res.type === "basic") {
            const copy = res.clone();
            caches.open(CACHE).then(c => c.put(req, copy)).catch(() => {});
          }
          return res;
        })
        .catch(() => hit);
      return hit || network;
    })
  );
});
