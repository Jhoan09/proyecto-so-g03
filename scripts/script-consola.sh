#!/bin/bash
# script-grafico.sh
# Autor: Howard López
# Descripción: organiza los archivos de una carpeta en subcarpetas según su extensión.
# Uso: ./script-grafico.sh [carpeta]

CARPETA="${1:-$(xdg-user-dir DOWNLOAD 2>/dev/null || echo "$HOME/Descargas")}"
TOTAL=0

mover_archivo() {
    local archivo="$1"
    local nombre
    local ext

    nombre=$(basename "$archivo")

    if [[ "$nombre" == *.* && "${nombre##*.}" != "$nombre" ]]; then
        ext="${nombre##*.}"
        ext="${ext,,}"
    else
        ext="sin_extension"
    fi

    mkdir -p "$CARPETA/$ext"
    mv -n "$archivo" "$CARPETA/$ext/"
    echo "  $nombre -> $ext/"
}

if [ ! -d "$CARPETA" ]; then
    echo "Error: la carpeta '$CARPETA' no existe."
    exit 1
fi

echo "Ordenando: $CARPETA"
echo "------------------------------------"

for archivo in "$CARPETA"/*; do
    if [ -f "$archivo" ]; then
        mover_archivo "$archivo"
        TOTAL=$((TOTAL + 1))
    fi
done

echo "------------------------------------"
echo "Listo: $TOTAL archivo(s) organizados."