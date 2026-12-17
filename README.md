# Proyecto Final · Sistemas Operativos 750001C

**Grupo 03 · Universidad del Valle · Tecnología en Desarrollo de Software · Semestre 2026-2.**

## Objetivo

Montar dos máquinas virtuales con Linux en VirtualBox, configurarlas, publicar en Docker Hub una imagen propia, desplegarla en Kubernetes y contar lo que hicimos en este sitio.

## Integrantes y lo que hizo cada uno

| Integrante | Parte del proyecto |
|---|---|
| Jhoan Sebastian Mina Zuñiga | Coordinación y repositorio |
| José David Campiño Cadena | Máquinas virtuales y red; seguridad y usuarios |
| Howard Esteban López Palacios | Scripts y procesos; Docker; sitio web y videos |

## Distribuciones del grupo

| VM gráfica | VM de consola | Imagen base del Dockerfile |
|---|---|---|
| Fedora Workstation 45 | Ubuntu Server 26.04 LTS | Fedora (fedora:45) |

La versión elegida y su verificación están en la [ficha de versión](plan/ficha-version.md). El reparto del trabajo está en el [plan de trabajo](plan/plan-de-trabajo.md).

## Páginas del proyecto

- [Sprint 0 · Arranque, paso a paso](sprint-0.md)
- [Sprint 1 · Montaje](sprint-1.md)
- [Sprint 2 · Servicios](sprint-2.md)
- [Sprint 3 · Cierre](sprint-3.md)

## Cuadro comparativo del instalador

Comparamos el instalador de la VM gráfica (Fedora Workstation 45) con el de la VM de consola (Ubuntu Server 26.04 LTS), según lo que vimos al instalarlas en el [Sprint 1](sprint-1.md) y la [ficha de versión](plan/ficha-version.md).

| Aspecto | Fedora Workstation 45 (`g03-grafica`) | Ubuntu Server 26.04 LTS (`g03-consola`) |
|---|---|---|
| Instalador | Anaconda, con interfaz web | Instalador del servidor de Ubuntu (Subiquity) |
| Interfaz | Gráfica: se maneja con el mouse, como una página web | De texto en la terminal: se maneja con el teclado |
| Arranque | Arranca el sistema en vivo con escritorio y desde ahí se lanza la instalación | No hay escritorio: arranca directo en el instalador |
| Particionado manual | Sí: «Mount point assignment» o «Launch storage editor» en el menú ⋮ | Sí: opción «Custom storage layout» |
| Particiones que creamos | `/` 12 GB, `swap` 2 GB y `/home` 12,8 GB | `/` 5 GB, `/var` 10 GB, `swap` 1 GB y `/home` 1 GB |
| Usuario principal | Se crea durante la instalación | Se crea durante la instalación |
| SSH | El instalador no lo pregunta; se configura después | Ofrece instalar el servidor OpenSSH durante la instalación |
| Software adicional | Instala el escritorio GNOME y sus aplicaciones; lo demás se agrega después con `dnf` | Instala solo el sistema base; lo demás se agrega después con `apt` |
| RAM | Recomendada: 4 GB. Le asignamos 8 GB | Mínimo oficial: 1,5 GB. Le asignamos 2 GB y luego 4 GB |
| Firewall tras instalar | `firewalld`, instalado y activo | `ufw`, instalado pero desactivado |

## Conclusiones

**Jhoan Sebastian Mina Zuñiga.** Mi parte fue coordinar el grupo y mantener el repositorio y el sitio. Aprendí que un proyecto con varias personas necesita orden: ramas, commits claros y un plan de trabajo que todos conozcan. También entendí cómo se conectan las piezas, desde la VM hasta el contenedor y el despliegue en Kubernetes. Lo más difícil fue juntar el trabajo de los tres en un solo sitio sin que se pisara. Me llevo más seguridad con Git, GitHub Pages y la documentación técnica.

**José David Campiño Cadena.** Me encargué de las máquinas virtuales, la red, la seguridad y los usuarios, y en el Sprint 3 de Docker y Kubernetes. Aprendí que una buena decisión al instalar, como el tamaño de las particiones, afecta todo lo que viene después: con `/home` de solo 1 GB tuvimos que mover Minikube a `/var` para que cupiera. También aprendí a leer los errores con calma y a resolverlos paso a paso. Me llevo la idea de que un contenedor y un pod no se arreglan a mano: Kubernetes los recrea solo.

**Howard Esteban López Palacios.** Trabajé en los scripts, el Dockerfile, el sitio web y los videos. Aprendí a construir una imagen desde cero con una distribución base, a instalar herramientas con `dnf` y a crear un usuario sin permisos de administrador para no correr todo como root. También vi por qué conviene escribir cada paso con su comando y su captura: así es más fácil repetirlo y explicarlo. Lo más complicado fue coordinar los videos para que cada uno mostrara su parte.

## Uso de inteligencia artificial

Usamos Claude para apoyarnos en la construccion del sitio y para [entender errores / aprender comandos]. No usamos IA para producir las capturas, los videos ni las explicaciones, que escribimos nosotros.

## Repositorio

[github.com/Jhoan09/proyecto-so-g03](https://github.com/Jhoan09/proyecto-so-g03)



