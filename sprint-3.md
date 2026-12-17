# Sprint 3 · Cierre

[Volver al inicio](./)

- **Qué se pide en este sprint (5 puntos):** Dockerfile, contenedor, Docker Hub, Kubernetes y sitio web.
- **Qué se entrega en el campus:** el enlace del sitio.
- **Qué más:** video de 5 minutos, 2 commits por integrante (mínimo), `codigo_sprint3.txt` en el home del usuario principal de las dos VMs, el Dockerfile y el YAML en el repositorio y la imagen pública en Docker Hub.
- **Responsables:** Howard López (configuración inicial del Dockerfile y YAML), Jhoan Mina (revisión del sitio, estructura y entrega en el campus), David Campiño (ejecución y validación completa de Docker, publicación en Docker Hub, despliegue y pruebas en Kubernetes/Minikube, solución de incidencias de entorno y revisión de capturas).
- **En cada captura de terminal** se ven el prompt (`usuario@equipo`) y la fecha del sistema: corre `date` al final de cada comando que vayas a capturar. Las capturas van completas, sin recortes ni ediciones.
- Docker y Minikube se ejecutan en `g03-consola` (Ubuntu Server 26.04 LTS), que para este sprint fue ampliada a **4 GB de RAM y 4 CPU** (3.3 GiB útiles visibles en `free -h`, con la VM apagada en VirtualBox). La imagen base es `fedora:45`.

---

## 1. Dockerfile

Partimos de la imagen base asignada al grupo 03, **Fedora 45** (`fedora:45`). Con su gestor de paquetes (`dnf`) instalamos `git`, `curl`, un editor (`nano`) y un compilador (`gcc` y `make`), y creamos un usuario sin permisos de administrador. Cada instrucción lleva un comentario. El archivo está en el repositorio: [`docker/Dockerfile`](docker/Dockerfile).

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

**Significado de la Figura 2:** `docker build` ejecuta cada instrucción del Dockerfile y crea la imagen `g03-fedora` con la etiqueta `1.0`. `docker images` confirma que ya está disponible en la máquina local.

---

## 2. Contenedor

Ejecutamos un contenedor interactivo con la imagen y mostramos cada comando: `run`, `ps`, `exec`, `logs`, `stop`, `rm` e `inspect`.

| Comando | Qué hace |
| :--- | :--- |
| `docker run -it --name g03 g03-fedora:1.0` | Crea y arranca el contenedor con una terminal interactiva |
| `docker ps -a` | Lista los contenedores, incluyendo los detenidos |
| `docker start g03` | Vuelve a encender un contenedor detenido |
| `docker exec -it g03 bash` | Abre otra terminal dentro de un contenedor que ya corre |
| `docker logs g03` | Muestra lo que el contenedor escribió en su salida |
| `docker stop g03` | Detiene el contenedor |
| `docker rm g03` | Elimina el contenedor detenido |
| `docker inspect g03` | Muestra su configuración completa en JSON (estado, red, rutas) |

**Qué hicimos:** Arrancamos el contenedor `g03` con `docker run -it`, dentro comprobamos con `whoami` que somos `estudiante` y con `git --version` que las herramientas están instaladas (`git version 2.56.1`). Tras salir del contenedor, ejecutamos `docker ps -a` en el host `g03-consola`. Después lo encendimos con `docker start g03`, entramos nuevamente con `docker exec -it g03 bash`, revisamos el historial con `docker logs g03`, lo detuvimos con `docker stop g03`, inspeccionamos su configuración con `docker inspect g03 | head -n 35` y lo eliminamos con `docker rm g03`.

**Comandos:**
```bash
docker run -it --name g03 g03-fedora:1.0
whoami && git --version
exit

# En el host g03-consola:
docker ps -a
date

docker start g03
docker exec -it g03 bash
exit
docker logs g03
date

docker stop g03
docker inspect g03 | head -n 35
docker rm g03
date
```

![docker run y docker ps](capturas-vm/s3_03_run_ps.png)

*Figura 3. `docker run`, verificación de `whoami` y `git --version` dentro del contenedor, y `docker ps -a` en el host.*

![docker exec y docker logs](capturas-vm/s3_04_exec_logs.png)

*Figura 4. `docker start`, `docker exec -it g03 bash` y `docker logs g03`.*

