# Changelog

Formato basado en [Keep a Changelog](https://keepachangelog.com/es/1.0.0/) y
[SemVer](https://semver.org/lang/es/). Cada tag `vX.Y.Z` publica siempre la
imagen completa (ISO + rootfs + kernel + paquetes), según decisión de Rol A.

## [0.1.2] — Mantenimiento de Bookworm

- Identidad del sistema generada desde la misma versión que los paquetes.
- Rootfs WSL con fuentes Debian Security y updates y rocketos-release instalado.
- Construcción de rootfs en Docker y manifiesto de paquetes junto al archivo WSL.
- Calamares se conserva en live y se retira del sistema instalado, permitiendo
  eliminar QtWebKit cuando queda huérfano.
- Incluido debian-security-support para consultar las limitaciones de soporte.
- Incluidos console-setup y zstd para configurar la consola y generar initramfs.
- Directorios de compatibilidad de NetworkManager presentes para sus eventos de red.
- Sin cambio de base: Debian 12 Bookworm y sus actualizaciones de seguridad.

## [0.1.1] — Correcciones de instalación y actualizaciones

- Construcción de ISO integrada mediante mmdebstrap, Docker y GRUB para BIOS y UEFI.
- Inicialización del vídeo de GRUB para el arranque UEFI.
- Dependencias de arranque incluidas para la instalación de Calamares sin conexión.
- Incluidos tzdata y locales para evitar el cierre del instalador en la pantalla de ubicación.
- Eliminada la dependencia del repositorio APT del medio live en el instalador.
- Scripts ejecutables y selección explícita de la versión del paquete para WSL2.
- Fuente APT firmada servida desde GitHub y paquete rocketos-release con llavero público.
- Crédito a Mr.Mars, certificado de firma de archivos, icono y fondo predeterminado.
- Accesos a las descargas opcionales de aplicaciones y Laboratorio de Lenguajes.
- Catálogo de aplicaciones corregido para recuperar la columna del nombre del paquete.

## [0.1.0] — Sin publicar (Ignition)

### Añadido
- Rootfs base Debian 12 "bookworm" para `wsl --import`, con usuario `rocket`
  (sudo + grupo docker), sin bootloader.
- Kernel RocketOS basado en `microsoft/WSL2-Linux-kernel`
  (commit fijado en `kernel/sources.lock`), con cgroups v2, namespaces,
  OverlayFS, BPF, bridge/veth/nftables y soporte Docker; sin `-march=native`.
- Paquete `rocketos-base`: `/etc/os-release`, `/etc/wsl.conf`
  (`systemd=true`), fuente APT deshabilitada por defecto.
- Paquete `rocketos-release`: clave GPG del repo + fuente APT habilitada,
  parametrizado por cuenta de GitHub; no actualiza automáticamente.
- ISO live + instalador gráfico (Calamares) con XFCE, Firefox ESR y
  firmwares, generada con `live-build`.
- Repositorio APT propio (`build-repo.sh` + `sign-repo.sh`), publicable en
  GitHub Pages.
- Workflow de GitHub Actions (`release.yml`) que construye y publica todo al
  crear un tag `vX.Y.Z`.

### Notas de reproducibilidad
- Kernel: `KDEB_PKGVERSION=1rocketos1`, `SOURCE_DATE_EPOCH` fijado al
  timestamp del commit. Cualquier `.deb` de kernel publicado debe llevar
  estos metadatos y su `build-manifest.txt` correspondiente para poder
  llamarse reproducible.
