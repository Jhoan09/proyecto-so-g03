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

**Significado de la Figura 9:** Esta llave se generó en la consola y no es la que se usa para entrar desde la gráfica. Sirve para ver los permisos que SSH espera: la privada es `600` (solo el dueño) y la pública es `644`. También muestra que `authorized_keys` estaba vacío (0 bytes) antes de copiar la llave de la gráfica, que es lo que hizo `ssh-copy-id` en la Figura 8.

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

* **Código:** [scripts/script-grafico.sh](scripts/script-grafico.sh)

**Qué hicimos:** [COMPLETAR: qué tarea hace el script y dónde está el lanzador]

Comandos: `chmod +x`, el archivo `~/.local/share/applications/NOMBRE.desktop` y `date`

![Lanzador con ícono en el menú de aplicaciones o en el escritorio](capturas-vm/s2-09-lanzador.png)

![El script ejecutándose desde el ícono](capturas-vm/s2-10-script-grafico.png)

**Qué significa:** [COMPLETAR]

## 6. Script de consola

Script con un argumento, validaciones, mensajes claros y código de salida distinto de cero si falla.

* **Código:** [scripts/script-consola.sh](scripts/script-consola.sh)

**Qué hicimos:** [COMPLETAR: qué hace el script]

Comandos: `./script-consola.sh ARGUMENTO` (un caso que funciona), `./script-consola.sh` con un argumento inválido (un caso que falla), `echo $?` y `date`

![Caso que funciona, con su código de salida](capturas-vm/s2-11-script-consola-ok.png)

![Caso que falla, con su código de salida distinto de cero](capturas-vm/s2-12-script-consola-falla.png)

**Qué significa:** [COMPLETAR]

## 7. Procesos

Comandos de procesos y procesos en estado R, S, T y Z.

**Qué hicimos:** [COMPLETAR]

Comandos: `ps`, `top` o `htop`, `pstree`, `pgrep`, `kill`, `pkill`, `nice`, `renice`, lectura de `/proc`, `ps -eo pid,stat,comm`, `python3 zombi.py`, `ps -eo pid,ppid,stat,comm`, `date`

![ps, top o htop, pstree y pgrep](capturas-vm/s2-13-procesos-consulta.png)

![kill, pkill, nice y renice](capturas-vm/s2-14-procesos-control.png)

![Procesos en estado R, S, T y Z (el zombi es el hijo de zombi.py)](capturas-vm/s2-15-procesos-estados.png)

**Qué significa:** [COMPLETAR: qué es cada estado y por qué el hijo queda en Z]

## 8. Docker Engine

Docker instalado con la guía oficial para Ubuntu, con el usuario en el grupo `docker`, `docker ps` sin `sudo` y `hello-world` funcionando. Dónde guarda Docker sus datos.

* **Guía oficial usada:** [Docker Engine en Ubuntu](https://docs.docker.com/engine/install/ubuntu/)

**Qué hicimos:** [COMPLETAR]

Comandos: `sudo usermod -aG docker $USER`, cerrar sesión y volver a entrar, `docker ps`, `sudo systemctl enable --now docker`, `docker version`, `docker run hello-world`, `docker info`, `df -h /var/lib/docker`, `date`

![docker version y hello-world](capturas-vm/s2-16-docker-hello-world.png)

![docker info (Docker Root Dir) y df -h /var/lib/docker](capturas-vm/s2-17-docker-info.png)

**Por qué el grupo docker equivale a ser administrador:** [COMPLETAR con sus palabras]

**Qué significa:** [COMPLETAR]

## Código del sprint

Lo guardamos en `codigo_sprint2.txt` en el home del usuario principal y lo mostramos con `cat` y `date` en el video.

Comandos: `echo "CÓDIGO" > codigo_sprint2.txt`, `cat codigo_sprint2.txt` y `date`

## Video del sprint (4 minutos)

<iframe width="560" height="315" src="https://www.youtube.com/embed/ID_DEL_VIDEO" title="Sprint 2" frameborder="0" allowfullscreen></iframe>

## Lo que hizo cada integrante en este sprint

| Integrante | Qué hizo | Commits |
| :--- | :--- | :--- |
| Jhoan Mina | [COMPLETAR] | [COMPLETAR] |
| David Campiño | Configuración y documentación de los puntos 1 a 4 en `g03-consola` (creación de usuarios y grupo `proyecto`, permisos en `/srv/proyecto`, reglas `sudo`, `chmod` y `chown`, activación del firewall `ufw`, generación de llaves SSH y actualización del sistema) y actualización de la página del Sprint 2. | [COMPLETAR] |
| Howard López | [COMPLETAR: scripts, procesos y Docker] | [COMPLETAR] |

## Errores encontrados y fuentes consultadas

| Error | Causa probable | Solución | Fuente (título, enlace y fecha de consulta) |
| :--- | :--- | :--- | :--- |
| `E: Se interrumpió la ejecución de dpkg, debe iniciar manualmente «sudo dpkg --configure -a» para corregir el problema.` al ejecutar `apt upgrade` | Una actualización automática o proceso previo de configuración de paquetes en `g03-consola` quedó inconcluso antes de ejecutar `apt upgrade`. | Se ejecutó `sudo dpkg --configure -a` para finalizar la configuración de los paquetes pendientes y posteriormente se volvió a correr `sudo apt update && sudo apt upgrade -y && date`. | Mensaje diagnóstico de `apt`/`dpkg` en `g03-consola` (02 de diciembre de 2026). [COMPLETAR: título, enlace y fecha de consulta de una fuente verificable, por ejemplo el manual de `dpkg` (opción `--configure`)]. |