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
source "$ROOT/config/release.env"
readonly OUT="$ROOT/out/debs"
readonly VERSION="${ROCKETOS_VERSION}"
readonly SUITE="${DEBIAN_SUITE:-bookworm}"
readonly APT_REPO="${ROCKETOS_APT_REPO:-RocketOS-APT}"
readonly KEYRING_PATH="${ROCKETOS_KEYRING_PATH:-$ROOT/packaging/rocketos-release/usr/share/keyrings/rocketos-archive-keyring.gpg}"
readonly REPO_URL="${ROCKETOS_APT_URL:-https://raw.githubusercontent.com/Cosmos2614/RocketOS-APT/main}"
readonly STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

: "${ROCKETOS_GITHUB_ACCOUNT:=Cosmos2614}"
if [[ "$ROCKETOS_GITHUB_ACCOUNT" == "CHANGE_ME" || -z "$ROCKETOS_GITHUB_ACCOUNT" ]]; then
  echo "ROCKETOS_GITHUB_ACCOUNT no puede ser CHANGE_ME ni estar vacío." >&2
  exit 2
fi

[[ -f "$KEYRING_PATH" ]] || { echo "No existe $KEYRING_PATH — ejecute sign-repo.sh primero." >&2; exit 1; }

chmod 0755 "$STAGE"
install -Dm644 "$ROOT/packaging/rocketos-release/DEBIAN/control" "$STAGE/DEBIAN/control"
sed -i "s/^Version: .*/Version: ${VERSION}/" "$STAGE/DEBIAN/control"

install -Dm644 "$KEYRING_PATH" "$STAGE/usr/share/keyrings/rocketos-archive-keyring.gpg"

install -d "$STAGE/etc/apt/sources.list.d"
# El origen firmado usa el alojamiento HTTPS configurado por ROCKETOS_APT_URL.
printf 'deb [signed-by=/usr/share/keyrings/rocketos-archive-keyring.gpg] %s %s main\n' \
  "$REPO_URL" "$SUITE" > "$STAGE/etc/apt/sources.list.d/rocketos.list"


mkdir -p "$OUT"
dpkg-deb --root-owner-group --build "$STAGE" "$OUT/rocketos-release_${VERSION}_all.deb"
sha256sum "$OUT/rocketos-release_${VERSION}_all.deb"
