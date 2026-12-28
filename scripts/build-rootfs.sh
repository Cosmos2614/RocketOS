#!/usr/bin/env bash
# Produce the rootfs tarball that `wsl --import` consumes.
set -Eeuo pipefail
readonly ROOT="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
source "$ROOT/config/release.env"
readonly OUT="$ROOT/out/rootfs"
readonly WORK="$ROOT/work/rootfs"
readonly SUITE="${DEBIAN_SUITE:-bookworm}"
readonly MIRROR="${DEBIAN_MIRROR:-http://deb.debian.org/debian}"
readonly PACKAGES='systemd,systemd-sysv,dbus,dbus-user-session,apt,ca-certificates,locales,sudo,curl,vim-tiny,procps,iproute2,iputils-ping,kmod,nftables,uidmap,slirp4netns,docker.io'
[[ ${EUID} -eq 0 ]] || { echo 'build-rootfs.sh requiere sudo/root para mmdebstrap.' >&2; exit 1; }
command -v mmdebstrap >/dev/null || { echo 'Falta mmdebstrap; ejecute scripts/bootstrap.sh' >&2; exit 1; }
rm -rf "$WORK"
install -d "$WORK" "$OUT"
mmdebstrap --architectures=amd64 --variant=apt --include="$PACKAGES" "$SUITE" "$WORK" "$MIRROR"
install -Dm644 "$ROOT/out/debs/rocketos-base_${ROCKETOS_VERSION}_all.deb" "$WORK/tmp/rocketos-base.deb"
chroot "$WORK" dpkg --install /tmp/rocketos-base.deb
rm -f "$WORK/tmp/rocketos-base.deb"
chroot "$WORK" /usr/sbin/useradd --create-home --shell /bin/bash --groups sudo,docker rocket
printf 'rocket ALL=(ALL:ALL) NOPASSWD:ALL\n' > "$WORK/etc/sudoers.d/90-rocket"
chmod 0440 "$WORK/etc/sudoers.d/90-rocket"
printf 'en_US.UTF-8 UTF-8\n' > "$WORK/etc/locale.gen"
chroot "$WORK" locale-gen
ln -sfn /usr/share/zoneinfo/Etc/UTC "$WORK/etc/localtime"
printf 'RocketOS\n' > "$WORK/etc/hostname"
rm -rf "$WORK/var/lib/apt/lists"/* "$WORK/var/cache/apt/archives"/*.deb
tar --numeric-owner --xattrs --acls -C "$WORK" -czf "$OUT/RocketOS-rootfs.tar.gz" .
sha256sum "$OUT/RocketOS-rootfs.tar.gz" > "$OUT/RocketOS-rootfs.tar.gz.sha256"
