#!/usr/bin/env bash
# Construye una ISO live/instalable desde Debian. Ejecutar en el builder WSL/Linux.
set -Eeuo pipefail
readonly ROOT="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
readonly ISO_ROOT="$ROOT/iso/live-build"
readonly OUT="$ROOT/out/iso"
command -v lb >/dev/null || { echo 'Falta live-build; instale el paquete live-build.' >&2; exit 1; }
[[ -f "$ROOT/out/debs"/rocketos-base_*.deb ]] || bash "$ROOT/scripts/build-debs.sh"
rm -rf "$ISO_ROOT/config/packages.chroot" "$ISO_ROOT/.build"
install -d "$ISO_ROOT/config/packages.chroot" "$OUT"
cp "$ROOT"/out/debs/*.deb "$ISO_ROOT/config/packages.chroot/"
if compgen -G "$ROOT/out/kernel/debs/*.deb" >/dev/null; then
  cp "$ROOT"/out/kernel/debs/*.deb "$ISO_ROOT/config/packages.chroot/"
fi
(
  cd "$ISO_ROOT"
  chmod +x auto/config
  lb clean --purge || true
  lb config
  lb build
  install -m 0644 live-image-amd64.hybrid.iso "$OUT/RocketOS-0.1-Ignition-amd64.iso"
)
sha256sum "$OUT/RocketOS-0.1-Ignition-amd64.iso" > "$OUT/RocketOS-0.1-Ignition-amd64.iso.sha256"
