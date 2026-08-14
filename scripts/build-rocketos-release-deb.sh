#!/usr/bin/env bash
# RocketOS — scripts/build-rocketos-release-deb.sh
# Construye rocketos-release: instala la clave GPG del repo + su sources.list.
# NO instala un actualizador automático (decisión de Rol A, pase 10): solo
# deja el sistema "enganchado" al repo; el usuario ejecuta
# `sudo apt update && sudo apt full-upgrade` cuando quiera.
#
# Variables requeridas:
#   ROCKETOS_GITHUB_ACCOUNT   cuenta/organización de GitHub (obligatorio, se
#                             rechaza "CHANGE_ME" o vacío).
#   ROCKETOS_KEYRING_PATH     ruta al keyring público exportado por
#                             sign-repo.sh (por defecto out/repo/rocketos-archive-keyring.gpg).
#   ROCKETOS_APT_REPO         repo dedicado de GitHub Pages que sirve el APT
#                             (por defecto "RocketOS-APT"; la URL resultante
#                             es la RAÍZ de ese repo, no una subcarpeta).
#
# Uso:
#   ROCKETOS_GITHUB_ACCOUNT=miusuario ./scripts/build-rocketos-release-deb.sh

set -Eeuo pipefail
readonly ROOT="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
readonly OUT="$ROOT/out/debs"
readonly VERSION="${ROCKETOS_VERSION:-0.1.0}"
readonly SUITE="${DEBIAN_SUITE:-bookworm}"
readonly APT_REPO="${ROCKETOS_APT_REPO:-RocketOS-APT}"
readonly KEYRING_PATH="${ROCKETOS_KEYRING_PATH:-$ROOT/out/repo/rocketos-archive-keyring.gpg}"
readonly STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

: "${ROCKETOS_GITHUB_ACCOUNT:?Defina ROCKETOS_GITHUB_ACCOUNT (cuenta/organización de GitHub).}"
if [[ "$ROCKETOS_GITHUB_ACCOUNT" == "CHANGE_ME" || -z "$ROCKETOS_GITHUB_ACCOUNT" ]]; then
  echo "ROCKETOS_GITHUB_ACCOUNT no puede ser CHANGE_ME ni estar vacío." >&2
  exit 2
fi

[[ -f "$KEYRING_PATH" ]] || { echo "No existe $KEYRING_PATH — ejecute sign-repo.sh primero." >&2; exit 1; }

install -Dm644 "$ROOT/packaging/rocketos-release/DEBIAN/control" "$STAGE/DEBIAN/control"
sed -i "s/^Version: .*/Version: ${VERSION}/" "$STAGE/DEBIAN/control"

install -Dm644 "$KEYRING_PATH" "$STAGE/usr/share/keyrings/rocketos-archive-keyring.gpg"

install -d "$STAGE/etc/apt/sources.list.d"
# El repo APT vive en su PROPIO repositorio de GitHub Pages (Cosmos2614/RocketOS-APT
# o el que se indique en ROCKETOS_APT_REPO), no en una subcarpeta del repo de código
# — por eso la URL es la raíz de ese repo, sin sufijo "/apt".
printf 'deb [signed-by=/usr/share/keyrings/rocketos-archive-keyring.gpg] https://%s.github.io/%s %s main\n' \
  "$ROCKETOS_GITHUB_ACCOUNT" "$APT_REPO" "$SUITE" > "$STAGE/etc/apt/sources.list.d/rocketos.list"

mkdir -p "$OUT"
dpkg-deb --root-owner-group --build "$STAGE" "$OUT/rocketos-release_${VERSION}_all.deb"
sha256sum "$OUT/rocketos-release_${VERSION}_all.deb"
