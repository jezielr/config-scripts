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
        grep -E "^Host " ~/.ssh/config | awk '{print "  - " $2}' | grep -v "\*"
        return 1
    fi
}

mc-ssh() {
    if [ -z "$1" ]; then
        echo "Uso: mc-ssh <nombre_host> [ruta_remota]"
        echo ""
        echo "Hosts disponibles:"
        grep -E "^Host " ~/.ssh/config | awk '{print "  - " $2}' | grep -v "\*"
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