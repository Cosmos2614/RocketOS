# Validación de RocketOS 0.1.2

## Construcción y paquetes

- ISO generada con `./build.sh iso` y comprobación SHA-256 correcta:
  `449f4fd14dc32a91077d95032ae16c5e2a32892ba91765d7e585fe2c5c5b87fc`.
- Rootfs generado con `./build.sh rootfs` y SHA-256 comprobado:
  `cf92e47fd8f6ca5006252171e72a6332b85d566f30e668c407fd5e1b5977a75b`.
- La prueba de regresión construye paquetes con versiones 0.1.2 y 0.9.7 y
  comprueba que la identidad del sistema coincide con el control Debian.
- Actualización real en contenedor desde rocketos-base y rocketos-release
  0.1.1 a 0.1.2, usando el índice local firmado y la clave ya instalada en
  0.1.1. La versión final es correcta y `dpkg --audit` está limpio.
- Los paquetes anteriores del repositorio APT se conservan; se regeneran
  sus índices sin volver a construir aplicaciones ya publicadas.
- Tras publicar, APT acepta el índice firmado servido por HTTPS desde GitHub,
  encuentra 0.1.2 y descarga ambos paquetes. Sus SHA-256 coinciden con los
  paquetes verificados antes de publicar.

## Rootfs WSL

El archivo final se extrajo y comprobó en un contenedor. Contiene las fuentes
Bookworm, Bookworm updates, Debian Security y RocketOS con su llavero. La
actualización autenticada de APT termina correctamente y la simulación de
full-upgrade no propone cambios. Están instalados rocketos-base y
rocketos-release 0.1.2, Docker y debian-security-support. El usuario rocket
pertenece a sudo y docker, y puede ejecutar sudo sin contraseña según el
perfil WSL del proyecto. La zona horaria UTC está presente.

Para el chroot de prueba se montaron temporalmente los nodos /dev/null,
/dev/random, /dev/urandom y /dev/zero y el almacén de certificados de la
sesión de pruebas. Esos montajes no forman parte del tar publicado. No se ha
probado la importación ni el arranque en Windows.

## ISO final en UEFI

QEMU amd64 con OVMF, TCG, 2 CPU virtuales, 2560 MiB de RAM, sin red y Secure
Boot desactivado. Arranque desde la ISO final hasta XFCE con el fondo de
Mr.Mars. La sesión live se desbloquea con la cuenta rocket y contraseña live.

## Instalación BIOS

Prueba con la ISO final, QEMU TCG, 4 CPU virtuales, 4096 MiB de RAM y
un disco qcow2 privado de 24 GiB. La máquina virtual carece de red. Se añade
temporalmente `systemd.debug_shell=ttyS1` en el editor de GRUB para recoger
diagnósticos. Ese parámetro no está en la ISO distribuida.

Calamares completó sus 38 trabajos y registró `completion: succeeded`.
La comprobación `tests/check-installed.sh` pasó sobre el disco de destino:

- rocketos-base y rocketos-release e identidad del sistema en 0.1.2.
- `dpkg --audit` sin paquetes pendientes.
- Calamares, su configuración Debian y QtWebKit retirados.
- Usuario creado con permisos sudo; cuenta temporal live ausente.
- Fuentes de seguridad y de RocketOS, llavero y directorios de red presentes.
- GRUB sin parámetros live ni la consola de depuración de la prueba.

El destino se desmontó y sincronizó antes de arrancar una segunda máquina
virtual únicamente con su disco, sin ISO ni kernel externo. Se comprobó el
escritorio XFCE con la cuenta creada por Calamares y el fondo de Mr.Mars.

## Alcance

La base sigue siendo Debian 12 Bookworm, con kernel Debian 6.1.195-1. El
kernel WSL fijado en kernel/sources.lock no cambia. Hardware físico, Secure
Boot, instalación UEFI en disco, cifrado, arranque dual y arranque WSL2 en
Windows requieren pruebas adicionales.
