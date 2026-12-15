# Sprint 3 · Cierre

[Volver al inicio](./)

* **Qué se pide en este sprint (5 puntos):** Dockerfile, contenedor, Docker Hub, Kubernetes y sitio web.
* **Qué se entrega en el campus:** el enlace del sitio.
* **Qué más:** video de 5 minutos, 2 commits por integrante, `codigo_sprint3.txt` en el home del usuario principal de las dos VMs, el Dockerfile y el YAML en el repositorio y la imagen pública en Docker Hub.
* **Responsables:** Howard López (Dockerfile, contenedor, Docker Hub y Kubernetes), Jhoan Mina (revisión del sitio, estructura y entrega en el campus), David Campiño (apoyo con las VMs y la red, y revisión de las capturas).
* **En cada captura de terminal** se ven el prompt (`usuario@equipo`) y la fecha del sistema: corre `date` al final de cada comando que vayas a capturar. Las capturas van completas, sin recortes ni ediciones.
* Docker se usa en `g03-consola` (Ubuntu Server 26.04 LTS), que para este sprint tiene **3 GB de RAM y 2 CPU** (la RAM se cambia en VirtualBox con la VM apagada). La imagen base es `fedora:45`.

## 1. Dockerfile

Partimos de la imagen base asignada al grupo 03, **Fedora 45** (`fedora:45`). Con su gestor de paquetes (`dnf`) instalamos git, curl, un editor (nano) y un compilador (gcc y make), y creamos un usuario sin permisos de administrador. Cada instrucción lleva un comentario. El archivo está en el repositorio: [`docker/Dockerfile`](docker/Dockerfile).

**Qué hicimos:** Escribimos el Dockerfile con `FROM fedora:45`, instalamos las herramientas en una sola instrucción `RUN` y limpiamos la caché de `dnf` para que la imagen pese menos. Usamos `--allowerasing` porque la imagen de Fedora trae `curl-minimal` y `dnf` lo reemplaza por `curl` completo. Después creamos el usuario `estudiante` (sin estar en el grupo `wheel`, que es el de administradores en Fedora) y lo dejamos como usuario por defecto con `USER`.

```dockerfile
# Imagen base asignada al grupo 03: Fedora 45 (ficha de versión del 17/11/2026)
FROM fedora:45

# Herramientas pedidas: git, curl, un editor (nano) y un compilador (gcc y make)
# --allowerasing: la imagen trae curl-minimal y dnf lo reemplaza por curl completo
RUN dnf install -y --allowerasing git curl nano gcc make \
    && dnf clean all

# Usuario sin permisos de administrador (no se agrega al grupo wheel)
RUN useradd -m estudiante

# Desde aquí todo corre como ese usuario
USER estudiante
WORKDIR /home/estudiante

# Al iniciar el contenedor abre una terminal
CMD ["bash"]
```

**Comandos:**
```bash
cd ~/proyecto-so-g03/docker
docker build -t g03-fedora:1.0 .
docker images
date
```

![El Dockerfile abierto en el repositorio](capturas-vm/s3_01_dockerfile.png)

*Figura 1. Dockerfile en el repositorio (`docker/Dockerfile`).*

![docker build terminando bien y docker images mostrando g03-fedora](capturas-vm/s3_02_build.png)

*Figura 2. Terminal de `g03-consola`: `docker build -t g03-fedora:1.0 .` terminando sin errores, `docker images` con `g03-fedora` y `date`.*

**Significado de la Figura 2:** `docker build` ejecuta cada instrucción del Dockerfile y crea la imagen `g03-fedora` con la etiqueta `1.0`. `docker images` confirma que ya está en la máquina local.

## 2. Contenedor

Ejecutamos un contenedor interactivo con la imagen y mostramos cada comando: `run`, `ps`, `exec`, `logs`, `stop`, `rm` e `inspect`.