![docker stop, docker rm y docker inspect](capturas-vm/s3_05_stop_rm_inspect.png)

*Figura 5. `docker stop g03`, `docker inspect g03 | head -n 35`, `docker rm g03` y `date`.*

**Significado de las Figuras 3 a 5:**
* En la **Figura 3**, dentro del contenedor `81cfbb0a89c4`, `whoami` confirma que el usuario por defecto es `estudiante` y `git --version` devuelve `2.56.1`. Al salir y ejecutar `docker ps -a`, el contenedor aparece registrado con nombre `g03`, imagen `g03-fedora:1.0` y estado `Exited (127)`.
* En la **Figura 4**, `docker start g03` reactiva el contenedor, `docker exec -it g03 bash` permite abrir una sesión interactiva como `estudiante`, y `docker logs g03` recupera toda la salida previa generada en el contenedor.
* En la **Figura 5**, `docker stop g03` detiene el contenedor de forma controlada; `docker inspect g03` muestra sus metadatos clave (`"Id"`, `"Name": "/g03"`, `"Status": "exited"`, `"Platform": "linux"`, `"Driver": "overlayfs"`); finalmente `docker rm g03` lo elimina del sistema.

---

## 3. Docker Hub

Etiquetamos la imagen como `usuario/nombre:versión`, la publicamos en Docker Hub, borramos la etiqueta local y la descargamos de nuevo para comprobar que es pública y funcional. Nuestro usuario público de Docker Hub es **`josecampinoc`**.

**Comandos:**
```bash
docker login
docker tag g03-fedora:1.0 josecampinoc/g03-fedora:1.0
docker push josecampinoc/g03-fedora:1.0
docker rmi josecampinoc/g03-fedora:1.0
docker pull josecampinoc/g03-fedora:1.0
date
```

El README de la imagen en Docker Hub indica el grupo (Grupo 03), la distribución base (Fedora 45), el usuario (`estudiante`), las herramientas instaladas (`git`, `curl`, `nano`, `gcc` y `make`) y el comando para usarla:

```bash
docker run -it josecampinoc/g03-fedora:1.0
```

