# Sprint 2 · Servicios

[Volver al inicio](./)

- **Qué se pide en este sprint (8 puntos):** usuarios y grupo, sudo y permisos, firewall, llave SSH y actualización, script gráfico, script de consola, procesos y Docker Engine.
- **Qué se entrega en el campus:** el enlace del sitio.
- **Qué más:** video de 4 minutos, los dos scripts en el repositorio, 2 commits por integrante y `codigo_sprint2.txt` en el home del usuario principal.
- **Responsables:** David Campiño (página y puntos 1 a 4), Howard López (scripts, procesos y Docker).
- Todo se hace en la VM de consola (`g03-consola`, Ubuntu Server 26.04 LTS), salvo lo que diga la gráfica (`g03-grafica`, Fedora Workstation 45).

## 1. Usuarios y grupo

Un usuario por integrante, el grupo `proyecto` y la carpeta `/srv/proyecto`: el grupo lee y escribe, y los demás no entran.

**Qué hicimos:** [COMPLETAR: usuarios creados, grupo, permisos de la carpeta]

Comandos: `sudo adduser USUARIO`, `sudo groupadd proyecto`, `sudo usermod -aG proyecto USUARIO`, `sudo mkdir /srv/proyecto`, `sudo chgrp proyecto /srv/proyecto`, `sudo chmod 2770 /srv/proyecto`, `id`, `getent group proyecto`, `ls -ld /srv/proyecto`, `date`

![id, getent y ls -ld, con prompt y fecha](capturas-vm/s2-01-usuarios-grupo.png)

![Acceso permitido con un usuario del grupo y acceso negado con otro que no lo es](capturas-vm/s2-02-acceso-permitido-negado.png)

**Qué significa:** [COMPLETAR]

## 2. sudo y permisos

Un usuario con sudo y otro sin sudo, al que se le niega. Un ejemplo de `chmod` y otro de `chown`. Grupo de administradores de Ubuntu Server: [COMPLETAR].

**Qué hicimos:** [COMPLETAR]

Comandos: `sudo whoami`, `sudo -l`, `chmod`, `chown`, `date`

![sudo permitido y sudo negado](capturas-vm/s2-03-sudo.png)

![Ejemplos de chmod y chown](capturas-vm/s2-04-chmod-chown.png)

**Qué significa:** [COMPLETAR]

## 3. Firewall

Firewall activo con SSH permitido y lo demás negado. Servidor en el puerto 8080 de la consola: el `curl` desde la VM gráfica falla; se abre el 8080 y el `curl` responde.

**Qué hicimos:** [COMPLETAR]

Comandos: `sudo ufw allow OpenSSH`, `sudo ufw default deny incoming`, `sudo ufw enable`, `sudo ufw status verbose`, `python3 -m http.server 8080`, `curl http://DIRECCION-DE-LA-CONSOLA:8080`, `sudo ufw allow 8080/tcp`, `date`

![Estado del firewall](capturas-vm/s2-05-firewall-estado.png)

![curl desde la VM gráfica: falla con el 8080 cerrado y responde con el 8080 abierto](capturas-vm/s2-06-curl-8080.png)

**Qué significa:** [COMPLETAR]

## 4. Llave SSH y actualización

Par de llaves generado en la VM gráfica, llave pública copiada a la consola e ingreso sin contraseña. Sistema actualizado.

**Qué hicimos:** [COMPLETAR]

Comandos: `ssh-keygen -t ed25519`, `ssh-copy-id USUARIO@DIRECCION-DE-LA-CONSOLA`, `ssh USUARIO@DIRECCION-DE-LA-CONSOLA`, `sudo apt update`, `sudo apt upgrade -y`, `date`

![Ingreso por llave, sin pedir contraseña](capturas-vm/s2-07-ssh-llave.png)

![Actualización terminada](capturas-vm/s2-08-actualizacion.png)

**Qué significa:** [COMPLETAR]

## 5. Script gráfico

Script en Bash que hace una tarea útil con archivos: una función, un `if`, un ciclo y comentarios. Se ejecuta desde un lanzador `.desktop` con ícono, en la VM gráfica.

- **Código:** [scripts/script-grafico.sh](scripts/script-grafico.sh)

