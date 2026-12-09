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

**Qué hicimos:** [COMPLETAR: qué tarea hace el script y dónde está el lanzador]

Comandos: `chmod +x`, el archivo `~/.local/share/applications/NOMBRE.desktop` y `date`

![Lanzador con ícono en el menú de aplicaciones o en el escritorio](capturas-vm/s2-09-lanzador.png)

![El script ejecutándose desde el ícono](capturas-vm/s2-10-script-grafico.png)

**Qué significa:** [COMPLETAR]

## 6. Script de consola

Script con un argumento, validaciones, mensajes claros y código de salida distinto de cero si falla.

- **Código:** [scripts/script-consola.sh](scripts/script-consola.sh)

**Qué hicimos:** El script hace una copia de seguridad de la carpeta /srv/proyecto dentro de la carpeta que se le indique como argumento al ejecutarlo. Primero comprueba que se haya dado ese argumento y que la carpeta de destino exista, y si alguna de las dos cosas falla, muestra un mensaje claro y termina con un código de error distinto de cero (1 o 2). Si todo está bien, copia el contenido con cp -r y, si la copia falla, también avisa y termina con el código 3; si sale bien, informa dónde quedó el respaldo y termina con el código 0, que indica éxito.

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

- **Guía oficial usada:** [Docker Engine en Ubuntu](https://docs.docker.com/engine/install/ubuntu/)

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
|---|---|---|
| Jhoan Mina | [COMPLETAR] | [COMPLETAR] |
| David Campiño | [COMPLETAR] | [COMPLETAR] |
| Howard López | [COMPLETAR] | [COMPLETAR] |

## Errores encontrados y fuentes consultadas

| Error | Causa probable | Solución | Fuente (título, enlace y fecha de consulta) |
