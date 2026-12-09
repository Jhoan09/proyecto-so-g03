# Sprint 2 · Servicios

[Volver al inicio](./)

* **Qué se pide en este sprint (8 puntos):** usuarios y grupo, sudo y permisos, firewall, llave SSH y actualización, script gráfico, script de consola, procesos y Docker Engine.
* **Qué se entrega en el campus:** el enlace del sitio.
* **Qué más:** video de 4 minutos, los dos scripts en el repositorio, 2 commits por integrante y `codigo_sprint2.txt` en el home del usuario principal.
* **Responsables:** David Campiño (página y puntos 1 a 4), Howard López (scripts, procesos y Docker), Jhoan Mina (revisión, estructura del sitio y apoyo en cierre/video).
* Todo se hace en la VM de consola (`g03-consola`, Ubuntu Server 26.04 LTS), salvo lo que diga la gráfica (`g03-grafica`, Fedora Workstation 45).

## 1. Usuarios y grupo

Un usuario por integrante, el grupo `proyecto` y la carpeta `/srv/proyecto`: el grupo lee y escribe, y los demás no entran.

**Qué hicimos:** Creamos el grupo `proyecto` y un usuario por integrante (`david`, `jhoan` y `howard`) con `proyecto` como grupo principal, en `g03-consola`. Luego creamos `/srv/proyecto`, le asignamos el propietario `root` y el grupo `proyecto`, y le pusimos permisos `2770` (`drwxrws---`) para que solo el grupo pueda entrar, leer y escribir. Lo comprobamos con una escritura permitida (`jhoan`, miembro del grupo) y una denegada (`g03`, que no es miembro).

**Comandos:**
```bash
sudo groupadd proyecto && date
sudo useradd -m -g proyecto -s /bin/bash david
sudo useradd -m -g proyecto -s /bin/bash jhoan
sudo useradd -m -g proyecto -s /bin/bash howard
getent group proyecto
```

![Creación del grupo proyecto y de los usuarios david, jhoan y howard](capturas-vm/s2_01_usuarios_grupo.png)

*Figura 1. Terminal de `g03-consola`: `groupadd proyecto` junto con `date` (mié 02 dic 2026 19:55:46 UTC), tres `useradd` con `-g proyecto` y `getent group proyecto`, que devuelve `proyecto:x:1001:`.*

**Significado de la Figura 1:** `getent group proyecto` confirma que el grupo existe con el GID `1001`. Los `useradd` no mostraron errores y `-m` les creó su carpeta personal. Cada usuario nace con `proyecto` como grupo principal, por eso más adelante `id jhoan` muestra `gid=1001(proyecto)`.

---

**Comandos:**
```bash
sudo mkdir -p /srv/proyecto
sudo chown root:proyecto /srv/proyecto
sudo chmod 2770 /srv/proyecto
id jhoan
getent group proyecto
ls -ld /srv/proyecto
sudo -u jhoan touch /srv/proyecto/prueba_ok.txt && ls -l /srv/proyecto/prueba_ok.txt
sudo -u g03 touch /srv/proyecto/prueba_fail.txt; echo "Exit code: $?"
date
sudo -u jhoan ls -l /srv/proyecto/prueba_ok.txt
sudo -u g03 touch /srv/proyecto/prueba_fail.txt; echo "Exit code: $?"
date
```

![Permisos drwxrws--- en /srv/proyecto, escritura permitida con jhoan y denegada con g03](capturas-vm/s2_01_permisos_proyecto.png)

*Figura 2. Terminal de `g03-consola`: creación de `/srv/proyecto` con `chown root:proyecto` y `chmod 2770`, `id jhoan` (`uid=1002(jhoan) gid=1001(proyecto)`), `ls -ld` con `drwxrws--- 2 root proyecto`, creación de `prueba_ok.txt` con `jhoan`, dos intentos de `g03` con `Permission denied` y `Exit code: 1`, y `date` (mié 02 dic 2026 20:14:16 UTC).*

