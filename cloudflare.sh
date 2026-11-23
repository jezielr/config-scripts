#!/bin/bash

# Archivo .env con las credenciales, en la misma carpeta que este script
_CF_ENV_FILE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/.env"

# Deploy a Cloudflare Pages (path y proyecto obligatorios)
cfdeploy() {
  local dir="" project=""

  if [ ! -r "$_CF_ENV_FILE" ]; then
    echo "No se encontró el archivo de credenciales: $_CF_ENV_FILE"
    echo "Crea uno a partir de .env.example"
    return 1
  fi

  while [ -z "$dir" ] || [ ! -d "$dir" ]; do
    read -e -p "Directorio a subir: " dir
    [ -n "$dir" ] && [ ! -d "$dir" ] && echo "No existe: $dir"
  done

  while [ -z "$project" ]; do
    read -p "Nombre del proyecto: " project
    # Pages solo acepta minúsculas, números y guiones
    project=$(echo "$project" | tr '[:upper:]' '[:lower:]' \
      | sed -E 's/[^a-z0-9-]+/-/g; s/^-+|-+$//g' | cut -c1-58)
  done

  echo "→ Subiendo '$dir' al proyecto '$project'"

  # Subshell: las credenciales se exportan solo para npx y no quedan en tu sesión
  (
    set -a
    . "$_CF_ENV_FILE"
    set +a

    if [ -z "$CLOUDFLARE_ACCOUNT_ID" ] || [ -z "$CLOUDFLARE_API_TOKEN" ]; then
      echo "Faltan CLOUDFLARE_ACCOUNT_ID o CLOUDFLARE_API_TOKEN en $_CF_ENV_FILE"
      exit 1
    fi

    npx --yes wrangler pages deploy "$dir" --project-name="$project"
  )
}
