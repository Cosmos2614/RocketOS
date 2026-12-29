# Actualizar RocketOS

La actualización 0.1.2 mantiene Debian 12 Bookworm y usa el repositorio firmado desde
https://raw.githubusercontent.com/Cosmos2614/RocketOS-APT/main.
La infraestructura de GitHub sirve los archivos y APT comprueba las firmas
OpenPGP del archivo de RocketOS.

## Actualizar a RocketOS 0.1.2

Con el repositorio ya habilitado ejecuta:

```sh
sudo apt update
apt list --upgradable
sudo apt full-upgrade
```

Los paquetes rocketos-base y rocketos-release deben quedar en 0.1.2. Comprueba
la versión con `cat /etc/os-release` y las limitaciones de soporte con
`check-support-status`. La decisión de instalar sigue siendo del usuario.

## Activar el repositorio en imágenes anteriores

Descarga el paquete [rocketos-release 0.1.2](https://github.com/Cosmos2614/RocketOS-APT/raw/refs/heads/main/pool/main/r/rocketos-release/rocketos-release_0.1.2_all.deb)
desde el repositorio oficial. Desde la carpeta de descarga ejecuta

```sh
sudo apt install ./rocketos-release_0.1.2_all.deb
sudo apt update
apt list --upgradable
sudo apt upgrade
```

El paquete instala el llavero público y la fuente APT. La huella de la clave es
`D940 6B3D D0CD 7D28 579F 0F62 D161 1768 F9CC 0885`.
Esta clave vence el 27 de diciembre de 2028 y requiere renovación antes de esa fecha.
La ISO y el rootfs WSL 0.1.2 incluyen el paquete de configuración. Los rootfs
WSL construidos por el script anterior no lo incluían.

Si APT rechaza una firma, detén la actualización y revisa la clave y la dirección
del repositorio. Mantén activadas sus comprobaciones de autenticidad.

## Reparar las fuentes de un WSL anterior

Solo para rootfs WSL anteriores a 0.1.2: comprueba si faltan las fuentes
`bookworm-security` y `bookworm-updates` en `/etc/apt/sources.list` y
`/etc/apt/sources.list.d/`. Si faltan, añádelas sin sustituir el mirror
Bookworm que ya utilices:

```sh
sudo tee /etc/apt/sources.list.d/rocketos-bookworm-maintenance.list <<'SOURCES'
deb [signed-by=/usr/share/keyrings/debian-archive-keyring.gpg] https://deb.debian.org/debian bookworm-updates main
deb [signed-by=/usr/share/keyrings/debian-archive-keyring.gpg] https://deb.debian.org/debian-security bookworm-security main
SOURCES
sudo apt update
sudo apt full-upgrade
```

Las imágenes WSL 0.1.2 ya incorporan estas fuentes. Su importación no modifica
otras distribuciones WSL existentes.

## Retirar el instalador de una instalación antigua en disco

Las nuevas instalaciones 0.1.2 retiran Calamares al terminar. En una
instalación anterior ya arrancada desde su disco puedes ejecutar:

```sh
sudo apt purge calamares calamares-settings-debian
sudo apt autoremove --purge
```

Revisa las listas que muestra APT antes de confirmar. Estos pasos son para
el sistema instalado; conserva Calamares en una sesión live que vayas a usar
para instalar. La actualización de rocketos-base no purga aplicaciones por
su cuenta ni elimina QtWebKit cuando otra aplicación todavía lo necesita.

La siguiente migración de base se describe en [el plan de Debian 13](debian-13-plan.md).

## Publicar una actualización

Construye los paquetes con una versión superior mediante `config/release.env`
o `ROCKETOS_VERSION`. Copia los paquetes al árbol `pool/` de RocketOS-APT,
regenera `Packages`, `Packages.gz` y `Release`, y firma el índice con la clave
de archivo. La clave privada se conserva fuera de ambos repositorios.

```sh
REPO_DIR=/ruta/RocketOS-APT \
ROCKETOS_GPG_KEY_FPR=D9406B3DD0CD7D28579F0F62D1611768F9CC0885 \
GNUPGHOME=/ruta/privada/del/llavero \
bash scripts/sign-repo.sh
```

Publica juntos los paquetes y sus índices firmados. El certificado X.509
MR-MARS.cer se usa por separado con rocketos-verify para archivos CMS.