**Qué hicimos:** En `g03-grafica` preparamos `/home/g03-grafica/scripts/script-grafico.sh` con permisos de ejecución (`chmod +x`), comentarios, la función `mover_archivo`, condicionales `if` y un ciclo `for` para clasificar los archivos de una carpeta en subcarpetas según su extensión. Los archivos sin extensión se mueven a una subcarpeta `otros/`. Creamos una carpeta de prueba (`~/Descargas/prueba_s2`) con archivos de distinto tipo, registramos el lanzador con ícono en `~/.local/share/applications/script-grafico-g03.desktop` y ejecutamos el script desde el menú de aplicaciones de Fedora.

**Código del script:**

```bash
#!/bin/bash
# script-grafico.sh
# Clasifica los archivos de una carpeta en subcarpetas según su extensión.
# Uso: ./script-grafico.sh [carpeta]
# Si no se indica carpeta, usa ~/Descargas/prueba_s2

CARPETA="${1:-$HOME/Descargas/prueba_s2}"
total=0

# Función: mueve un archivo a la subcarpeta que corresponde a su extensión
mover_archivo() {
    local archivo="$1"
    local nombre
    local destino
    nombre=$(basename "$archivo")

    # Si el nombre tiene punto, la subcarpeta es la extensión; si no, "otros"
    # (no puede llamarse igual que el archivo, o mkdir falla)
    if [[ "$nombre" == *.* ]]; then
        destino="${nombre##*.}"
        destino="${destino,,}"   # en minúsculas
    else
        destino="otros"
    fi

    mkdir -p "$CARPETA/$destino"       # crea la subcarpeta si no existe
    mv -n "$archivo" "$CARPETA/$destino/"   # -n: no sobrescribe
    printf "  %-15s ->  %s/\n" "$nombre" "$destino"
}

# Validar que la carpeta exista
if [ ! -d "$CARPETA" ]; then
    echo "Error: la carpeta $CARPETA no existe."
    exit 1
fi

echo "Ordenando: $CARPETA"
echo "------------------------------------"

# Ciclo: recorre solo los archivos (ignora subcarpetas)
for archivo in "$CARPETA"/*; do
    [ -f "$archivo" ] || continue
    mover_archivo "$archivo"
    total=$((total + 1))
done

echo "------------------------------------"
echo "Listo: $total archivo(s) organizados."
```

**Elementos requeridos:** función (`mover_archivo`), condicionales (`if` para validar la carpeta y para decidir la subcarpeta), ciclo (`for` sobre los archivos) y comentarios a lo largo del código.

**Comandos:**

```bash
chmod +x scripts/script-consola.sh scripts/script-grafico.sh
mkdir -p ~/Descargas/prueba_s2
echo "hola" > ~/Descargas/prueba_s2/nota.txt
echo "dato" > ~/Descargas/prueba_s2/imagen.jpg
touch ~/Descargas/prueba_s2/sin_extension
ls -la ~/Descargas/prueba_s2
```

![Permisos de ejecución en scripts y creación de archivos de prueba](capturas-vm/s2-09a-archivos-prueba.png)

*Figura 12. Terminal de `g03-grafica`: asignación de `chmod +x` a los scripts (`script-consola.sh` corresponde al punto anterior) y creación de `~/Descargas/prueba_s2` con los archivos `imagen.jpg`, `nota.txt` y `sin_extension`.*

**Significado de la Figura 12:** Se habilita la ejecución directa del script en Bash y se prepara un entorno controlado con archivos con y sin extensión para validar tanto la rama con punto (`*.*`) como la rama sin extensión del condicional `if`.

---

**Comandos:**

```bash
cat << 'EOF' > ~/.local/share/applications/script-grafico-g03.desktop
[Desktop Entry]
Version=1.0
Type=Application
Name=Ordenar Archivos S2 (g03)
Comment=Ejecuta script-grafico.sh para ordenar archivos por extensión
Exec=bash -lc '/home/g03-grafica/scripts/script-grafico.sh "$HOME/Descargas/prueba_s2"; echo "---"; date; read -p "Presiona Enter para cerrar..."'
Icon=folder-documents
Terminal=true
Categories=Utility;
EOF
chmod +x ~/.local/share/applications/script-grafico-g03.desktop
update-desktop-database ~/.local/share/applications 2>/dev/null || true
date
```

