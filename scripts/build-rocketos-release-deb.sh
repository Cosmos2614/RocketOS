#!/usr/bin/env bash
# RocketOS — scripts/build-rocketos-release-deb.sh
# Construye rocketos-release: instala la clave GPG del repo + su sources.list.
# NO instala un actualizador automático (decisión de Rol A, pase 10): solo
# deja el sistema "enganchado" al repo; el usuario ejecuta
# `sudo apt update && sudo apt full-upgrade` cuando quiera.
#
# Opciones: ROCKETOS_GITHUB_ACCOUNT (Cosmos2614), ROCKETOS_APT_REPO
# (RocketOS-APT), ROCKETOS_APT_URL (URL HTTPS del índice) y
# ROCKETOS_KEYRING_PATH (por defecto el llavero público incluido en packaging).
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
readonly STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

: "${ROCKETOS_GITHUB_ACCOUNT:=Cosmos2614}"
if [[ "$ROCKETOS_GITHUB_ACCOUNT" == "CHANGE_ME" || -z "$ROCKETOS_GITHUB_ACCOUNT" ]]; then
  echo "ROCKETOS_GITHUB_ACCOUNT no puede ser CHANGE_ME ni estar vacío." >&2
  exit 2
fi
readonly REPO_URL="${ROCKETOS_APT_URL:-https://raw.githubusercontent.com/$ROCKETOS_GITHUB_ACCOUNT/$APT_REPO/main}"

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
