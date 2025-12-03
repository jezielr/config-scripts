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

mc-ip() {
    read -p "IP o Dominio: " host
    
    if [ -z "$host" ]; then
        echo "Error: Debes ingresar una IP o dominio"
        return 1
    fi
    
    echo "Conectando a: sh://userland@$host:2022/home/userland"
    mc . "sh://userland@$host:2022/home/userland"
}