![Creación del lanzador .desktop con ícono y verificación con date](capturas-vm/s2-09b-creacion-desktop.png)

*Figura 13. Terminal de `g03-grafica`: creación de `~/.local/share/applications/script-grafico-g03.desktop` con ícono `folder-documents`, permisos de ejecución y marca de tiempo con `date` (mié 09 dic 2026 12:50:47 -05).*

**Significado de la Figura 13:** El archivo `.desktop` define los metadatos de la aplicación (`Name`, `Icon`, `Exec` y `Terminal=true`) en el directorio estándar de aplicaciones del usuario para que el entorno gráfico GNOME pueda indexarlo y ejecutarlo.

---

![Lanzador con ícono en el menú de aplicaciones de Fedora](capturas-vm/s2-09-lanzador.png)

*Figura 14. Buscador de aplicaciones de `g03-grafica` mostrando el lanzador con ícono al filtrar por `ordenar archivos`.*

**Significado de la Figura 14:** Confirma que el sistema gráfico reconoció correctamente la entrada `.desktop` y la integró en el menú de aplicaciones con su ícono correspondiente.

---

![Ejecución de script-grafico.sh desde el lanzador gráfico](capturas-vm/s2-10-script-grafico.png)

*Figura 15. Ventana de terminal abierta al hacer clic en el lanzador gráfico, mostrando la clasificación de los 3 archivos (`imagen.jpg -> jpg/`, `nota.txt -> txt/`, `sin_extension -> otros/`) sin errores.*

**Significado de la Figura 15:** Al activar el lanzador desde el menú gráfico, el ciclo `for` recorre los archivos de la carpeta objetivo e invoca la función `mover_archivo`, creando las subcarpetas (`mkdir -p`) y moviendo cada archivo sin sobrescribir (`mv -n`). Los archivos sin extensión se envían a `otros/` para evitar el conflicto de nombre entre el archivo y su carpeta destino.

---

**Comandos:**

```bash
ls -R ~/Descargas/prueba_s2
date
```

![Estructura final de prueba_s2 tras ejecutar el script](capturas-vm/s2-11-resultado-ls.png)

*Figura 16. Terminal de `g03-grafica`: resultado de `ls -R ~/Descargas/prueba_s2` tras ejecutar el lanzador, con las subcarpetas `jpg/`, `otros/` y `txt/` y cada archivo dentro de la suya.*

**Significado de la Figura 16:** Verifica que el script realmente movió los archivos y no solo los listó en pantalla: `imagen.jpg` quedó en `jpg/`, `nota.txt` en `txt/` y `sin_extension` en `otros/`, lo que confirma que la rama del `if` para archivos sin extensión funciona sin errores.

**Resumen:** El script gráfico automatiza la organización de archivos por extensión mediante funciones, condicionales y ciclos en Bash, y puede ejecutarse de forma visual mediante su lanzador `.desktop` con ícono en `g03-grafica`.


## 6. Script de consola

Script con un argumento, validaciones, mensajes claros y código de salida distinto de cero si falla.

- **Código:** [scripts/script-consola.sh](scripts/script-consola.sh)

**Qué hicimos:** En `g03-consola` preparamos `scripts/script-consola.sh`, verificamos su sintaxis con `bash -n` y lo ubicamos en `/tmp/script-consola.sh` con permisos `755` para ejecutarlo como el usuario `jhoan` (miembro del grupo `proyecto` con acceso a `/srv/proyecto`). Probamos primero un caso exitoso pasando un directorio de destino existente (`/tmp/respaldos`), verificando que el respaldo se crea y finaliza con código de salida `0`; luego probamos un caso de error pasando una ruta inexistente (`/carpeta/que/no/existe`), comprobando el mensaje de error y el código de salida distinto de cero (`2`).

**Comandos:**
```bash
chmod +x scripts/*.sh
bash -n scripts/script-consola.sh && echo "sintaxis OK"
mkdir -p ~/respaldos
sudo cp ~/proyecto-so-g03/scripts/script-consola.sh /tmp/ && sudo chmod 755 /tmp/script-consola.sh
```

