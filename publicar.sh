#!/usr/bin/env bash
# Publica este directorio como repositorio en GitHub.
# Uso: ./publicar.sh <usuario>/<repositorio>
set -euo pipefail

REPO="${1:-}"
if [ -z "$REPO" ]; then
  echo "Uso: ./publicar.sh <usuario>/<repositorio>"
  echo "Ejemplo: ./publicar.sh ggonzalez/prana"
  exit 1
fi

if [ ! -d .git ]; then
  git init -b main
fi

git add -A
if ! git diff --cached --quiet; then
  git commit -m "PRANA v1.0.0: plataforma de predicción de retrasos con redes neuronales"
fi

URL="https://github.com/${REPO}.git"
if git remote get-url origin >/dev/null 2>&1; then
  git remote set-url origin "$URL"
else
  git remote add origin "$URL"
fi

git push -u origin main

cat <<MSG

Publicado: https://github.com/${REPO}

Siguiente paso, para publicar la plataforma como sitio web:
  1. Abra https://github.com/${REPO}/settings/pages
  2. En «Source» elija «GitHub Actions»
  3. El flujo incluido publicará la plataforma en:
     https://$(echo "$REPO" | cut -d/ -f1).github.io/$(echo "$REPO" | cut -d/ -f2)/
MSG
