#!/usr/bin/env bash
# Falla si un PR cambia implementación sin cambiar nada en openspec/.
set -euo pipefail
base="${1:?uso: verificar-sdd.sh <rama base>}"
changed="$(git diff --name-only "$base"...HEAD)"
if grep -qE '^(terraform/[^/]+\.tf|terraform/modules/|kubernetes/|apigee/)' <<<"$changed" && ! grep -q '^openspec/' <<<"$changed"; then
  echo "Hay cambios de implementación sin especificación en openspec/." >&2
  exit 1
fi
echo "Control SDD correcto."