![Preparación, validación de sintaxis y permisos de script-consola.sh](capturas-vm/s2-10-script-consola-previa.png)

*Figura 17. Terminal de `g03-consola`: asignación de `chmod +x` a los scripts, verificación de sintaxis (`sintaxis OK`) y copia de `script-consola.sh` a `/tmp/` con permisos `755`.*

**Significado de la Figura 17:** Se comprueba que el script no tiene errores de sintaxis antes de ejecutarse y se habilita en `/tmp/` con permisos `755` para que el usuario `jhoan` pueda ejecutarlo sin depender de la carpeta personal de `g03`.

---

**Comandos:**
```bash
sudo -u jhoan mkdir -p /tmp/respaldos
sudo -u jhoan /tmp/script-consola.sh /tmp/respaldos; echo "Codigo de salida: $?"; date
```

![Caso que funciona, con su código de salida](capturas-vm/s2-11-script-consola-ok.png)

*Figura 18. Ejecución exitosa de `script-consola.sh` con `jhoan` respaldando `/srv/proyecto` en `/tmp/respaldos/proyecto_20261209_183123`, `Codigo de salida: 0` y `date` (`mié 09 dic 2026 18:31:23 UTC`).*

**Significado de la Figura 18:** Al recibir un argumento válido y un directorio de destino existente con permisos de lectura sobre `/srv/proyecto`, el script completa la copia de seguridad y termina con `exit 0`.

---

**Comandos:**
```bash
sudo -u jhoan /tmp/script-consola.sh /carpeta/que/no/existe; echo "Codigo de salida: $?"; date
```

![Caso que falla, con su código de salida distinto de cero](capturas-vm/s2-12-script-consola-falla.png)

*Figura 19. Ejecución fallida de `script-consola.sh` con ruta de destino inexistente (`/carpeta/que/no/existe`), mostrando el mensaje de error, `Codigo de salida: 2` y `date` (`mié 09 dic 2026 18:33:15 UTC`).*

**Significado de la Figura 19:** La validación condicional (`[ ! -d "$DESTINO" ]`) detecta que el directorio indicado no existe, muestra una explicación clara por salida estándar y finaliza con código de salida `2` (distinto de cero) para reportar el fallo.

**Resumen:** El script de consola valida los argumentos y rutas recibidas antes de realizar el respaldo de `/srv/proyecto`, informando claramente el resultado y devolviendo `0` en caso de éxito o un código distinto de cero cuando ocurre un error.

## 7. Procesos

Comandos de procesos y procesos en estado R, S, T y Z.

**Qué hicimos:** En `g03-consola` verificamos la disponibilidad de `pstree` (paquete `psmisc`) y creamos el script `~/zombi.py`. Posteriormente inspeccionamos los procesos activos y su información interna en `/proc` mediante `ps`, `top`, `pstree` y `pgrep`; gestionamos prioridades y señales con `nice`, `renice`, `kill` y `pkill`; y finalmente generamos y observamos procesos en los cuatro estados solicitados (`R`, `S`, `T` y `Z`).

**Comandos:**

```bash
sudo apt update -qq && sudo apt install -y psmisc
printf 'import os,time\nif os.fork()==0: os._exit(0)\ntime.sleep(120)\n' > ~/zombi.py
ls -l ~/zombi.py && which pstree && date
```

![Preparación previa: psmisc y zombi.py](capturas-vm/s2-13a-procesos-previa.png)

*Figura 20. Preparación previa en `g03-consola`: verificación del paquete `psmisc` (`/usr/bin/pstree`), creación del script `~/zombi.py` y marca de tiempo con `date` (`mié 09 dic 2026 18:51:08 UTC`).*

**Significado de la Figura 20:** El paquete `psmisc` provee la utilidad `pstree` para visualizar jerarquías de procesos en forma de árbol, mientras que `~/zombi.py` bifurca un proceso hijo mediante `os.fork()` que termina de inmediato (`os._exit(0)`) mientras el proceso padre duerme 120 segundos sin recoger su estado de salida, permitiendo observar más adelante un proceso en estado zombi (`Z`).