**Significado de la Figura 2:**
* `drwxrws---` con dueño `root` y grupo `proyecto`: el dueño y el grupo tienen `rwx` y los demás no tienen nada. La `s` en el lugar de la `x` del grupo es el bit `setgid`, que hace que lo que se cree dentro herede el grupo `proyecto`.
* Escritura permitida: `jhoan` pertenece a `proyecto` y pudo crear `prueba_ok.txt`, que aparece como `-rw-r--r-- 1 jhoan proyecto`.
* Escritura denegada: `g03` no pertenece a `proyecto`, así que cae en "otros" (`---`). Por eso `touch` falla con `Permission denied` y el código de salida es `1`.
* El primer `ls -l` (con `&&`) dice `Permiso denegado` aunque el `touch` sí funcionó: el `touch` corrió como `jhoan`, pero el `ls` corrió como `g03`, que no puede entrar a la carpeta. Es otra prueba de que los demás no entran; en el segundo intento el `ls` sí funciona porque se ejecuta con `sudo -u jhoan`.

## 2. Sudo y Permisos

Un usuario con sudo y otro sin sudo, al que se le niega. Un ejemplo de `chmod` y otro de `chown`. Grupo de administradores de Ubuntu Server: `sudo` (en distribuciones como Fedora Workstation el grupo administrativo equivalente es `wheel`).

**Qué hicimos:** Con `sudo -l -U` revisamos los privilegios en `g03-consola`: `g03` puede ejecutar cualquier comando con `sudo` y `jhoan` no. Después cambiamos los permisos de `/srv/proyecto/prueba_ok.txt` con `chmod 640`, y creamos `/srv/proyecto/prueba_chown.txt` con `david` para cambiarle el propietario y el grupo con `chown david:proyecto`.

**Comandos:**

```bash
sudo -l -U g03
sudo -l -U jhoan
ls -la /srv/proyecto
sudo chmod 640 /srv/proyecto/prueba_ok.txt
sudo -u jhoan ls -l /srv/proyecto/prueba_ok.txt
date
```

![Verificación de sudo con g03 y jhoan, y cambio de permisos con chmod 640](capturas-vm/s2_02_sudo_permisos.png)

*Figura 3. Terminal de `g03-consola`: `sudo -l -U g03` (`(ALL : ALL) ALL`), `sudo -l -U jhoan` (`is not allowed to run sudo`), `ls -la /srv/proyecto` con `Permiso denegado`, `chmod 640`, `ls -l` con `-rw-r----- 1 jhoan proyecto` y `date` (mié 02 dic 2026 20:17:38 UTC).*

**Significado de la Figura 3:**
* `g03` puede ejecutar cualquier comando como cualquier usuario (`(ALL : ALL) ALL`) porque está en el grupo `sudo`. `jhoan` no está autorizado y es el usuario "sin sudo" que se pide.
* `ls -la /srv/proyecto` falla con `g03` porque no es del grupo `proyecto`. Esto confirma que el punto 1 sigue activo.
* `chmod 640` pasa el archivo de `rw-r--r--` a `rw-r-----`: el dueño `jhoan` lee y escribe, el grupo `proyecto` solo lee y los demás pierden el acceso.

---

**Comandos:**

```bash
sudo -u david touch /srv/proyecto/prueba_chown.txt
sudo chown david:proyecto /srv/proyecto/prueba_chown.txt
sudo ls -l /srv/proyecto/prueba_chown.txt && date
```

![Cambio de propietario y grupo de un archivo con chown](capturas-vm/s2_02_chown.png)

*Figura 4. Terminal de `g03-consola`: `touch` con `david`, `chown david:proyecto`, `sudo ls -l` con `-rw-r--r-- 1 david proyecto` y `date` (mié 02 dic 2026 20:46:35 UTC).*

**Significado de la Figura 4:** `chown david:proyecto` cambia a la vez el propietario (`david`) y el grupo (`proyecto`) del archivo. El `sudo` es necesario porque solo root puede cambiar el propietario de un archivo. Se usó `sudo ls` porque `g03` no puede entrar a `/srv/proyecto`.

**Resumen:** `sudo` es el grupo administrativo de Ubuntu y la diferencia entre `g03` y `jhoan` se ve en `sudo -l`. `chmod` cambia **quién puede hacer qué** con un archivo, y `chown` cambia **a quién pertenece**.

## 3. Firewall

Firewall activo con SSH permitido y lo demás negado. Servidor en el puerto 8080 de la consola: el `curl` desde la VM gráfica falla; se abre el 8080 y el `curl` responde.

**Qué hicimos:** Activamos `ufw` en `g03-consola` con `deny (incoming)` y `allow (outgoing)` por defecto, y dejamos pasar solo `OpenSSH` (`22/tcp`). Levantamos un servidor HTTP temporal en el puerto `8080` (`python3 -m http.server`) y desde `g03-grafica` el `curl` expiró (`Exit code: 28`). Luego abrimos `8080/tcp` en `ufw` y repetimos el `curl`, que respondió `HTTP/1.0 200 OK`.

