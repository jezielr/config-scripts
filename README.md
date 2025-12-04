Agregar permiso de ejecución a los scripts dentro de la carpeta

chmod +r ~/config-scripts/*.sh


Insertar esta linea en .bashrc al final

# Ruta de tu carpeta de scripts
SCRIPTS_DIR="$HOME/config-scripts"

# Verificar si la carpeta existe
if [ -d "$SCRIPTS_DIR" ]; then
    for script in "$SCRIPTS_DIR"/*.sh; do
        # Evitar errores si no hay .sh
        [ -e "$script" ] || continue
        
        # Solo cargar si es un archivo regular y es legible
        if [ -f "$script" ] && [ -r "$script" ]; then
            source "$script"
        fi
    done
fi

