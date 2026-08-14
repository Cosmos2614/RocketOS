# Changelog

Formato basado en [Keep a Changelog](https://keepachangelog.com/es/1.0.0/) y
[SemVer](https://semver.org/lang/es/). Cada tag `vX.Y.Z` publica siempre la
imagen completa (ISO + rootfs + kernel + paquetes), según decisión de Rol A.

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
