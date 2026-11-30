## Agregar permiso de ejecución a los scripts dentro de la carpeta

```bash
chmod +r ~/.config/config-scripts/*.sh
```

## Insertar estas linea en .bashrc al final

```bash
# Ruta de tu carpeta de scripts
SCRIPTS_DIR="$HOME/.config/config-scripts"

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
```


## Insertar estas linea en .zshrc al final
### lista de funciones que definen tus scripts y crea un wrapper automático para cada una en zsh


```zsh
# Ruta de tu carpeta de scripts bash
SCRIPTS_DIR="$HOME/.config/config-scripts"

# Ejecuta una función bash: carga los scripts en bash y llama a la función con sus argumentos
_bash_run() {
    bash --noprofile --norc -c '
        dir=$1; shift
        for f in "$dir"/*.sh; do
            [ -f "$f" ] && [ -r "$f" ] && . "$f"
        done
        "$@"
    ' _ "$SCRIPTS_DIR" "$@"
}

# Crea un wrapper zsh por cada función definida en los scripts
if [[ -d "$SCRIPTS_DIR" ]]; then
    # Alias: se cargan directo en zsh (alias.sh, aliases-docker.sh, etc.)
    for f in "$SCRIPTS_DIR"/alias*.sh(N-.); do
        source "$f"
    done
    unset f

    for fn in ${(f)"$(bash --noprofile --norc -c '
        for f in "$1"/*.sh; do
            [ -f "$f" ] && [ -r "$f" ] && . "$f"
        done
        compgen -A function
    ' _ "$SCRIPTS_DIR" 2>/dev/null)"}; do
        [[ "$fn" == _* ]] && continue          # omitir funciones internas (_helper)
        functions[$fn]="_bash_run ${(q)fn} \"\$@\""
    done
    unset fn
fi
```

### Probar eh zsh

```zsh
source ~/.zshrc
type ssh-ls        # debería decir: ssh-ls is a shell function
ssh-ls
```
## Credenciales de Cloudflare (`cfdeploy`)

`cfdeploy` lee `CLOUDFLARE_ACCOUNT_ID` y `CLOUDFLARE_API_TOKEN` desde `.env` en esta carpeta (ignorado por git).

```bash
cp .env.example .env
chmod 600 .env
# editar .env y colocar los valores
```