| Comando | Qué hace |
|---|---|
| `docker run -it --name g03 g03-fedora:1.0` | Crea y arranca el contenedor con una terminal |
| `docker ps -a` | Lista los contenedores, también los detenidos |
| `docker exec -it g03 bash` | Abre otra terminal dentro de un contenedor que ya corre |
| `docker logs g03` | Muestra lo que el contenedor escribió en su salida |
| `docker stop g03` | Detiene el contenedor |
| `docker rm g03` | Elimina el contenedor detenido |
| `docker inspect g03` | Muestra su configuración completa (red, usuario, rutas) |

**Qué hicimos:** Arrancamos el contenedor `g03` con `docker run -it`, dentro comprobamos con `whoami` que somos `estudiante` y con `git --version` que las herramientas están instaladas. Desde otra terminal usamos `docker ps`, `docker exec` y `docker logs`; después lo detuvimos, lo eliminamos y revisamos su configuración con `docker inspect`.

**Comandos:**
```bash
docker run -it --name g03 g03-fedora:1.0
whoami && git --version
# en otra terminal de g03-consola:
docker ps -a
docker exec -it g03 bash
docker logs g03
docker stop g03
docker rm g03
docker inspect g03
date
```

![docker run y docker ps](capturas-vm/s3_03_run_ps.png)

*Figura 3. `docker run`, comandos dentro del contenedor y `docker ps -a`.*

![docker exec y docker logs](capturas-vm/s3_04_exec_logs.png)

*Figura 4. `docker exec` y `docker logs`.*

![docker stop, docker rm y docker inspect](capturas-vm/s3_05_stop_rm_inspect.png)

*Figura 5. `docker stop`, `docker rm`, `docker inspect` y `date`.*

**Significado de las Figuras 3 a 5:** *(completar con lo que salió: nombre y estado del contenedor en `ps`, el usuario `estudiante` en `inspect`, etc.)*

## 3. Docker Hub

Etiquetamos la imagen como `usuario/nombre:versión`, la publicamos, borramos la copia local y la bajamos de nuevo. Nuestro usuario de Docker Hub es `USUARIO_DOCKERHUB`.

**Comandos:**
```bash
docker login
docker tag g03-fedora:1.0 USUARIO_DOCKERHUB/g03-fedora:1.0
docker push USUARIO_DOCKERHUB/g03-fedora:1.0
docker rmi USUARIO_DOCKERHUB/g03-fedora:1.0
docker pull USUARIO_DOCKERHUB/g03-fedora:1.0
date
```

El README de la imagen en Docker Hub dice el nombre del grupo (Grupo 03), la distribución base (Fedora 45), las herramientas instaladas (git, curl, nano, gcc y make) y el comando para usarla:

```bash
docker run -it USUARIO_DOCKERHUB/g03-fedora:1.0
```

**Enlace público de la imagen:** https://hub.docker.com/r/USUARIO_DOCKERHUB/g03-fedora

![El push terminado](capturas-vm/s3_06_push.png)

*Figura 6. `docker push` terminado.*

![Página pública de la imagen en Docker Hub](capturas-vm/s3_07_dockerhub.png)

*Figura 7. Página pública de la imagen en Docker Hub, con la URL a la vista.*

![El pull después de borrar la imagen local](capturas-vm/s3_08_pull.png)

*Figura 8. `docker rmi` y `docker pull` de la imagen desde Docker Hub.*

![El README de la imagen](capturas-vm/s3_09_readme.png)

*Figura 9. README de la imagen en Docker Hub.*

## 4. Kubernetes

En `g03-consola` (con 3 GB de RAM) instalamos Minikube, que trae su propio `kubectl` (se puede escribir `kubectl` o `minikube kubectl --`), y lo arrancamos con el usuario normal, sin `sudo` ni como root. El usuario debe estar en el grupo `docker` y la VM necesita al menos 2 CPU para Minikube.

**Comandos de instalación y arranque:**
```bash
curl -LO https://github.com/kubernetes/minikube/releases/latest/download/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube
minikube start --driver=docker
kubectl get nodes
date
```