**Comandos:**
```bash
# En g03-consola: políticas por defecto, permitir OpenSSH y activar UFW
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow OpenSSH
sudo ufw --force enable
sudo ufw status verbose && date
```

![Activación de UFW y estado en g03-consola](capturas-vm/s2_03_firewall.png)

*Figura 5. Terminal de `g03-consola`: las dos políticas por defecto cambiadas, `allow OpenSSH` (`Skipping adding existing rule`), `Firewall is active and enabled on system startup` y `ufw status verbose` con `Default: deny (incoming), allow (outgoing)`; `date` marca jue 03 dic 2026 04:06:52 UTC.*

**Significado de la Figura 5:** `Status: active` y `Default: deny (incoming), allow (outgoing)` muestran que el firewall está encendido y que se niega todo lo entrante salvo lo permitido. La regla `22/tcp (OpenSSH)` (y su versión v6) mantiene el acceso por SSH. Esta captura se tomó después de las pruebas del puerto 8080, por eso la tabla ya incluye `8080/tcp ALLOW IN` (Figura 7) y `allow OpenSSH` dice `Skipping adding existing rule`, porque esa regla ya existía.

---

```bash
# En g03-consola: levantar un servidor en el puerto 8080 y revisar que ufw no lo permite
python3 -m http.server 8080 --directory /tmp >/tmp/http:8080.log 2>&1 &
sudo ufw status verbose && ss -tulpn | grep 8080 && date

# En g03-grafica: prueba curl con el puerto 8080 cerrado
curl -m 5 http://192.168.56.101:8080; echo "Exit code: $?" && date
```

![curl fallido desde g03-grafica con el puerto 8080 bloqueado por UFW](capturas-vm/s2_03_curl_falla.png)

*Figura 6. Arriba, `g03-grafica`: `curl: (28) Connection timed out after 5086 milliseconds`, `Exit code: 28`. Abajo, `g03-consola`: el servidor `python3` (PID 24588), `ufw status` con solo `OpenSSH` y `ss -tulpn` con `LISTEN 0.0.0.0:8080`.*

**Significado de la Figura 6:** El servicio sí está activo, porque `ss` lo muestra escuchando en `0.0.0.0:8080`. Aun así el `curl` no conecta, porque `ufw` solo permite `22/tcp` y descarta lo demás. Descarta el paquete sin responder, por eso el cliente espera 5 segundos y termina con el código `28` (tiempo agotado) y no con "conexión rechazada".

---

**Comandos:**
```bash
# En g03-consola: abrir el puerto 8080/tcp
sudo ufw allow 8080/tcp && sudo ufw status verbose && date

# En g03-grafica: prueba curl con el puerto 8080 abierto
curl -i -s -m 5 http://192.168.56.101:8080 | head -n 10 && date
```

![curl exitoso desde g03-grafica tras abrir el puerto 8080 en UFW](capturas-vm/s2_03_curl_ok.png)

*Figura 7. Abajo, `g03-consola`: `Rule added` y `Rule added (v6)`, y la tabla de `ufw` con `8080/tcp ALLOW IN` junto a `OpenSSH`. Arriba, `g03-grafica`: `HTTP/1.0 200 OK`, `Server: SimpleHTTP/0.6 Python/3.14.4` y el comienzo de una página HTML.*

**Significado de la Figura 7:** La regla `8080/tcp ALLOW IN` abre el puerto. Con el mismo servidor y el mismo `curl` de la Figura 6, ahora `g03-grafica` recibe `200 OK` y el listado HTML de `/tmp` que sirve `python3`. Lo único que cambió entre las Figuras 6 y 7 fue la regla del firewall.

**Resumen:** Con `default deny incoming`, `ufw` descarta todo lo entrante que no tenga una regla explícita. Por eso el `curl` falló con `Exit code: 28` hasta que se ejecutó `sudo ufw allow 8080/tcp`.

## 4. Llave SSH y actualización

Par de llaves generado en la VM gráfica, llave pública copiada a la consola e ingreso sin contraseña. Sistema actualizado.

