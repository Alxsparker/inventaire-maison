#!/usr/bin/env bash
# Publication de « Inventaire maison » sur GitHub Pages.
# Usage :  bash deploy.sh  [nom-du-depot]
set -euo pipefail

REPO="${1:-inventaire-maison}"
USER_DEFAULT="alxsparker"
BRANCH="main"

cd "$(dirname "$0")"

say() { printf "\n\033[1;34m▸ %s\033[0m\n" "$1"; }
die() { printf "\n\033[1;31m✖ %s\033[0m\n" "$1" >&2; exit 1; }

command -v git >/dev/null || die "git n'est pas installé."
[ -f index.html ] || die "index.html introuvable — lance le script depuis le dossier du projet."

# ---------- 1. Dépôt local ----------
if [ ! -d .git ]; then
  say "Initialisation du dépôt local"
  git init -b "$BRANCH" >/dev/null
fi
git add -A
if git diff --cached --quiet 2>/dev/null && git rev-parse HEAD >/dev/null 2>&1; then
  say "Aucun changement à committer"
else
  VER=$(grep -o 'APP_VERSION="[^"]*"' index.html | head -1 | cut -d'"' -f2 || echo "1.0.0")
  say "Commit (v$VER)"
  git commit -m "Inventaire maison — PWA v$VER" >/dev/null
fi

# ---------- 2. GitHub CLI ? ----------
if ! command -v gh >/dev/null; then
  cat <<EOF

⚠️  GitHub CLI (gh) n'est pas installé.

Deux possibilités :

  A) Installer gh puis relancer ce script :
       brew install gh && gh auth login && bash deploy.sh

  B) Faire à la main :
       1. Créer un dépôt PUBLIC vide nommé « $REPO » sur https://github.com/new
          (ne cocher aucune option d'initialisation)
       2. git remote add origin https://github.com/$USER_DEFAULT/$REPO.git
          git push -u origin $BRANCH
       3. GitHub → Settings → Pages → Source « Deploy from a branch »
          → Branch « $BRANCH » / dossier « / (root) » → Save

EOF
  exit 0
fi

gh auth status >/dev/null 2>&1 || die "Non connecté à GitHub. Lance : gh auth login"
USER=$(gh api user --jq .login)

# ---------- 3. Dépôt distant ----------
if gh repo view "$USER/$REPO" >/dev/null 2>&1; then
  say "Le dépôt $USER/$REPO existe déjà"
  git remote get-url origin >/dev/null 2>&1 || \
    git remote add origin "https://github.com/$USER/$REPO.git"
  say "Envoi du code"
  git push -u origin "$BRANCH"
else
  say "Création du dépôt public $USER/$REPO et envoi du code"
  gh repo create "$REPO" --public --source=. --remote=origin --push
fi

# ---------- 4. GitHub Pages ----------
say "Activation de GitHub Pages"
if gh api "repos/$USER/$REPO/pages" >/dev/null 2>&1; then
  gh api -X PUT "repos/$USER/$REPO/pages" \
    -f "source[branch]=$BRANCH" -f "source[path]=/" >/dev/null && echo "  Pages mis à jour."
else
  gh api -X POST "repos/$USER/$REPO/pages" \
    -f "source[branch]=$BRANCH" -f "source[path]=/" >/dev/null 2>&1 \
    && echo "  Pages activé." \
    || echo "  ⚠️  Activation automatique impossible — active-le dans Settings → Pages (branche $BRANCH, dossier /root)."
fi

printf "\n\033[1;32m✔ Terminé.\033[0m\n"
printf "  URL : https://%s.github.io/%s/\n" "$USER" "$REPO"
printf "  (compter 1 à 3 minutes pour la première mise en ligne)\n\n"
printf "  Sur iPhone : ouvrir cette URL dans Safari → Partager → « Sur l'écran d'accueil »\n\n"