---

**Comandos:**

```bash
ps -u $USER -o pid,ppid,ni,stat,comm
top -b -n 1 | head -n 8
pstree -p $$
pgrep -a bash
head -n 5 /proc/$$/status
date
```

![ps, top o htop, pstree y pgrep](capturas-vm/s2-13-procesos-consulta.png)

*Figura 21. Inspección de procesos en `g03-consola` mediante `ps`, `top -b -n 1`, `pstree -p`, `pgrep -a`, lectura directa en `/proc/$$/status` y `date` (`mié 09 dic 2026 18:58:32 UTC`).*

**Significado de la Figura 21:**
* **`ps -u $USER -o pid,ppid,ni,stat,comm`:** Lista los procesos del usuario `g03` mostrando su identificador (`PID`), el identificador de su proceso padre (`PPID`), su valor de prioridad (`NI`), su estado (`STAT`) y el nombre del comando (`COMMAND`).
* **`top -b -n 1 | head -n 8`:** Ejecuta el monitor del sistema en modo lote de una sola iteración para mostrar el resumen global de tareas (111 totales: 1 en ejecución, 110 durmiendo), uso de CPU y memoria RAM/Swap.
* **`pstree -p $$`:** Representa gráficamente la jerarquía padre-hijo a partir del intérprete actual (`bash(1368)───pstree(2226)`).
* **`pgrep -a bash`:** Busca procesos activos cuyo nombre coincida con `bash` y devuelve su `PID` (`1368`) junto con la línea de invocación (`-bash`).
* **`head -n 5 /proc/$$/status`:** Consulta directamente el sistema de archivos virtual `/proc`, donde el kernel expone en tiempo real el estado interno del proceso (`Name: bash`, `State: S (sleeping)`).

---

**Comandos:**

```bash
nice -n 10 sleep 300 &
sleep 400 &
ps -C sleep -o pid,ni,comm
renice -n 15 $(pgrep -o sleep)
ps -C sleep -o pid,ni,comm
kill $(pgrep -o sleep)
pkill sleep
date
```

![kill, pkill, nice y renice](capturas-vm/s2-14-procesos-control.png)

*Figura 22. Gestión de prioridades con `nice` (`NI=10`) y `renice` (`NI=15`), y terminación de procesos con `kill` y `pkill` en `g03-consola`, junto con `date` (`mié 09 dic 2026 19:00:42 UTC`).*

**Significado de la Figura 22:**
* **`nice -n 10 sleep 300 &`:** Inicia un proceso en segundo plano con menor prioridad de planificación (`NI=10`) frente al segundo `sleep 400 &` que arranca con la prioridad estándar (`NI=0`).
* **`renice -n 15 $(pgrep -o sleep)`:** Modifica en ejecución la prioridad del primer proceso (`PID 2246`), subiendo su valor `NI` de `10` a `15` (menor prioridad de CPU).
* **`kill $(pgrep -o sleep)`:** Envía la señal de terminación (`SIGTERM`) al proceso identificado por su `PID` (`2246`), finalizándolo de forma controlada (`Terminated`).
* **`pkill sleep`:** Envía la señal de terminación filtrando directamente por el nombre del ejecutable (`sleep`), cerrando el proceso restante (`PID 2250`).

---

**Comandos:**

```bash
sleep 300 &
sleep 301 &
kill -STOP $(pgrep -n sleep)
python3 ~/zombi.py &
python3 -c "while 1:pass" & P=$!; ps -eo pid,ppid,stat,comm | grep -E "PID|python3|sleep"; date; kill -9 $P
```

![Procesos en estado R, S, T y Z (el zombi es el hijo de zombi.py)](capturas-vm/s2-15-procesos-estados.png)

*Figura 23. Observación simultánea de los estados `R`, `S`, `T` y `Z` en `g03-consola` mediante `ps -eo pid,ppid,stat,comm` junto con `date` (`mié 09 dic 2026 19:30:37 UTC`).*

