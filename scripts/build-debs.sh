#!/usr/bin/env bash
set -Eeuo pipefail
readonly ROOT="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
readonly OUT="$ROOT/out/debs"
readonly VERSION="${ROCKETOS_VERSION:-0.1.0}"
readonly STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

install -Dm644 "$ROOT/packaging/rocketos-base/DEBIAN/control" "$STAGE/DEBIAN/control"
sed -i "s/^Version: .*/Version: ${VERSION}/" "$STAGE/DEBIAN/control"
install -Dm755 "$ROOT/packaging/rocketos-base/DEBIAN/postinst" "$STAGE/DEBIAN/postinst"
install -Dm644 "$ROOT/packaging/rocketos-base/etc/os-release" "$STAGE/etc/os-release"
install -Dm644 "$ROOT/packaging/rocketos-base/etc/wsl.conf" "$STAGE/etc/wsl.conf"
install -Dm644 "$ROOT/packaging/rocketos-base/etc/apt/sources.list.d/rocketos.list.disabled" "$STAGE/etc/apt/sources.list.d/rocketos.list.disabled"
mkdir -p "$OUT"
dpkg-deb --root-owner-group --build "$STAGE" "$OUT/rocketos-base_${VERSION}_all.deb"