**Qué hicimos:** En `g03-grafica` generamos un par de llaves `ed25519` (`id_ed25519_grafica`), copiamos la llave pública a `g03@192.168.56.101` con `ssh-copy-id` y entramos a `g03-consola` sin que pidiera contraseña. Además generamos una llave `id_ed25519_s2` directamente en `g03-consola` como prueba. Después actualizamos el sistema con `apt`: el primer `upgrade` falló por una ejecución interrumpida de `dpkg`, que resolvimos con `sudo dpkg --configure -a`.

**Comandos:**
```bash
# Desde g03-grafica hacia g03-consola con autenticación por llave SSH
ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519_grafica -N ""
ssh-copy-id -i ~/.ssh/id_ed25519_grafica.pub g03@192.168.56.101
ssh -i ~/.ssh/id_ed25519_grafica g03@192.168.56.101 "hostname && date"
```

![Llave SSH generada en g03-grafica, copiada a g03-consola e ingreso sin contraseña](capturas-vm/ssh-keygen.png)

*Figura 8. Terminal de `g03-grafica` (usuario `g03-grafica`): `ssh-keygen -t ed25519` con su huella y su `randomart`; `ssh-copy-id` (`Number of key(s) added: 1`) que pide la contraseña de `g03@192.168.56.101`; y `ssh -i ... "hostname && date"` que responde `g03-consola` y `jue 03 dic 2026 04:27:23 UTC`.*

**Significado de la Figura 8:**
* `ssh-keygen` crea el par: la privada `id_ed25519_grafica` se queda en la VM gráfica y la pública `.pub` es la que se comparte.
* `ssh-copy-id` pide la contraseña de `g03` una sola vez, porque necesita autenticarse para instalar la llave pública en `authorized_keys` de la consola. Esa es la única vez que se escribe la contraseña.
* En el último comando el `ssh` entra y ejecuta `hostname && date` **sin pedir contraseña**. La salida `g03-consola` demuestra que el comando corrió en la VM de consola y que la llave funciona.

---

**Comandos:**
```bash
# En g03-consola (llave adicional de prueba)
ssh-keygen -t ed25519 -C "g03@g03-consola" -f ~/.ssh/id_ed25519_s2 -N ""
ls -la ~/.ssh
```

![Llave id_ed25519_s2 generada en g03-consola y listado de ~/.ssh](capturas-vm/s2_04_llave_ssh.png)

*Figura 9. Terminal de `g03-consola`: `ssh-keygen` que crea `id_ed25519_s2` y `id_ed25519_s2.pub`, y `ls -la ~/.ssh` con `authorized_keys` (0 bytes), `id_ed25519_s2` (`-rw-------`) y `id_ed25519_s2.pub` (`-rw-r--r--`), todos de `g03` en la fecha 2 de diciembre.*

**Significado de la Figura 9:** Esta llave se generó en la consola y no es la que se usa para entrar desde la gráfica. Sirve para ver los permisos que SSH espera: la privada es `600` (solo el dueño) y la pública es `644`. La captura corresponde al 2 de diciembre y documenta el estado inicial de `authorized_keys` (0 bytes), antes de la prueba de conexión desde la gráfica que aparece en la Figura 8, fechada el 3 de diciembre. En la Figura 8, `ssh-copy-id` instala la llave pública de la gráfica en `authorized_keys`.

---

**Comandos:**
```bash
sudo apt update && sudo apt upgrade -y && date
```

![apt upgrade interrumpido por un error de dpkg](capturas-vm/s2_04_dpkg_error.png)

*Figura 10. Terminal de `g03-consola` (continuación de la Figura 9): `apt update` descarga 4.654 kB, informa `Se pueden actualizar 99 paquetes` y `apt upgrade` termina en rojo con `Error: se interrumpió la ejecución de dpkg, debe iniciar manualmente «sudo dpkg --configure -a» para corregir el problema.`*

**Significado de la Figura 10:** `apt update` funcionó y encontró 99 paquetes por actualizar. El `upgrade` se detuvo porque `dpkg` tenía una configuración de paquetes a medias de una ejecución anterior, y `apt` se niega a seguir hasta que se termine. El mensaje da la solución. Por eso no aparece el `date`: el `&&` no corrió.

---

**Comandos:**
```bash
sudo dpkg --configure -a
sudo apt update && sudo apt upgrade -y && date
```

![Configuración de paquetes pendientes y actualización terminada, con date](capturas-vm/s2_04_ssh_actualizacion.png)

