#!/bin/bash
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
