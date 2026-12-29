#!/usr/bin/env bash
set -Eeuo pipefail
readonly ROOT="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
source "$ROOT/config/release.env"
readonly OUT="$ROOT/out/debs"
readonly VERSION="${ROCKETOS_VERSION}"
[[ "$VERSION" =~ ^[0-9][0-9A-Za-z.+:~-]*$ ]] || { echo 'Versión no válida.' >&2; exit 2; }
[[ "$DEBIAN_SUITE" =~ ^[a-z][a-z0-9-]*$ ]] || { echo 'Suite Debian no válida.' >&2; exit 2; }
dpkg --validate-version "$VERSION"
readonly STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

chmod 0755 "$STAGE"
install -Dm644 "$ROOT/packaging/rocketos-base/DEBIAN/control" "$STAGE/DEBIAN/control"
sed -i "s/^Version: .*/Version: ${VERSION}/" "$STAGE/DEBIAN/control"
install -Dm755 "$ROOT/packaging/rocketos-base/DEBIAN/preinst" "$STAGE/DEBIAN/preinst"
install -Dm755 "$ROOT/packaging/rocketos-base/DEBIAN/postinst" "$STAGE/DEBIAN/postinst"
install -Dm755 "$ROOT/packaging/rocketos-base/DEBIAN/postrm" "$STAGE/DEBIAN/postrm"
install -Dm644 "$ROOT/packaging/rocketos-base/etc/os-release" "$STAGE/etc/os-release"
sed -i -e "s/@ROCKETOS_VERSION@/${VERSION}/g" -e "s/@DEBIAN_SUITE@/${DEBIAN_SUITE}/g" "$STAGE/etc/os-release"
install -Dm644 "$ROOT/packaging/rocketos-base/etc/wsl.conf" "$STAGE/etc/wsl.conf"
install -Dm644 "$ROOT/packaging/rocketos-base/etc/apt/sources.list.d/rocketos.list.disabled" "$STAGE/etc/apt/sources.list.d/rocketos.list.disabled"
install -Dm755 "$ROOT/packaging/rocketos-base/usr/bin/rocketos-verify" "$STAGE/usr/bin/rocketos-verify"
install -Dm644 "$ROOT/packaging/rocketos-base/usr/share/rocketos/certificates/MR-MARS.pem" \
    "$STAGE/usr/share/rocketos/certificates/MR-MARS.pem"
install -Dm644 "$ROOT/packaging/rocketos-base/usr/share/pixmaps/rocketos.png" \
    "$STAGE/usr/share/pixmaps/rocketos.png"
mkdir -p "$OUT"
dpkg-deb --root-owner-group --build "$STAGE" "$OUT/rocketos-base_${VERSION}_all.deb"