*Figura 11. Terminal de `g03-consola`: `Configurando ubuntu-server-minimal...`, `update-initramfs` para el kernel `7.0.0-44-generic`, `Running kernel seems to be up-to-date`, el resumen `Actualizando: 0, Instalando: 0, Eliminando: 0, no actualizando: 3` y `date` (mié 02 dic 2026 20:30:27 UTC). La captura empieza a mitad de la salida porque el texto fue muy largo.*

**Significado de la Figura 11:** Tras `sudo dpkg --configure -a`, `apt` terminó de configurar los paquetes pendientes y el `upgrade` ya no tiene nada que actualizar (`Actualizando: 0`). Los 3 que quedan sin actualizar (`libdrm-amdgpu1`, `libdrm-common`, `libdrm2`) están retenidos por actualizaciones paulatinas (`phasing`) de Ubuntu: se publican poco a poco y llegan en un `upgrade` posterior. `Running kernel seems to be up-to-date` indica que el kernel en uso es el más reciente y no hace falta reiniciar por eso.

**Resumen:** Las llaves `ed25519` permiten autenticarse por SSH sin contraseña usando criptografía asimétrica: la privada se queda en la gráfica y la pública se registra en la consola. El sistema quedó actualizado después de reparar `dpkg` con `sudo dpkg --configure -a`.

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
omitidos=0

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

    mkdir -p "$CARPETA/$destino" || {
        printf "  Error: no se pudo crear %s/\n" "$destino" >&2
        return 1
    }

    # -n evita sobrescribir; comprobar el origen permite detectar si se omitió.
    if mv -n "$archivo" "$CARPETA/$destino/"; then
        if [[ -e "$archivo" ]]; then
            printf "  Omitido: %s (ya existe un archivo con ese nombre en %s/)\n" "$nombre" "$destino"
            return 1
        fi
        printf "  %-15s ->  %s/\n" "$nombre" "$destino"
        return 0
    else
        printf "  Error: no se pudo mover %s\n" "$nombre" >&2
        return 1
    fi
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
    if mover_archivo "$archivo"; then
        total=$((total + 1))
    else
        omitidos=$((omitidos + 1))
    fi
done

echo "------------------------------------"
echo "Listo: $total archivo(s) organizados; $omitidos omitido(s) o con error."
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

*Figura 13. Terminal de `g03-grafica`: creación de `~/.local/share/applications/script-grafico-g03.desktop` con ícono `folder-documents`, permisos de ejecución y marca de tiempo con `date` (mié 09 dic 2026 13:07:41 -05).*

**Significado de la Figura 13:** El archivo `.desktop` define los metadatos de la aplicación (`Name`, `Icon`, `Exec` y `Terminal=true`) en el directorio estándar de aplicaciones del usuario para que el entorno gráfico GNOME pueda indexarlo y ejecutarlo.

---

![Lanzador con ícono en el menú de aplicaciones de Fedora](capturas-vm/s2-09-lanzador.png)

*Figura 14. Buscador de aplicaciones de `g03-grafica` mostrando el lanzador con ícono al filtrar por `ordenar archivos`.*

**Significado de la Figura 14:** Confirma que el sistema gráfico reconoció correctamente la entrada `.desktop` y la integró en el menú de aplicaciones con su ícono correspondiente.

---

![Ejecución de script-grafico.sh desde el lanzador gráfico](capturas-vm/s2-10-script-grafico.png)

*Figura 15. Ventana de terminal abierta al hacer clic en el lanzador gráfico, mostrando la clasificación de los 3 archivos (`imagen.jpg -> jpg/`, `nota.txt -> txt/`, `sin_extension -> otros/`) sin errores.*

**Significado de la Figura 15:** Al activar el lanzador desde el menú gráfico, el ciclo `for` recorre los archivos de la carpeta objetivo e invoca la función `mover_archivo`, creando las subcarpetas (`mkdir -p`) y moviendo cada archivo sin sobrescribir (`mv -n`). La función comprueba si el archivo de origen continúa existiendo después del movimiento: si `mv -n` omitió la operación porque ya había un archivo con el mismo nombre en el destino, lo informa como omitido y no lo cuenta como organizado. Los archivos sin extensión se envían a `otros/` para evitar el conflicto de nombre entre el archivo y su carpeta destino.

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

*Figura 18. Ejecución exitosa de `script-consola.sh` con `jhoan` respaldando `/srv/proyecto` en `/tmp/respaldos/proyecto_20261209_183123`, `Codigo de salida: 0` y `date` (`mié 09 dic 2026 13:31:23 UTC`).*