Creamos un Deployment con 2 réplicas de nuestra imagen de Docker Hub. Como la imagen no tiene un servicio, el YAML lleva `command: ["sleep", "infinity"]` para que el contenedor no termine. El archivo está en el repositorio: [`k8s/deployment.yaml`](k8s/deployment.yaml).

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: g03-deployment
spec:
  replicas: 2
  selector:
    matchLabels:
      app: g03
  template:
    metadata:
      labels:
        app: g03
    spec:
      containers:
      - name: g03
        image: USUARIO_DOCKERHUB/g03-fedora:1.0
        # La imagen no tiene un servicio: sleep evita que el contenedor termine
        command: ["sleep", "infinity"]
```

**Comandos:**
```bash
kubectl apply -f deployment.yaml
kubectl get pods -o wide
kubectl exec -it NOMBRE-DEL-POD -- bash
git --version && whoami          # dentro del pod
exit
kubectl scale deployment g03-deployment --replicas=4
kubectl get pods
kubectl delete pod NOMBRE-DEL-POD
kubectl get pods
date
```

![kubectl get nodes con el nodo Ready](capturas-vm/s3_10_nodes.png)

*Figura 10. `kubectl get nodes` con el nodo `minikube` en estado `Ready`.*

![YAML en el repositorio y kubectl get pods -o wide con 2 réplicas](capturas-vm/s3_11_yaml_pods.png)

*Figura 11. `deployment.yaml` en el repositorio y `kubectl get pods -o wide` con 2 réplicas.*

![git --version y whoami dentro del pod](capturas-vm/s3_12_exec_pod.png)

*Figura 12. `git --version` y `whoami` dentro del pod.*

![get pods con 4 réplicas, antes y después de borrar un pod](capturas-vm/s3_13_scale_delete.png)

*Figura 13. `kubectl get pods` con 4 réplicas, antes y después de borrar un pod.*

**Quién recrea el pod borrado:** el Deployment. Él crea un ReplicaSet y el ReplicaSet se encarga de que siempre haya 4 pods corriendo. Al borrar uno, el ReplicaSet ve que quedan 3 y crea otro para volver a 4.

## 5. Sitio web

El sitio completo cumple el contenido mínimo:

* Portada con el objetivo, los integrantes y lo que hizo cada uno: [ver la portada](./).
* Distribuciones elegidas (Fedora Workstation 45, Ubuntu Server 26.04 LTS y fedora:45), con la versión y la [ficha de verificación](plan/ficha-version.md).
* Una página por sprint: [Sprint 0](sprint-0.md), [Sprint 1](sprint-1.md), [Sprint 2](sprint-2.md) y Sprint 3 (esta página).
* Cuadro comparativo del instalador de su distribución, de mínimo 6 filas (en la portada).
* Conclusiones: un párrafo por integrante, con su nombre, de 4 a 6 líneas (en la portada).
* Declaración de uso de inteligencia artificial y enlace al repositorio (en la portada).
* Abre sin iniciar sesión.

## Código del sprint

El código del Grupo 3 es **YD03-KAKL** (publicado por el docente). Se guarda en el home del usuario principal de las dos VMs (`g03-grafica` y `g03-consola`).

**Comandos:**
```bash
echo "YD03-KAKL" > codigo_sprint3.txt
cat codigo_sprint3.txt
date
```

![Código guardado en ambas máquinas virtuales](capturas-vm/codigosprint3.png)

*Figura 14. Código guardado en ambas máquinas virtuales.*

## Video del sprint (5 minutos)

Máximo 5 minutos (lo que pase del tiempo no se evalúa), pantalla continua y sin cortes, en YouTube (público o no listado). En el video se muestra el código con `cat codigo_sprint3.txt` y `date`. Cada integrante muestra su parte, dice su nombre y qué hizo en los primeros 10 segundos, y aparece su cara.

**Enlace del video:** *(pegar aquí el enlace de YouTube, público o no listado)*

## Lo que hizo cada integrante en este sprint

| Integrante | Qué hizo | Commits |
| :--- | :--- | :--- |
| Jhoan Mina | *(completar)* | *(n)* |
| David Campiño | *(completar)* | *(n)* |
| Howard López | *(completar)* | *(n)* |
