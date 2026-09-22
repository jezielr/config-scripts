#!/bin/bash

# Deploy a Cloudflare Pages (path y proyecto obligatorios)
cfdeploy() {
  local dir="" project=""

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
  npx --yes wrangler pages deploy "$dir" --project-name="$project"
}