**Significado de la Figura 18:** Al recibir un argumento válido y un directorio de destino existente con permisos de lectura sobre `/srv/proyecto`, el script completa la copia de seguridad y termina con `exit 0`.

---

**Comandos:**
```bash
sudo -u jhoan /tmp/script-consola.sh /carpeta/que/no/existe; echo "Codigo de salida: $?"; date
```

![Caso que falla, con su código de salida distinto de cero](capturas-vm/s2-12-script-consola-falla.png)

*Figura 19. Ejecución fallida de `script-consola.sh` con ruta de destino inexistente (`/carpeta/que/no/existe`), mostrando el mensaje de error, `Codigo de salida: 2` y `date` (`mié 09 dic 2026 13:33:15 UTC`).*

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

*Figura 20. Preparación previa en `g03-consola`: verificación del paquete `psmisc` (`/usr/bin/pstree`), creación del script `~/zombi.py` y marca de tiempo con `date` (`mié 09 dic 2026 13:51:08 UTC`).*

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

*Figura 21. Inspección de procesos en `g03-consola` mediante `ps`, `top -b -n 1`, `pstree -p`, `pgrep -a`, lectura directa en `/proc/$$/status` y `date` (`mié 09 dic 2026 13:58:32 UTC`).*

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

*Figura 22. Gestión de prioridades con `nice` (`NI=10`) y `renice` (`NI=15`), y terminación de procesos con `kill` y `pkill` en `g03-consola`, junto con `date` (`mié 09 dic 2026 14:00:42 UTC`).*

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

*Figura 23. Observación simultánea de los estados `R`, `S`, `T` y `Z` en `g03-consola` mediante `ps -eo pid,ppid,stat,comm` junto con `date` (`mié 09 dic 2026 14:30:37 UTC`).*

**Significado de la Figura 23:**
* **Estado `S` (*Interruptible Sleep* — PID `1433` `sleep` y PID `1445` `python3`):** Procesos suspendidos a la espera de que expire su temporizador sin consumir ciclos de CPU.
* **Estado `T` (*Stopped* — PID `1437` `sleep`):** Proceso cuya ejecución fue detenida mediante la señal `SIGSTOP` (`kill -STOP`), permaneciendo congelado hasta recibir `SIGCONT`.
* **Estado `Z` (*Zombie / Defunct* — PID `1447` `python3`, hijo de `PPID 1445`):** Proceso hijo creado por `zombi.py` que ya finalizó su ejecución (`os._exit(0)`), pero cuya entrada sigue ocupando una ranura en la tabla de procesos del kernel porque su proceso padre (`1445`) sigue activo sin haber ejecutado `wait()` para leer su código de salida.
* **Estado `R` (*Running / Runnable* — PID `1455` `python3`):** Proceso ejecutándose activamente en el procesador mediante un bucle de cómputo continuo antes de ser finalizado con `kill -9`.

**Resumen:** Los comandos de inspección, control de prioridad y envío de señales permiten supervisar e intervenir sobre el ciclo de vida de cualquier proceso en Linux, diferenciando en la tabla de procesos los estados de ejecución (`R`), espera (`S`), detención (`T`) y terminación pendiente de recolección por el padre (`Z`).

## 8. Docker Engine

Docker instalado con la guía oficial para Ubuntu, con el usuario en el grupo `docker`, `docker ps` sin `sudo` y `hello-world` funcionando. Dónde guarda Docker sus datos.

