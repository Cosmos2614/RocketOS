#!/usr/bin/env bash
# Firma el repositorio APT ya indexado. La clave privada nunca se almacena aquí.
set -Eeuo pipefail
readonly ROOT="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
source "$ROOT/config/release.env"
readonly REPO="${REPO_DIR:-$ROOT/out/repo}"
readonly SUITE="${DEBIAN_SUITE:-bookworm}"
: "${ROCKETOS_GPG_KEY_FPR:?Indique la huella de la clave GPG de firma.}"
readonly DIST="$REPO/dists/$SUITE"
[[ -f "$DIST/Release" ]] || { echo 'Primero ejecute build-repo.sh.' >&2; exit 1; }
command -v gpg >/dev/null || { echo 'Falta gpg.' >&2; exit 1; }
gpg --batch --yes --local-user "$ROCKETOS_GPG_KEY_FPR" --armor --detach-sign --output "$DIST/Release.gpg" "$DIST/Release"
gpg --batch --yes --local-user "$ROCKETOS_GPG_KEY_FPR" --clearsign --output "$DIST/InRelease" "$DIST/Release"
gpg --batch --export "$ROCKETOS_GPG_KEY_FPR" > "$REPO/rocketos-archive-keyring.gpg"
gpg --batch --verify "$DIST/InRelease"
