#!/usr/bin/env bash
# RocketOS — build.sh
# Punto de entrada único de construcción, según el árbol canónico definido
# por Rol A y los scripts oficiales que Rol A entregó en el pase de
# coordinación 03. Sub-comandos: debs | rootfs | kernel | repo | sign-repo | iso | all
#
# Variables de entorno relevantes:
#   DEBIAN_MIRROR         Mirror Debian para el rootfs (por defecto
#                         http://deb.debian.org/debian). Bloqueado por la
#                         lista blanca de red en el sandbox cloud de Rol B —
#                         ejecutar rootfs/iso en un entorno con Internet
#                         completo (WSL2 real del usuario).
#   KERNEL_COMMIT         SHA de 40 caracteres a compilar (o usar
#                         kernel/sources.lock, que ya lo fija).
#   ROCKETOS_GPG_KEY_FPR  Huella de la clave GPG para sign-repo.
#
# Uso:
#   ./scripts/bootstrap.sh                       # una vez, instala dependencias
#   ./build.sh kernel                            # compila kernel + .deb (out/kernel/)
#   ./build.sh debs                              # construye rocketos-base (out/debs/)
#   sudo DEBIAN_MIRROR=... ./build.sh rootfs      # rootfs Debian bookworm (out/rootfs/)
#   ./build.sh repo                               # indexa out/repo/ (sin firmar)
#   ROCKETOS_GPG_KEY_FPR=... ./build.sh sign-repo  # firma out/repo/ (clave de Rol A)
#   ./build.sh iso                                # ISO live+Calamares (out/iso/)
#   ./build.sh all                                # kernel + debs + rootfs + repo + iso

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$ROOT_DIR/config/release.env"
CMD="${1:-all}"

case "$CMD" in
  kernel)
    bash "${ROOT_DIR}/scripts/build-kernel-debs.sh"
    ;;
  debs)
    bash "${ROOT_DIR}/scripts/build-debs.sh"
    ;;
  rootfs)
    bash "${ROOT_DIR}/scripts/build-rootfs.sh"
    ;;
  repo)
    bash "${ROOT_DIR}/scripts/build-repo.sh"
    ;;
  sign-repo)
    bash "${ROOT_DIR}/scripts/sign-repo.sh"
    ;;
  iso)
    bash "${ROOT_DIR}/scripts/build-iso.sh"
    ;;
  all)
    bash "${ROOT_DIR}/scripts/build-kernel-debs.sh"
    bash "${ROOT_DIR}/scripts/build-debs.sh"
    bash "${ROOT_DIR}/scripts/build-rootfs.sh"
    bash "${ROOT_DIR}/scripts/build-repo.sh"
    bash "${ROOT_DIR}/scripts/build-iso.sh"
    ;;
  *)
    echo "Uso: $0 {kernel|debs|rootfs|repo|sign-repo|iso|all}" >&2
    exit 1
    ;;
esac
