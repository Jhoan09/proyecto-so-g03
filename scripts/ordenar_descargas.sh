#!/bin/bash
# ordenar_descargas.sh
# Autor: TU NOMBRE
# Descripción: ordena los archivos de una carpeta en subcarpetas
#              según su extensión (pdf, jpg, txt...).
# Uso: ./ordenar_descargas.sh [carpeta]
#      Si no se indica carpeta, usa la de Descargas.

# Carpeta a ordenar: el primer argumento, o Descargas por defecto
CARPETA="${1:-$(xdg-user-dir DOWNLOAD)}"
TOTAL=0

# Función: mueve un archivo a la subcarpeta que corresponde a su extensión
mover_archivo() {
    local archivo="$1"
    local nombre
    local ext

    nombre=$(basename "$archivo")

    # Si el nombre tiene punto, la extensión es lo que va después del último
    if [[ "$nombre" == *.* ]]; then
        ext="${nombre##*.}"
        ext="${ext,,}"              # pasa a minúsculas
    else
        ext="sin_extension"
    fi

    mkdir -p "$CARPETA/$ext"
    mv -n "$archivo" "$CARPETA/$ext/"   # -n: nunca sobrescribe
    echo "  $nombre  ->  $ext/"
}

# Validación: la carpeta debe existir
if [ ! -d "$CARPETA" ]; then
    echo "Error: la carpeta '$CARPETA' no existe."
    read -p "Pulsa Enter para cerrar..."
    exit 1
fi

echo "Ordenando: $CARPETA"
echo "------------------------------------"

# Ciclo: recorre todo lo que hay en la carpeta
for archivo in "$CARPETA"/*; do
    # Solo mueve archivos (ignora las subcarpetas)
    if [ -f "$archivo" ]; then
        mover_archivo "$archivo"
        TOTAL=$((TOTAL + 1))
    fi
done

echo "------------------------------------"
echo "Listo: $TOTAL archivo(s) organizados."
read -p "Pulsa Enter para cerrar..."
