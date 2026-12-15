#!/usr/bin/env bash
set -euo pipefail

# Reconstruye el código fuente de LarpCity v1.4-rc.1 (5bbbfdb6) con los parches de este repositorio.
REPO_DIR="${1:-larp-v14-fuente}"
BASE_COMMIT="${BASE_COMMIT:-5bbbfdb6}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PATCH="${PATCH:-$HERE/parches/larp-v14-softrt.patch}"

if [[ ! -d "$REPO_DIR" ]]; then
  git clone --filter=blob:none https://github.com/larpcity/larp.git "$REPO_DIR"
fi
cd "$REPO_DIR"
git fetch origin "$BASE_COMMIT" 2>/dev/null || true
git checkout "$BASE_COMMIT"
if git apply --reverse --check "$PATCH" 2>/dev/null; then
  echo "Los parches ya están aplicados en $REPO_DIR."
else
  git apply --check "$PATCH"
  git apply "$PATCH"
  echo "Parches aplicados en $REPO_DIR."
fi
echo "Listo. Compila con: cd $REPO_DIR && ./linux/build.sh"
