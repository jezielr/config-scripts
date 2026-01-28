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
    
    host="$1"
    
    if [ -n "$2" ]; then
        # Si se especifica ruta personalizada
        remote_path="$2"
    else
        # Obtener el usuario del config
        user=$(ssh -G "$host" | grep "^user " | awk '{print $2}')
        
        # Construir la ruta HOME según el usuario
        if [ "$user" = "root" ]; then
            remote_path="/root"
        else
            remote_path="/home/$user"
        fi
    fi
    
    echo "Conectando a: sh://$host$remote_path"
    mc . "sh://$host$remote_path"
}