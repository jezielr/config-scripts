#!/bin/bash

if ! command -v docker > /dev/null 2>&1; then
    return 0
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