#!/bin/bash
alias open="explorer.exe ."
alias code="code ."
mc-dinamic() {
    echo "=== Conexión MC con SFTP ==="
    
    read -p "Usuario: " usuario
    read -p "IP o Dominio: " host
    read -p "Puerto [22]: " puerto
    puerto=${puerto:-22}
    read -p "Ruta remota [/]: " ruta_remota
    ruta_remota=${ruta_remota:-/}
    read -p "Ruta local [.]: " ruta_local
    ruta_local=${ruta_local:-.}
    
    echo ""
    echo "Conectando a: sh://$usuario@$host:$puerto$ruta_remota"
    echo "Panel local en: $ruta_local"
    echo ""
    
    mc "$ruta_local" "sh://$usuario@$host:$puerto$ruta_remota"
}

ssh-ls(){
    if [ -z "$1" ]; then
        echo "Hosts disponibles:"

        # Combinar todos los hosts
        {
            # Hosts desde ~/.ssh/config
            [ -f ~/.ssh/config ] && grep -E "^Host " ~/.ssh/config | awk '{for(i=2;i<=NF;i++) print $i}' | grep -v "\*"

            # Hosts desde todos los archivos dentro de ~/.ssh/hosts/
            [ -d ~/.ssh/hosts ] && for file in ~/.ssh/hosts/*; do
                [ -f "$file" ] || continue
                grep -E "^Host " "$file" | awk '{for(i=2;i<=NF;i++) print $i}' | grep -v "\*"
            done
        } | sort -u | awk '{print "  - " $1}'  # eliminar duplicados y ordenar

        return 1
    fi
}

mc-ssh() {
    if [ -z "$1" ]; then
        echo "Uso: mc-ssh <nombre_host> [ruta_remota]"
        echo ""
        echo "Hosts disponibles:"
        # Combinar todos los hosts
        {
            # Hosts desde ~/.ssh/config
            [ -f ~/.ssh/config ] && grep -E "^Host " ~/.ssh/config | awk '{for(i=2;i<=NF;i++) print $i}' | grep -v "\*"

            # Hosts desde todos los archivos dentro de ~/.ssh/hosts/
            [ -d ~/.ssh/hosts ] && for file in ~/.ssh/hosts/*; do
                [ -f "$file" ] || continue
                grep -E "^Host " "$file" | awk '{for(i=2;i<=NF;i++) print $i}' | grep -v "\*"
            done
        } | sort -u | awk '{print "  - " $1}'  # eliminar duplicados y ordenar
        return 1
    fi
    
    host_alias="$1"
    
    # Validar si el host existe en los archivos de configuración
    host_exists=0
    
    # Buscar en ~/.ssh/config
    if [ -f ~/.ssh/config ]; then
        if grep -q "^Host.*\b$host_alias\b" ~/.ssh/config; then
            host_exists=1
        fi
    fi
    
    # Buscar en ~/.ssh/hosts/* si no se encontró
    if [ $host_exists -eq 0 ] && [ -d ~/.ssh/hosts ]; then
        for file in ~/.ssh/hosts/*; do
            [ -f "$file" ] || continue
            if grep -q "^Host.*\b$host_alias\b" "$file"; then
                host_exists=1
                break
            fi
        done
    fi
    
    # Si el host no existe, mostrar error
    if [ $host_exists -eq 0 ]; then
        echo "Error: El host '$host_alias' no existe en la configuración SSH"
        echo ""
        echo "Ejecuta 'mc-ssh' sin argumentos para ver los hosts disponibles"
        return 1
    fi
    
    # Obtener usuario y hostname real del config usando el alias completo
    user=$(ssh -G "$host_alias" 2>/dev/null | grep "^user " | awk '{print $2}')
    hostname=$(ssh -G "$host_alias" 2>/dev/null | grep "^hostname " | awk '{print $2}')
    
    # Verificar si se pudo obtener la configuración
    if [ -z "$user" ] || [ -z "$hostname" ]; then
        echo "Error: No se pudo obtener la configuración para '$host_alias'"
        return 1
    fi
    
    if [ -n "$2" ]; then
        remote_path="$2"
    else
        # Como no sabemos el usuario exacto sin ssh -G, 
        # podemos intentar entrar al home por defecto omitiendo la ruta
        # o manteniendo el ssh -G solo para la ruta si es crítico.
        user_info=$(ssh -G "$host_alias" 2>/dev/null | grep "^user " | awk '{print $2}')
        if [ "$user_info" = "root" ]; then
            remote_path="/root"
        else
            remote_path="/home/$user_info"
        fi
    fi
    
    # LA CLAVE: Usar el alias del host directamente en la URL
    connection_url="sh://${host_alias}${remote_path}"

    echo "Conectando a: $connection_url"
    mc . "$connection_url"
}