**Enlace público de la imagen:** [https://hub.docker.com/r/josecampinoc/g03-fedora](https://hub.docker.com/r/josecampinoc/g03-fedora)

![El push terminado](capturas-vm/s3_06_push.png)

*Figura 6. `docker login`, `docker tag` y `docker push josecampinoc/g03-fedora:1.0` terminado.*

![Página pública de la imagen en Docker Hub](capturas-vm/s3_07_dockerhub.png)

*Figura 7. Página pública de la imagen `josecampinoc/g03-fedora` en Docker Hub mostrando el tag `1.0` (183.1 MB).*

![El pull después de borrar la imagen local](capturas-vm/s3_08_pull.png)

*Figura 8. `docker rmi` y `docker pull` de `josecampinoc/g03-fedora:1.0` desde Docker Hub.*

![El README de la imagen](capturas-vm/s3_09_readme.png)

*Figura 9. README de la imagen en Docker Hub.*

---

## 4. Kubernetes

En `g03-consola` instalamos **Minikube** (`v1.39.0`) y configuramos un alias para su `kubectl` integrado (`v1.37.0`). Para evitar que la partición `/home` (de 974 MB) se llenara durante la descarga, redirigimos `MINIKUBE_HOME` a `/var/minikube` (donde había 7.5 GB libres). Lo arrancamos con el usuario normal `g03`, sin `sudo`, asignando 2048 MB de RAM y 2 CPU al clúster.

**Comandos de instalación, configuración y arranque:**
```bash
sudo mkdir -p /var/minikube
sudo chown -R g03:g03 /var/minikube
export MINIKUBE_HOME=/var/minikube
echo 'export MINIKUBE_HOME=/var/minikube' >> ~/.bashrc

curl -LO https://github.com/kubernetes/minikube/releases/latest/download/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube
minikube start --driver=docker --memory=2048 --cpus=2

alias kubectl="minikube kubectl --"
echo 'alias kubectl="minikube kubectl --"' >> ~/.bashrc
kubectl get nodes
date
```

Creamos un `Deployment` con 2 réplicas de nuestra imagen pública en Docker Hub. Como la imagen no levanta un servicio de red, el YAML incluye `command: ["sleep", "infinity"]` para mantener el contenedor activo. El archivo está en el repositorio: [`k8s/deployment.yaml`](k8s/deployment.yaml).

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
          image: josecampinoc/g03-fedora:1.0
          # La imagen no tiene un servicio: sleep evita que el contenedor termine
          command: ["sleep", "infinity"]
```

**Comandos de despliegue, verificación, escalado y auto-recuperación:**
```bash
kubectl apply -f k8s/deployment.yaml
kubectl get pods -o wide
date

POD=$(kubectl get pods -l app=g03 -o jsonpath='{.items[0].metadata.name}')
kubectl exec -it "$POD" -- bash -c "whoami && cat /etc/redhat-release"
date

kubectl scale deployment g03-deployment --replicas=3
kubectl get pods
POD_BORRAR=$(kubectl get pods -l app=g03 -o jsonpath='{.items[0].metadata.name}')
kubectl delete pod "$POD_BORRAR"
kubectl get pods
date
```

![kubectl get nodes con el nodo Ready](capturas-vm/s3_10_nodes.png)

*Figura 10. `kubectl get nodes` con el nodo `minikube` en estado `Ready` (`v1.37.0`).*

![YAML en el repositorio y kubectl get pods -o wide con 2 réplicas](capturas-vm/s3_11_yaml_pods.png)

*Figura 11. `kubectl apply -f k8s/deployment.yaml` y `kubectl get pods -o wide` con las 2 réplicas en estado `Running` (`10.244.0.3` y `10.244.0.4`).*

![whoami y versión de Fedora dentro del pod](capturas-vm/s3_12_exec_pod.png)

*Figura 12. `kubectl exec` mostrando `estudiante` y `Fedora release 45 (Forty Five)` dentro del pod.*

![get pods con 3 réplicas, antes y después de borrar un pod](capturas-vm/s3_13_scale_delete.png)

*Figura 13. `kubectl get pods` escalado a 3 réplicas, eliminación de `g03-deployment-96888cd8c-dckx2` y creación automática del reemplazo `g03-deployment-96888cd8c-z4zk7`.*

**Quién recrea el pod borrado:** El **Deployment** gestiona un **ReplicaSet**, el cual vigila continuamente que el estado real coincida con el estado deseado (3 réplicas activas). Al eliminar el pod `g03-deployment-96888cd8c-dckx2`, el ReplicaSet detectó que solo quedaban 2 pods y creó automáticamente el pod `g03-deployment-96888cd8c-z4zk7` para restaurar las 3 réplicas.

---

## 5. Incidencias encontradas y soluciones aplicadas

Durante la ejecución técnica en `g03-consola` se presentaron y resolvieron los siguientes problemas:

| # | Incidencia / Error | Causa raíz | Solución aplicada |
| :--- | :--- | :--- | :--- |
| 1 | `bash: docker: command not found` al ejecutar `docker ps -a` | El comando se ejecutó dentro del contenedor `g03` (que no tiene Docker instalado) en lugar de la terminal del host. | Se salió del contenedor con `exit` y se ejecutaron los comandos de administración de Docker desde `g03@g03-consola`. |
| 2 | Repositorio `grupo03/g03-fedora` vacío en Docker Hub | El repositorio inicial creado no tenía ningún tag publicado (`Empty repository`). | Se publicó la imagen desde la cuenta propia `josecampinoc` (`josecampinoc/g03-fedora:1.0`) y se actualizó la referencia en `k8s/deployment.yaml`. |
| 3 | `no space left on device` en `/home/g03/.minikube` | La partición `/home` (`/dev/sda5`) tenía solo 974 MB y llegó al 100% al descargar `kicbase`. | Se creó `/var/minikube` en la partición `/var` (7.5 GB libres), se exportó `MINIKUBE_HOME=/var/minikube` y se limpiaron los archivos temporales de `/home`. |
| 4 | `watchdog: BUG: soft lockup - CPU#0 stuck` y `rcu_preempt stall` | La VM solo veía ~2.6 GiB de RAM y 2 CPU, saturándose al descomprimir `kicbase` y levantar el contenedor de Minikube. | Se apagó la VM en VirtualBox, se amplió a **4 GB de RAM y 4 CPU** (`3.3 GiB` visibles en `free -h`) y se inició Minikube con `--memory=2048 --cpus=2`. |
| 5 | `Command 'kubectl' not found` | El sistema sugería instalar `kubectl` vía `snap --classic`, innecesario y costoso en disco. | Se configuró el alias `alias kubectl="minikube kubectl --"` en `~/.bashrc` para usar el binario integrado de Minikube. |
| 6 | Error de indentación en `k8s/deployment.yaml` | La línea `- name: g03` estaba alineada al margen izquierdo en lugar de anidada bajo `containers:`. | Se corrigió la indentación YAML a 2 espacios por nivel y se actualizó la imagen a `josecampinoc/g03-fedora:1.0` antes de hacer `kubectl apply`. |

---

## 6. Sitio web

El sitio completo cumple el contenido mínimo:

- Portada con el objetivo, los integrantes y lo que hizo cada uno: [ver la portada](./).
- Distribuciones elegidas (`Fedora Workstation 45`, `Ubuntu Server 26.04 LTS` y `fedora:45`), con la versión y la [ficha de verificación](plan/ficha-version.md).
- Una página por sprint: [Sprint 0](sprint-0.md), [Sprint 1](sprint-1.md), [Sprint 2](sprint-2.md) y Sprint 3 (esta página).
- Cuadro comparativo del instalador de su distribución, de mínimo 6 filas (en la portada).
- Conclusiones: un párrafo por integrante, con su nombre, de 4 a 6 líneas (en la portada).
- Declaración de uso de inteligencia artificial y enlace al repositorio (en la portada).
- Abre sin iniciar sesión.

---

## 7. Código del sprint

El código del Grupo 3 es **`YD03-KAKL`** (publicado por el docente). Se guarda en el home del usuario principal de las dos VMs (`g03-grafica` y `g03-consola`).

**Comandos:**
```bash
echo "YD03-KAKL" > codigo_sprint3.txt
cat codigo_sprint3.txt
date
```

![Código guardado en ambas máquinas virtuales](capturas-vm/codigoSprint3.png)

*Figura 14. Código `YD03-KAKL` guardado en ambas máquinas virtuales.*

---

## 8. Video del sprint (5 minutos)

Máximo 5 minutos (lo que pase del tiempo no se evalúa), pantalla continua y sin cortes, en YouTube (público o no listado). En el video se muestra el código con `cat codigo_sprint3.txt` y `date`. Cada integrante muestra su parte, dice su nombre y qué hizo en los primeros 10 segundos, y aparece su cara.

<iframe width="560" height="315" src="https://www.youtube.com/watch?v=xrRHRqxxxio" title="Sprint 2" frameborder="0" allowfullscreen></iframe>

**Enlace del video:** [https://youtu.be/xrRHRqxxxio](https://youtu.be/xrRHRqxxxio)

---

## 9. Lo que hizo cada integrante en este sprint

| Integrante | Qué hizo | Commits |
| :--- | :--- | :---: |
| **David Campiño** | Ejecutó y validó el ciclo completo de Docker en `g03-consola` (`build`, `run`, `ps`, `exec`, `logs`, `stop`, `inspect`, `rm`), publicó y verificó la imagen pública `josecampinoc/g03-fedora:1.0` en Docker Hub (`push`, `rmi`, `pull` y README), resolvió los fallos de espacio en `/home` (`MINIKUBE_HOME=/var/minikube`) y congelamientos de CPU/RAM en VirtualBox, corrigió la indentación e imagen en `k8s/deployment.yaml`, desplegó Minikube/Kubernetes, verificó `kubectl exec`, escaló a 3 réplicas y comprobó la auto-recuperación. También tomó, organizó y subió todas las capturas de evidencia y actualizó `sprint-3.md`. | 5 |
| **Jhoan Mina** | Me encargue de organizar y estructurar la pagina como un estilo guía y proceso de elaboración para este sprint 3, complete la portada con el cuadro comparativo del instalador, las conclusiones y la declaración de uso de inteligencia artificial y las conclusiones junto con la coordinación para hacer el video y subirlo a YouTube | 8 |
| **Howard López** | Creó la estructura inicial de `docker/Dockerfile` y `k8s/deployment.yaml` y preparó el repositorio base del Sprint 3. | 11 |
