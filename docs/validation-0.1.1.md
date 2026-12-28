# Validación de RocketOS 0.1.1

## Construcción y actualizaciones

- `./build.sh debs`: construcción correcta de rocketos-base.
- `./build.sh iso`: construcción completa mediante el Dockerfile del proyecto.
- Sintaxis de los scripts Bash y de los hooks POSIX comprobada.
- SHA-256 de la ISO:
  `273230162163f8a9053673792b620e2fb1357e5aabab8ecfaf2ad972beca32fb`.
- Catálogo El Torito con entradas BIOS y UEFI; initramfs con el script live.
- Manifiesto de la ISO con tzdata, locales, squashfs-tools, rsync, dosfstools,
  GRUB BIOS/UEFI, rocketos-base y rocketos-release.
- APT acepta el repositorio firmado servido por HTTPS desde GitHub y permite
  instalar rocketos-base 0.1.1. Un InRelease alterado se rechaza con BADSIG.
- Actualización de rocketos-base desde 0.1.0, reinstalación y purga comprobadas,
  incluyendo la restauración de la identidad de Debian mediante dpkg-divert.
- rocketos-verify se probó con material de firma de prueba: acepta la firma
  del certificado configurado y rechaza contenido alterado u otro firmante.
  No se dispone de la clave privada del certificado de Mr.Mars para generar
  una firma positiva con su identidad real.

## Arranque BIOS y UEFI de la ISO final

QEMU amd64 con TCG, OVMF, 2 CPU virtuales, 2560 MiB de RAM y sin interfaz
de red. Arranque desde el CD, usando el firmware y GRUB de la ISO, hasta el
escritorio XFCE con el fondo de Mr.Mars. Secure Boot desactivado.

También se comprobó el arranque BIOS desde el CD de la misma ISO hasta XFCE,
con 2 CPU virtuales, 2560 MiB de RAM y sin red. El acceso normal `install-debian`
abre Calamares tras autenticarse con la contraseña live `live`.
Con un disco virtual vacío conectado, el asistente avanza de bienvenida a
ubicación y muestra el mapa de zonas horarias correctamente, sin instalar
dependencias adicionales en esta sesión de la ISO final.

## Prueba de integración de Calamares en BIOS

QEMU amd64 con TCG, 2 CPU virtuales, 3072 MiB de RAM y un disco qcow2 vacío
de 24 GiB. La máquina virtual y QEMU carecen de conexión de red. Se selecciona
instalación automática con raíz ext4, swap y GRUB en el MBR del disco virtual.

Esta prueba usa un rootfs intermedio de 0.1.1. Las dependencias ausentes se
incorporaron a la sesión live mediante medios auxiliares de solo lectura y
se añadieron después al perfil de paquetes de la ISO final. El arranque UEFI
descrito arriba sí usa la ISO final sin modificar. No se ha repetido toda la
instalación de Calamares desde esa ISO final.

Calamares completó sus 38 trabajos y registró `completion: succeeded`.
`grub-install` y `grub-mkconfig` terminaron con código 0, y `dpkg --audit`
no encontró paquetes pendientes (código 0). La cuenta elegida pertenece a sudo;
la cuenta live `rocket` está ausente del destino. La configuración de GRUB
instalada carece de parámetros `boot=live` y de la consola de depuración de la
máquina de prueba.

El disco instalado arrancó mediante su propio GRUB hasta XFCE con la cuenta
elegida durante la instalación y el fondo de Mr.Mars. Esta segunda máquina
virtual usa únicamente el disco qcow2: no tiene CD, kernel externo ni red.

## Alcance

Estas pruebas no certifican la compatibilidad con hardware físico, Secure
Boot, instalaciones UEFI en disco, cifrado, arranque dual ni el kernel WSL2.
No se han medido requisitos mínimos de rendimiento en hardware real.
