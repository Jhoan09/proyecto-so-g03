#!/bin/bash
# script-consola.sh
# Autor: Howward
# Hace una copia de seguridad de /srv/proyecto dentro de la carpeta indicada.
# Uso: ./script-consola.sh CARPETA_DESTINO
# Códigos de salida:
#   0 = respaldo creado correctamente
#   1 = no se indicó el argumento
#   2 = la carpeta de destino no existe
#   3 = falló la copia

ORIGEN="/srv/proyecto"

# Validación 1: se debe recibir exactamente un argumento
if [ $# -ne 1 ]; then
    echo "Error: falta la carpeta de destino."
    echo "Uso: $0 CARPETA_DESTINO"
    exit 1
fi

DESTINO="$1"

# Validación 2: la carpeta de destino debe existir
if [ ! -d "$DESTINO" ]; then
    echo "Error: la carpeta de destino '$DESTINO' no existe."
    exit 2
fi

# Nombre del respaldo con fecha y hora para no sobrescribir respaldos anteriores
RESPALDO="$DESTINO/proyecto_$(date +%Y%m%d_%H%M%S)"

echo "Copiando $ORIGEN a $RESPALDO ..."

# Copia recursiva; si falla (permisos, origen inexistente, disco lleno) se avisa
if cp -r "$ORIGEN" "$RESPALDO"; then
    echo "Listo: respaldo creado en $RESPALDO"
    exit 0
else
    echo "Error: no se pudo copiar $ORIGEN."
    exit 3
fi