#!/usr/bin/env bash
set -Eeuo pipefail
readonly ROOT="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
source "$ROOT/config/release.env"
readonly REPO="$ROOT/out/repo"
readonly SUITE="${DEBIAN_SUITE:-bookworm}"
command -v apt-ftparchive >/dev/null || { echo 'Falta apt-ftparchive; ejecute scripts/bootstrap.sh' >&2; exit 1; }
rm -rf "$REPO"
install -d "$REPO/pool/main/r" "$REPO/dists/$SUITE/main/binary-amd64"
cp "$ROOT"/out/debs/*.deb "$REPO/pool/main/r/"
# Decisión de Rol A (pase 10): el kernel NO se instala en el rootfs WSL (no
# gobierna el arranque ahí), pero SÍ se publica en el repo APT para quien
# quiera instalarlo manualmente o para la ISO/otros usos futuros.
if compgen -G "$ROOT/out/kernel/debs/*.deb" >/dev/null; then
  cp "$ROOT"/out/kernel/debs/*.deb "$REPO/pool/main/r/"
fi
(
  cd "$REPO"
  apt-ftparchive packages pool/main > "dists/$SUITE/main/binary-amd64/Packages"
  gzip --no-name --best --stdout "dists/$SUITE/main/binary-amd64/Packages" > "dists/$SUITE/main/binary-amd64/Packages.gz"
  apt-ftparchive -o APT::FTPArchive::Release::Origin=RocketOS -o APT::FTPArchive::Release::Label=RocketOS -o APT::FTPArchive::Release::Suite="$SUITE" -o APT::FTPArchive::Release::Codename="$SUITE" -o APT::FTPArchive::Release::Architectures=amd64 -o APT::FTPArchive::Release::Components=main release "dists/$SUITE" > "dists/$SUITE/Release"
)