**Significado de la Figura 23:**
* **Estado `S` (*Interruptible Sleep* — PID `1433` `sleep` y PID `1445` `python3`):** Procesos suspendidos a la espera de que expire su temporizador sin consumir ciclos de CPU.
* **Estado `T` (*Stopped* — PID `1437` `sleep`):** Proceso cuya ejecución fue detenida mediante la señal `SIGSTOP` (`kill -STOP`), permaneciendo congelado hasta recibir `SIGCONT`.
* **Estado `Z` (*Zombie / Defunct* — PID `1447` `python3`, hijo de `PPID 1445`):** Proceso hijo creado por `zombi.py` que ya finalizó su ejecución (`os._exit(0)`), pero cuya entrada sigue ocupando una ranura en la tabla de procesos del kernel porque su proceso padre (`1445`) sigue activo sin haber ejecutado `wait()` para leer su código de salida.
* **Estado `R` (*Running / Runnable* — PID `1455` `python3`):** Proceso ejecutándose activamente en el procesador mediante un bucle de cómputo continuo antes de ser finalizado con `kill -9`.

**Resumen:** Los comandos de inspección, control de prioridad y envío de señales permiten supervisar e intervenir sobre el ciclo de vida de cualquier proceso en Linux, diferenciando en la tabla de procesos los estados de ejecución (`R`), espera (`S`), detención (`T`) y terminación pendiente de recolección por el padre (`Z`).

## 8. Docker Engine

Docker instalado con la guía oficial para Ubuntu, con el usuario en el grupo `docker`, `docker ps` sin `sudo` y `hello-world` funcionando. Dónde guarda Docker sus datos.

