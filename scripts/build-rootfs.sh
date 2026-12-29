#!/usr/bin/env bash
# Produce the rootfs tarball that `wsl --import` consumes.
set -Eeuo pipefail
readonly ROOT="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
source "$ROOT/config/release.env"
if (( EUID != 0 )); then
    exec bash "$ROOT/scripts/build-rootfs-container.sh"
fi
readonly OUT="$ROOT/out/rootfs"
readonly WORK="$ROOT/work/rootfs"
readonly SUITE="${DEBIAN_SUITE:-bookworm}"
readonly MIRROR="${DEBIAN_MIRROR:-http://deb.debian.org/debian}"
readonly SECURITY_MIRROR="${DEBIAN_SECURITY_MIRROR:-http://deb.debian.org/debian-security}"
readonly PACKAGES='systemd,systemd-sysv,dbus,dbus-user-session,apt,ca-certificates,locales,tzdata,debian-security-support,sudo,curl,vim-tiny,procps,iproute2,iputils-ping,kmod,nftables,uidmap,slirp4netns,docker.io'
command -v mmdebstrap >/dev/null || { echo 'Falta mmdebstrap; ejecute scripts/bootstrap.sh' >&2; exit 1; }
bash "$ROOT/scripts/build-debs.sh"
bash "$ROOT/scripts/build-rocketos-release-deb.sh"
rm -rf "$WORK"
install -d "$WORK" "$OUT"
mmdebstrap --architectures=amd64 --variant=apt --include="$PACKAGES" "$SUITE" "$WORK" \
    "deb $MIRROR $SUITE main" \
    "deb $MIRROR ${SUITE}-updates main" \
    "deb $SECURITY_MIRROR ${SUITE}-security main"
for package in rocketos-base rocketos-release; do
    install -Dm644 "$ROOT/out/debs/${package}_${ROCKETOS_VERSION}_all.deb" "$WORK/tmp/$package.deb"
done
chroot "$WORK" dpkg --install /tmp/rocketos-base.deb /tmp/rocketos-release.deb
rm -f "$WORK/tmp/rocketos-base.deb" "$WORK/tmp/rocketos-release.deb"
chroot "$WORK" /usr/sbin/useradd --create-home --shell /bin/bash --groups sudo,docker rocket
printf 'rocket ALL=(ALL:ALL) NOPASSWD:ALL\n' > "$WORK/etc/sudoers.d/90-rocket"
chmod 0440 "$WORK/etc/sudoers.d/90-rocket"
printf 'en_US.UTF-8 UTF-8\n' > "$WORK/etc/locale.gen"
chroot "$WORK" locale-gen
ln -sfn /usr/share/zoneinfo/Etc/UTC "$WORK/etc/localtime"
printf 'RocketOS\n' > "$WORK/etc/hostname"
: > "$WORK/etc/machine-id"
for command in check-support-status docker locale-gen; do
    chroot "$WORK" /bin/sh -c 'command -v "$1" >/dev/null' sh "$command"
done
test -s "$WORK/usr/share/zoneinfo/Etc/UTC"
test -s "$WORK/usr/share/keyrings/rocketos-archive-keyring.gpg"
test -z "$(chroot "$WORK" dpkg --audit)"
rm -rf "$WORK/var/lib/apt/lists"/* "$WORK/var/cache/apt/archives"/*.deb
chroot "$WORK" dpkg-query -W > "$OUT/RocketOS-rootfs.packages"
tar --numeric-owner --xattrs --acls -C "$WORK" -czf "$OUT/RocketOS-rootfs.tar.gz" .
(cd "$OUT" && sha256sum RocketOS-rootfs.tar.gz > RocketOS-rootfs.tar.gz.sha256)
