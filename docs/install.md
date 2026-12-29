# Instalar RocketOS 0.1.2 "Ignition"

RocketOS fue creado por **Mr.Mars**.

Hay dos formas de usar RocketOS: como distro de WSL2, o arrancando/instalando la
ISO live con entorno gráfico.

## Opción A — WSL2 (`wsl --import`)

Requisitos: Windows con WSL2 habilitado.

1. Construye (o descarga, cuando haya Release) `out/rootfs/RocketOS-rootfs.tar.gz`
   y `out/kernel/vmlinux`.
2. Copia el kernel al host:
   ```powershell
   mkdir C:\RocketOS\kernel
   copy out\kernel\vmlinux C:\RocketOS\kernel\vmlinux
   ```
3. Copia `config/wsl/.wslconfig` a `%UserProfile%\.wslconfig` (ajusta
   `memory`/`processors`/`swap` a tu equipo).
4. Importa la instancia:
   ```powershell
   wsl --import RocketOS C:\RocketOS\instancia RocketOS-rootfs.tar.gz
   ```
5. Reinicia WSL para que recoja el `.wslconfig` y el kernel:
   ```powershell
   wsl --shutdown
   wsl -d RocketOS
   ```
6. Dentro de RocketOS, el usuario `rocket` ya tiene `sudo` y pertenece al grupo
   `docker`. Verifica que systemd está activo:
   ```bash
   systemctl is-system-running
   ```

## Opción B — ISO live / instalación en disco

1. Construye (o descarga) `out/iso/RocketOS-0.1.2-Ignition-amd64.iso`.
2. Verifica la integridad:
   ```bash
   sha256sum -c RocketOS-0.1.2-Ignition-amd64.iso.sha256
   ```
3. Grábala en un USB (p. ej. con `dd`, Rufus o Ventoy) o móntala directamente en
   una máquina virtual.
4. Arranca desde el USB/ISO: entra a un escritorio XFCE en vivo, con red,
   Firefox y el instalador gráfico Calamares en el menú de aplicaciones.
   La cuenta de la sesión live es `rocket`; si el instalador solicita una
   contraseña de autenticación, introduce `live`. Durante la instalación se
   crea una cuenta nueva con la contraseña que tú elijas.
5. Para instalar en disco de forma permanente, abre Calamares y sigue el
   asistente (particionado, usuario, zona horaria). El instalador que trae esta
   versión (0.1) es el genérico de Debian; el branding propio de RocketOS llega
   en la 0.2.

## Descarga opcional de Laboratorio de Lenguajes

En XFCE, abre **Descargar Laboratorio de Lenguajes** desde el menú de
aplicaciones. También puedes abrir la [versión 1.5.1 de Laboratorio de Lenguajes](https://github.com/Cosmos2614/Laboratorio-de-lenguajes/releases/tag/v1.5.1)
y elegir `laboratorio-de-lenguajes_1.5.1_amd64.deb` para RocketOS de 64 bits.
La aplicación se descarga por separado.

## Actualizar el sistema

Para descargar aplicaciones opcionales abre
[Aplicaciones de RocketOS](https://github.com/Cosmos2614/RocketOS-APT#descargar-aplicaciones).
Descarga el catálogo e instala su archivo con
`sudo apt install ./rocketos-apps_0.1.1-1_all.deb` desde la carpeta de descarga.
El catálogo aparece como **Aplicaciones de RocketOS** en XFCE. Ofrece VLC,
Python 3, LibreOffice, GIMP, Inkscape, Audacity, Geany, Git y Synaptic.
Las futuras compilaciones de la ISO incluyen el acceso **Descargar aplicaciones
de RocketOS** a esta página.

La ISO 0.1.2 incluye el repositorio APT firmado de RocketOS (ver
`docs/update.md`). Para actualizar ejecuta:

```bash
sudo apt update && sudo apt full-upgrade
```

RocketOS nunca actualiza nada por sí solo ni ejecuta `apt upgrade`
automáticamente — la decisión de actualizar es siempre del usuario.

## Verificar archivos firmados por Mr.Mars

`rocketos-base` instala el certificado público de firma de código de Mr.Mars.
Para verificar un archivo con su firma separada en formato CMS DER, ejecuta
`rocketos-verify archivo archivo.sig.der`. Solo usa el archivo si el comando
termina con código 0. La huella SHA-256 del certificado es
`58:3B:09:0C:F1:7A:DD:45:37:2D:8A:FB:D0:B6:7E:B3:E9:1E:0E:D0:44:44:D8:FE:E7:F4:BA:0A:01:1C:FA:C0`.

El verificador usa el certificado exclusivamente para estas firmas. APT usa
por separado la clave OpenPGP del repositorio.

## Construir la ISO 0.1.2

Cada tarea puede usar el checkout existente. Desde la raíz del proyecto ejecuta
`./build.sh iso`. Como usuario normal, el comando construye la imagen Docker
definida en `packaging/Dockerfile.iso-builder` y genera la ISO sin montajes
privilegiados. Como root en Debian, instala previamente las dependencias con
`bash scripts/bootstrap.sh`.

La construcción usa mmdebstrap, el kernel estándar de Debian y GRUB para BIOS
y UEFI. El resultado y su SHA-256 quedan en `out/iso/`. La compilación requiere
Internet, cuatro trabajos por defecto y espacio para el sistema descomprimido.
`JOBS` permite ajustar el paralelismo. Los juegos opcionales se incluyen con
`ROCKETOS_INCLUDE_EXTRAS=1 ./build.sh iso`.

El instalador incluye localmente sus dependencias de arranque. La compatibilidad
con Secure Boot necesita validación adicional.

## Construir el rootfs WSL 0.1.2

Ejecuta `./build.sh rootfs`. Como usuario normal utiliza el mismo constructor
Docker que la ISO. Produce `out/rootfs/RocketOS-rootfs.tar.gz`, su SHA-256
y el manifiesto de paquetes. Incluye las fuentes Bookworm, Bookworm updates y
Debian Security, además del llavero y la fuente firmada de RocketOS.

El kernel WSL se construye por separado. Estas imágenes requieren validar
la importación y el arranque en Windows con WSL2.