- **Guía oficial usada:** [Docker Engine en Ubuntu](https://docs.docker.com/engine/install/ubuntu/)

**Qué hicimos:** En `g03-consola` configuramos el repositorio oficial de Docker (`download.docker.com`), instalamos `docker-ce`, `docker-ce-cli`, `containerd.io` y los plugins `docker-buildx-plugin` y `docker-compose-plugin`, habilitamos el servicio `docker` y agregamos el usuario `g03` al grupo `docker` (`sudo usermod -aG docker $USER`) para operar contenedores sin `sudo`. Posteriormente verificamos la ejecución de `hello-world`, la versión cliente/servidor (`29.10.1`), el listado de contenedores con `docker ps -a`, la ruta de almacenamiento en `docker info` (`Docker Root Dir: /var/lib/docker`) y el espacio disponible con `df -h /var/lib/docker`.

**Comandos:**

```bash
# Instalación oficial de Docker Engine en Ubuntu
sudo apt-get update
sudo apt-get install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Habilitar servicio y permisos sin sudo
sudo systemctl enable --now docker
sudo usermod -aG docker $USER
newgrp docker

# Verificación de ejecución sin sudo
id -nG
docker run hello-world
date
```

![docker version y hello-world](capturas-vm/s2-16-docker-hello-world.png)

*Figura 24. Verificación de pertenencia al grupo `docker` (`id -nG`) y ejecución exitosa de `docker run hello-world` sin `sudo` en `g03-consola`, junto con `date` (`mié 09 dic 2026 19:45:42 UTC`).*

**Comandos:**

```bash
docker version --format 'Client: {{.Client.Version}} | Server: {{.Server.Version}}'
docker ps -a
docker info | grep -E "Server Version|Storage Driver|Docker Root Dir"
df -h /var/lib/docker
date
```

![docker info (Docker Root Dir) y df -h /var/lib/docker](capturas-vm/s2-17-docker-info.png)

*Figura 25. Versión de cliente y servidor (`29.10.1`), contenedores ejecutados sin `sudo` (`docker ps -a`), directorio raíz de datos (`Docker Root Dir: /var/lib/docker`) y espacio disponible en la partición `/var` (`/dev/sda3`) en `g03-consola`, junto con `date` (`mié 09 dic 2026 19:52:19 UTC`).*

**Por qué el grupo docker equivale a ser administrador:** El demonio de Docker (`dockerd`) se ejecuta con privilegios de `root` y expone su socket Unix de control (`/var/run/docker.sock`) con permisos de lectura y escritura para el grupo `docker`. En consecuencia, cualquier usuario incluido en dicho grupo puede iniciar un contenedor privilegiado montando la raíz del sistema anfitrión (`docker run -v /:/host -it ubuntu`), lo que le permite leer o modificar archivos críticos del sistema operativo (como `/etc/sudoers` o `/etc/shadow`) y escalar a privilegios completos de `root`.

**Qué significa:** Docker Engine quedó instalado y funcionando sin requerir `sudo` para el usuario `g03`, y almacena sus imágenes, capas de contenedores, redes y volúmenes dentro de **`/var/lib/docker`** (`Docker Root Dir`), aprovechando la partición dedicada `/var` de 10 GB (`/dev/sda3`, con 8,5 GB disponibles) configurada durante el particionado manual de `g03-consola`.

## Código del sprint

Lo guardamos en `codigo_sprint2.txt` en el home del usuario principal y lo mostramos con `cat` y `date` en el video.

Comandos: `echo "YD03-53PN" > codigo_sprint2.txt`, `cat codigo_sprint2.txt` y `date`

## Video del sprint (4 minutos)

<iframe width="560" height="315" src="https://www.youtube.com/embed/ID_DEL_VIDEO" title="Sprint 2" frameborder="0" allowfullscreen></iframe>

## Lo que hizo cada integrante en este sprint

| Integrante | Qué hizo | Commits |
<<<<<<< HEAD
|---|---|---|
| Jhoan Mina | [COMPLETAR] | [COMPLETAR] |
| David Campiño | [COMPLETAR] | [COMPLETAR] |
| Howard López | [COMPLETAR] | [COMPLETAR] |
=======
| :--- | :--- | :--- |
<<<<<<< HEAD
<<<<<<< HEAD
| Jhoan Mina | Me encargue de realizar el apartado de la pagina en forma de guía para que mis compañeros pudieran seguirla y adjuntar cada una de las imágenes que se requieren para cada proceso en este sprint, además me encargue de organizarnos en cuento a la parte del video y la de verificación de los requisitos para que cada uno tuviera su tiempo para decir lo que se realizo y mantener los limites de tiempo y me encargue de subir el video. | [COMPLETAR] |
=======
| Jhoan Mina | Me encargue de realizar el apartado de la pagina en forma de guía para que mis compañeros pudieran seguirla y adjuntar cada una de las imágenes que se requieren para cada proceso en este sprint, además me encargue de organizarnos en cuento a la parte del video para que cada uno tuviera su tiempo para decir lo que se realizo y mantener los limites de tiempo y me encargue de subir el video. | [COMPLETAR] |
>>>>>>> f53d764 (Revise Jhoan Mina's contributions in sprint-2.md)
| David Campiño | Configuración y documentación de los puntos 1 a 4 en `g03-consola` (creación de usuarios y grupo `proyecto`, permisos en `/srv/proyecto`, reglas `sudo`, `chmod` y `chown`, activación del firewall `ufw`, generación de llaves SSH y actualización del sistema) y actualización de la página del Sprint 2. | [COMPLETAR] |
| Howard López | [COMPLETAR: scripts, procesos y Docker] | [COMPLETAR] |
>>>>>>> b5dd7f6 (Revise Jhoan Mina's contributions in sprint-2.md)
=======
| Jhoan Mina | Me encargue de realizar el apartado de la pagina en forma de guía para que mis compañeros pudieran seguirla y adjuntar cada una de las imágenes que se requieren para cada proceso en este sprint, además me encargue de organizarnos en cuento a la parte del video y la de verificación de los requisitos para que cada uno tuviera su tiempo para decir lo que se realizo y mantener los limites de tiempo y me encargue de subir el video. | 7 |
| David Campiño | Configuración y documentación de los puntos 1 a 4 en `g03-consola` (creación de usuarios y grupo `proyecto`, permisos en `/srv/proyecto`, reglas `sudo`, `chmod` y `chown`, activación del firewall `ufw`, generación de llaves SSH y actualización del sistema) y actualización de la página del Sprint 2. | 13 |
| Howard López | [COMPLETAR: scripts, procesos y Docker] | 7 |
>>>>>>> 38a74b3 (seccion 8 resuelta)

## Errores encontrados y fuentes consultadas

| Error | Causa probable | Solución | Fuente (título, enlace y fecha de consulta) |
