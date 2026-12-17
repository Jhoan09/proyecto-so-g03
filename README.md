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

Con el proyecto aprendimos a montar todo el recorrido completo: instalamos dos máquinas virtuales, les configuramos la red, los usuarios, el SSH y el firewall, armamos una imagen con Docker, la subimos a Docker Hub y la corrimos en Kubernetes con Minikube. Lo que más nos marcó fue que algo que se decide al principio se siente al final. Como dejamos /home de solo 1 GB, Minikube no cabía y tocó moverlo a /var. También nos quedó claro que en Kubernetes uno no vuelve a levantar el pod a mano: si se borra, el Deployment lo crea otra vez.

Además de lo técnico, nos sirvió aprender a trabajar los tres sobre el mismo repositorio y a dejar cada paso con su comando, su captura y su explicación. Hubo errores de espacio en disco y la máquina se congelaba por la CPU y la RAM en VirtualBox, y la mayoría se arreglaron leyendo bien el mensaje y probando con calma. Al final nos sentimos más cómodos con Linux, Git, Docker y Kubernetes, y entendimos que documentar mientras se hace ahorra mucho tiempo después.

## Uso de inteligencia artificial

Usamos Claude y Gemini para apoyarnos en la construcción del sitio y para entender errores o aprender comandos tanto en las maquinas como en el git hub, no usamos IA para producir las capturas, los videos ni las explicaciones, que escribimos nosotros.

## Repositorio

[github.com/Jhoan09/proyecto-so-g03](https://github.com/Jhoan09/proyecto-so-g03)



