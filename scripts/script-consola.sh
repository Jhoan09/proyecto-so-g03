#!/bin/bash
# respaldo_simple.sh
# Autor: TU NOMBRE
# Descripción: copia la carpeta /srv/proyecto a la carpeta de destino.
# Uso: ./respaldo_simple.sh carpeta_destino

# Validación 1: debe recibir un argumento
if [ $# -ne 1 ]; then
    echo "Error: falta la carpeta de destino."
    echo "Uso: $0 carpeta_destino"
    exit 1
fi

# Validación 2: el destino debe existir
if [ ! -d "$1" ]; then
    echo "Error: la carpeta '$1' no existe."
    exit 2
fi

# Copiar y comprobar si salió bien
cp -r /srv/proyecto "$1"
if [ $? -ne 0 ]; then
    echo "Error: no se pudo hacer la copia."
    exit 3
fi

echo "Respaldo listo en $1/proyecto"
exit 0