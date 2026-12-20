#!/bin/sh
# Instala mi configuracion de Zed en macOS o Linux.
#   curl -fsSL https://raw.githubusercontent.com/yagoEstudios/zed-config/main/install.sh | sh
set -eu

main() {
    base='https://raw.githubusercontent.com/yagoEstudios/zed-config/main'
    files='settings.json keymap.json AGENTS.md'
    flatpak="$HOME/.var/app/dev.zed.Zed/config/zed"

    if [ "$(uname -s)" = Darwin ]; then
        normal="$HOME/.config/zed"
        sitios="/Applications/Zed.app $HOME/Applications/Zed.app"
    else
        normal="${XDG_CONFIG_HOME:-$HOME/.config}/zed"
        sitios="$HOME/.local/zed.app"
    fi

    hay_normal=''
    for s in $sitios; do [ ! -e "$s" ] || hay_normal=1; done
    if command -v zed >/dev/null 2>&1 || command -v zeditor >/dev/null 2>&1; then hay_normal=1; fi
    hay_flatpak=''
    for s in /var/lib/flatpak/app/dev.zed.Zed "$HOME/.local/share/flatpak/app/dev.zed.Zed"; do
        [ ! -e "$s" ] || hay_flatpak=1
    done
    if [ -z "$hay_normal$hay_flatpak" ]; then
        echo 'Zed no encontrado; dejo la configuracion lista para cuando lo instales.'
        hay_normal=1
    fi

    # Primero se descarga todo: si algo falla, no se cambia nada.
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    for f in $files; do curl -fsSL "$base/$f" -o "$tmp/$f"; done

    [ -z "$hay_normal" ] || instalar "$normal"
    [ -z "$hay_flatpak" ] || instalar "$flatpak"
}

instalar() {
    mkdir -p "$1"
    for f in $files; do
        old="$1/$f"
        if [ -e "$old" ]; then
            if cmp -s "$old" "$tmp/$f"; then echo "  igual: $old"; continue; fi
            n=1
            while [ -e "$old.bak$n" ]; do n=$((n + 1)); done
            cp "$old" "$old.bak$n"
            echo "  copia de seguridad: $old.bak$n"
        fi
        cp "$tmp/$f" "$old"
        echo "  escrito: $old"
    done
}

main
