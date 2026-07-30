# 🏠 Inventaire maison

Application web installable (PWA) pour suivre le contenu des congélateurs et de la cave à vin.
Aucun serveur, aucun compte, aucune dépendance externe : **tout tient dans un dossier de fichiers statiques**, et les données restent sur l'appareil.

- **URL une fois déployé** : https://alxsparker.github.io/inventaire-maison/
- **Version** : 1.0.0 (affichée en bas de l'application)

---

## Sommaire

1. [Ce que contient le dépôt](#1-ce-que-contient-le-dépôt)
2. [Déployer sur GitHub Pages](#2-déployer-sur-github-pages)
3. [Installer sur iPhone](#3-installer-sur-iphone)
4. [Mettre à jour l'application](#4-mettre-à-jour-lapplication)
5. [Import / export des données](#5-import--export-des-données)
6. [Comment les données sont stockées](#6-comment-les-données-sont-stockées)
7. [Dépannage](#7-dépannage)

---

## 1. Ce que contient le dépôt

```
/
├── index.html          Application complète (interface + logique + données initiales)
├── manifest.json       Déclaration PWA : nom, icônes, couleurs, mode plein écran
├── service-worker.js   Cache hors connexion + gestion des mises à jour
├── icons/              Icônes 192/512, maskable, apple-touch-icon, écrans de démarrage iOS
├── deploy.sh           Script de publication en une commande
├── .nojekyll           Empêche GitHub Pages d'ignorer certains fichiers
└── README.md           Ce fichier
```

Rien d'autre n'est nécessaire : pas de build, pas de `npm install`, pas de framework.
Tous les chemins sont **relatifs**, donc l'application fonctionne aussi bien à la racine d'un domaine que dans un sous-dossier `/inventaire-maison/`.

**Contenu initial (SEED) — 3 lieux, 98 références :**

| Lieu | Références |
|---|---|
| ❄️ Congélateur cuisine | 22 |
| 🧊 Congélateur buanderie | 39 |
| 🍷 Vins sous le lit | 37 lignes = 43 bouteilles/magnums |

---

## 2. Déployer sur GitHub Pages

### Option A — avec GitHub CLI (le plus rapide)

Depuis le dossier `inventaire-maison/`, dans le Terminal :

```bash
cd inventaire-maison

git init -b main
git add .
git commit -m "Inventaire maison — PWA v1.0.0"

# Crée le dépôt public et pousse le code
gh repo create inventaire-maison --public --source=. --remote=origin --push

# Active GitHub Pages sur la branche main, à la racine
gh api -X POST repos/alxsparker/inventaire-maison/pages \
  -f "source[branch]=main" -f "source[path]=/"
```

> `gh` pas installé ? `brew install gh` puis `gh auth login`.

### Option B — sans GitHub CLI

1. Sur [github.com/new](https://github.com/new), créer un dépôt **public** nommé `inventaire-maison`.
   Ne cocher **aucune** option d'initialisation (pas de README, pas de .gitignore).
2. Dans le Terminal, depuis le dossier `inventaire-maison/` :

```bash
cd inventaire-maison
git init -b main
git add .
git commit -m "Inventaire maison — PWA v1.0.0"
git remote add origin https://github.com/alxsparker/inventaire-maison.git
git push -u origin main
```

3. Sur GitHub : **Settings → Pages**
   - *Source* : `Deploy from a branch`
   - *Branch* : `main` · dossier `/ (root)` → **Save**

### Option C — script fourni

```bash
cd inventaire-maison
bash deploy.sh
```

Le script détecte GitHub CLI, crée le dépôt s'il n'existe pas, pousse le code et tente d'activer Pages. Sans `gh`, il s'arrête proprement en affichant les commandes manuelles à exécuter.

### Après le déploiement

Compter **1 à 3 minutes** avant la mise en ligne. L'URL finale est :

```
https://alxsparker.github.io/inventaire-maison/
```

> ⚠️ HTTPS est indispensable pour qu'une PWA fonctionne. GitHub Pages le fournit automatiquement — ne pas utiliser l'URL en `http://`.

---

## 3. Installer sur iPhone

L'installation **doit** passer par Safari (Chrome iOS ne propose pas « Sur l'écran d'accueil » pour les PWA).

1. Ouvrir **Safari** → aller sur `https://alxsparker.github.io/inventaire-maison/`
2. Toucher le bouton **Partager** (le carré avec la flèche vers le haut)
3. Faire défiler → **« Sur l'écran d'accueil »**
4. Valider avec **Ajouter**

L'icône apparaît sur l'écran d'accueil. Lancée depuis cette icône, l'application s'ouvre **en plein écran, sans barre d'adresse Safari**, avec un écran de démarrage aux couleurs de l'app, et **fonctionne sans connexion**.

**Bon à savoir :**

- Ouvrir l'app **une fois en ligne** avant de partir hors connexion : c'est à ce moment que le cache se remplit.
- Les données de l'icône d'accueil sont **séparées** de celles de l'onglet Safari classique. Si tu as saisi des choses dans Safari avant d'installer, exporte-les puis réimporte-les dans l'app installée (voir §5).
- Ne pas utiliser Safari en **navigation privée** : rien n'y est enregistré durablement.
- iOS peut purger les données d'un site non visité pendant ~7 jours. **Une app ajoutée à l'écran d'accueil échappe à cette purge**, mais un export régulier reste la meilleure sécurité.

---

## 4. Mettre à jour l'application

### Publier une nouvelle version

1. Modifier ce qu'il faut (le plus souvent `index.html`).
2. **Incrémenter le numéro de version aux deux endroits** — c'est ce qui déclenche la mise à jour chez les utilisateurs :

   | Fichier | Ligne à modifier |
   |---|---|
   | `index.html` | `const APP_VERSION="1.0.0";` |
   | `service-worker.js` | `const APP_VERSION = "1.0.0";` |

3. Pousser :

```bash
git add .
git commit -m "v1.0.1 — description du changement"
git push
```

GitHub Pages se reconstruit tout seul en 1 à 2 minutes.

### Côté iPhone

Au lancement suivant (avec connexion), l'app détecte la nouvelle version et affiche en bas une barre **« Une nouvelle version est disponible → Mettre à jour »**. Un appui suffit ; **les données ne sont pas touchées**.

Si rien n'apparaît : fermer complètement l'app (glisser vers le haut depuis le sélecteur d'apps) et la relancer.

### Forcer un rafraîchissement complet (rare)

Supprimer l'icône de l'écran d'accueil, puis *Réglages → Safari → Effacer historique et données de site* — ⚠️ **cela efface l'inventaire, donc exporter d'abord** — puis réinstaller.

---

## 5. Import / export des données

Deux boutons dans la barre d'outils.

### Exporter

**Exporter** génère un fichier `inventaire-maison-AAAA-MM-JJ.json` contenant **tout** : lieux, sous-emplacements, références, quantités, dates, détails.

- Sur iPhone : Safari propose d'enregistrer dans **Fichiers** (iCloud Drive de préférence, pour le retrouver depuis un autre appareil).
- Sur ordinateur : téléchargement classique.

À faire avant tout changement d'appareil, toute réinstallation, et de temps en temps par précaution.

### Importer

**Importer** → choisir un fichier `.json` précédemment exporté.

- Une confirmation est demandée : l'import **remplace intégralement** le contenu actuel (ce n'est pas une fusion).
- Un fichier illisible ou mal formé est refusé avec un message, sans rien casser.
- L'import répare au passage ce qui peut l'être : identifiants manquants, icônes absentes, ancien champ `year` des vins converti en date/millésime.

### Format du fichier

```json
{
  "locations": [
    { "id": "freezer-kitchen", "name": "Congélateur cuisine", "icon": "❄️", "kind": "freezer" }
  ],
  "items": {
    "freezer-kitchen": [
      { "id": "…", "zone": "Tiroir 1", "name": "Sorbet fraise",
        "qty": "2 portions", "date": "24/05/2026", "detail": "" }
    ]
  },
  "meta": { }
}
```

`kind` vaut `freezer`, `wine` ou `general`. Sur un lieu `wine`, le champ date sert de **millésime** et l'application additionne les bouteilles à partir du premier nombre trouvé dans `qty`.

Le fichier est du JSON lisible : il peut être modifié à la main ou généré depuis un tableur.

---

## 6. Comment les données sont stockées

Tout vit dans le `localStorage` du navigateur, sous la clé `inventaireMaisonCompletV1`. **Rien n'est envoyé sur un serveur** — le dépôt GitHub ne sert qu'à distribuer le code.

Conséquences :

- Les données sont **propres à chaque appareil et à chaque navigateur**. iPhone et Mac ne se synchronisent pas : passer par l'export/import.
- Désinstaller l'app ou effacer les données de site efface l'inventaire.
- Le contenu initial (SEED) est inscrit dans `index.html` et sert de filet de sécurité.

**Chargement robuste** — à chaque démarrage, l'application :

1. lit le `localStorage` ;
2. valide la structure (`locations` non vide, `items` sous forme d'objet, types corrects) ;
3. si la donnée est absente, illisible ou invalide → **recharge automatiquement le SEED** et met la donnée suspecte de côté sous une clé `…-corrompu-<horodatage>` (rien n'est perdu) ;
4. normalise le résultat : identifiants manquants générés, champs absents complétés.

Un inventaire vide ne peut donc pas s'afficher tant que le SEED est présent dans le fichier.

Si l'enregistrement échoue (navigation privée, stockage saturé), un message explicite invite à exporter les données plutôt que d'échouer en silence.

---

## 7. Dépannage

| Symptôme | Cause probable / solution |
|---|---|
| « Sur l'écran d'accueil » absent | Tu es dans Chrome ou Firefox iOS. Ouvrir la page dans **Safari**. |
| L'app ne fonctionne pas hors connexion | La page n'a pas été chargée en ligne au moins une fois, ou elle est ouverte en `http://` / `file://`. Le service worker exige **HTTPS**. |
| La mise à jour ne s'affiche pas | Le numéro de version n'a pas été incrémenté dans **les deux** fichiers. Sinon, forcer la fermeture de l'app et la relancer. |
| Page blanche ou 404 après le push | Pages met 1 à 3 min. Vérifier *Settings → Pages* : branche `main`, dossier `/ (root)`. |
| Les icônes ne se chargent pas | Vérifier que le dossier `icons/` a bien été poussé (`git status`) et que `.nojekyll` est présent. |
| L'inventaire est revenu à l'état initial | La sauvegarde locale était corrompue : elle a été mise de côté et le SEED rechargé. La console du navigateur indique la clé `…-corrompu-…`. Réimporter un export si tu en as un. |
| Safari zoome quand je tape dans un champ | Corrigé (champs en 16 px). Si ça persiste, vider le cache Safari. |
| Les données ont disparu | Navigation privée, ou effacement des données de site. Réimporter un export. |

---

## Compatibilité

- **iOS / iPadOS 15.4+** : support complet (PWA, plein écran, hors connexion, écrans de démarrage).
- **iOS 13 – 15.3** : fonctionne également — un repli maison remplace l'élément `<dialog>` non supporté, et `crypto.randomUUID` a une solution de secours.
- **Chrome, Edge, Firefox, Safari macOS** : support complet, installable en application de bureau.

Aucune requête vers un tiers, aucune police ni script externe, aucun traceur.

---

## Licence

Usage personnel — à faire ce que tu veux.
