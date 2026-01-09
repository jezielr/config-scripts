#!/bin/bash

if ! command -v docker > /dev/null 2>&1; then
    return 0
fi

# Script para iniciar un contenedor Docker

# Verificar si el contenedor ya está corriendo
if [ $(docker ps -q -f name=db-mysql) ]; then
    echo "El contenedor ya está en ejecución."
else
    # Iniciar el contenedor
    docker start db-mysql
    echo "El contenedor se ha iniciado."
fi

#Iniciar docker dinámico
dkstart() {
  project=$(basename "$PWD")
  docker start -i "$project"
}

#Listar todos los contenedores docker ordenados por nombre
docker-lsa(){
    docker ps -a --format "table {{.Names}}\t{{.Image}}\t{{.ID}}" | (read -r header; echo "$header"; sort -k 1)
}

#Listar contenedores en ejecución por nombre
docker-ls() {
    docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Ports}}" | (read -r header; echo "$header"; sort -k 1)
}