* **Guía oficial usada:** [Docker Engine en Ubuntu](https://docs.docker.com/engine/install/ubuntu/)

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

*Figura 24. Verificación de pertenencia al grupo `docker` (`id -nG`) y ejecución exitosa de `docker run hello-world` sin `sudo` en `g03-consola`, junto con `date` (`mié 09 dic 2026 14:45:42 UTC`).*

**Comandos:**

```bash
docker version --format 'Client: {{.Client.Version}} | Server: {{.Server.Version}}'
docker ps -a
docker info | grep -E "Server Version|Storage Driver|Docker Root Dir"
df -h /var/lib/docker
date
```

![docker info (Docker Root Dir) y df -h /var/lib/docker](capturas-vm/s2-17-docker-info.png)

*Figura 25. Versión de cliente y servidor (`29.10.1`), contenedores ejecutados sin `sudo` (`docker ps -a`), directorio raíz de datos (`Docker Root Dir: /var/lib/docker`) y espacio disponible en la partición `/var` (`/dev/sda3`) en `g03-consola`, junto con `date` (`mié 09 dic 2026 14:52:19 UTC`).*

**Por qué el grupo docker equivale a ser administrador:** El demonio de Docker (`dockerd`) se ejecuta con privilegios de `root` y expone su socket Unix de control (`/var/run/docker.sock`) con permisos de lectura y escritura para el grupo `docker`. En consecuencia, cualquier usuario incluido en dicho grupo puede iniciar un contenedor privilegiado montando la raíz del sistema anfitrión (`docker run -v /:/host -it ubuntu`), lo que le permite leer o modificar archivos críticos del sistema operativo (como `/etc/sudoers` o `/etc/shadow`) y escalar a privilegios completos de `root`.

**Qué significa:** Docker Engine quedó instalado y funcionando sin requerir `sudo` para el usuario `g03`. La salida de `docker info` identifica **`/var/lib/docker`** como `Docker Root Dir`, es decir, el directorio raíz de datos configurado para esta instalación. La captura también muestra que esa ruta está en la partición dedicada `/var` de 10 GB (`/dev/sda3`), con 8,5 GB disponibles en el momento de la comprobación. La ubicación efectiva de los datos de Docker puede variar según la configuración y el controlador de almacenamiento; por eso, `Docker Root Dir` es la referencia de esta máquina, no una afirmación de que cada tipo de dato de Docker siempre se almacene allí en cualquier instalación.

## Código del sprint

Lo guardamos en `codigo_sprint2.txt` en el home del usuario principal y lo mostramos con `cat` y `date` en el video.

Comandos: `echo "YD03-53PN" > codigo_sprint2.txt`, `cat codigo_sprint2.txt` y `date`

![Visualización de código guardado en ambas máquinas virtuales](capturas-vm/codigosprint2.png)

*Figura 26. Código guardado en ambas máquinas virtuales.*

## Video del sprint (4 minutos)

<!-- Reemplazar ID_DEL_VIDEO por el identificador real del video antes de publicar. -->
<iframe width="560" height="315" src="https://youtu.be/O9-899zMvJc" title="Sprint 2" frameborder="0" allowfullscreen></iframe>
**Enlace del video:** [https://youtu.be/O9-899zMvJc](https://youtu.be/O9-899zMvJc)
## Lo que hizo cada integrante en este sprint

| Integrante | Qué hizo | Commits |
| :--- | :--- | :--- |
| Jhoan Mina | Me encargue de realizar el apartado de la pagina en forma de guía para que mis compañeros pudieran seguirla y adjuntar cada una de las imágenes que se requieren para cada proceso en este sprint, además me encargue de organizarnos en cuento a la parte del video y la de verificación de los requisitos para que cada uno tuviera su tiempo para decir lo que se realizo y mantener los limites de tiempo y me encargue de subir el video. | 7 |
| David Campiño | Configuración y documentación de los puntos 1 a 4 en `g03-consola` (creación de usuarios y grupo `proyecto`, permisos en `/srv/proyecto`, reglas `sudo`, `chmod` y `chown`, activación del firewall `ufw`, generación de llaves SSH y actualización del sistema) y actualización de la página del Sprint 2. | 15 |
| Howard López | Desarrollo de los scripts gráfico y de consola, pruebas de ejecución y códigos de salida, gestión e inspección de procesos y configuración/verificación de Docker Engine. | 7 |

## Errores encontrados y fuentes consultadas

| Error | Causa probable | Solución | Fuente (título, enlace y fecha de consulta) |
| :--- | :--- | :--- | :--- |
| `E: Se interrumpió la ejecución de dpkg, debe iniciar manualmente «sudo dpkg --configure -a» para corregir el problema.` al ejecutar `apt upgrade` | Una actualización automática o proceso previo de configuración de paquetes en `g03-consola` quedó inconcluso antes de ejecutar `apt upgrade`. | Se ejecutó `sudo dpkg --configure -a` para finalizar la configuración de los paquetes pendientes y posteriormente se volvió a correr `sudo apt update && sudo apt upgrade -y && date`. | Mensaje diagnóstico observado en `g03-consola` (02 de diciembre de 2026). **Pendiente de completar:** añadir una fuente externa verificable (título, enlace y fecha de consulta) que documente la opción `--configure` de `dpkg`. |
