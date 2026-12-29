#!/bin/bash
# Build the live ISO with mmdebstrap without requiring mount privileges.
set -euo pipefail
trap 'printf "La construcción falló en la línea %s.\n" "$LINENO" >&2' ERR
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
source "$ROOT/config/release.env"
if (( EUID != 0 )); then
    exec bash "$ROOT/scripts/build-iso-container.sh"
fi
umask 022
export DEBIAN_FRONTEND=noninteractive
for tool in mmdebstrap mksquashfs grub-mkrescue xorriso dpkg-deb; do
    command -v "$tool" >/dev/null || { echo "Falta $tool, ejecuta scripts/bootstrap.sh" >&2; exit 1; }
done
mkdir -p "$ROOT/work" "$ROOT/out/iso"
WORK=$(mktemp -d "$ROOT/work/iso.XXXXXXXX")
LIVE="$WORK/root"
IMAGE="$WORK/image"
NAME="RocketOS-${ROCKETOS_VERSION}-Ignition-amd64"
CONFIG="$ROOT/iso/live-build/config"
mkdir -p "$LIVE" "$IMAGE/live" "$IMAGE/boot/grub"
chmod 0755 "$WORK" "$LIVE" "$IMAGE" "$IMAGE/live" "$IMAGE/boot" "$IMAGE/boot/grub"
bash "$ROOT/scripts/build-debs.sh"
bash "$ROOT/scripts/build-rocketos-release-deb.sh"
profiles=("$CONFIG/package-lists/rocketos-desktop.list.chroot")
if [[ ${ROCKETOS_INCLUDE_EXTRAS:-0} == 1 ]]; then
    profiles+=("$CONFIG/package-lists/rocketos-extras.list.chroot")
fi
PACKAGES=$(awk 'NF && !/^#/ && $1 !~ /^rocketos-/ {print $1}' "${profiles[@]}" | sort -u | paste -sd,)
mirror="${DEBIAN_MIRROR:-http://deb.debian.org/debian}"
security="${DEBIAN_SECURITY_MIRROR:-http://deb.debian.org/debian-security}"
mmdebstrap --architectures=amd64 --variant=apt --components=main,contrib,non-free-firmware \
    --include="$PACKAGES,linux-image-amd64,initramfs-tools,live-boot,live-config,live-config-systemd,systemd-sysv" \
    "$DEBIAN_SUITE" "$LIVE" \
    "deb $mirror $DEBIAN_SUITE main contrib non-free-firmware" \
    "deb $mirror ${DEBIAN_SUITE}-updates main contrib non-free-firmware" \
    "deb $security ${DEBIAN_SUITE}-security main contrib non-free-firmware"
for package in rocketos-base rocketos-release; do
    install -m0644 "$ROOT/out/debs/${package}_${ROCKETOS_VERSION}_all.deb" "$LIVE/tmp/$package.deb"
done
chroot "$LIVE" dpkg -i /tmp/rocketos-base.deb /tmp/rocketos-release.deb
rm "$LIVE/tmp/rocketos-base.deb" "$LIVE/tmp/rocketos-release.deb"
# Hooks use the live-build configuration layout, including the original wallpaper.
install -d "$LIVE/live-build/config/hooks/normal"
find "$CONFIG" -maxdepth 1 -type f -exec install -m0644 {} "$LIVE/live-build/config/" \;
install -m0644 "$ROOT/Fondo Escritorio.png" "$LIVE/live-build/config/rocketos-wallpaper.png"
for hook in "$CONFIG"/hooks/normal/*.hook.chroot; do
    install -m0755 "$hook" "$LIVE/live-build/config/hooks/normal/$(basename "$hook")"
    chroot "$LIVE" sh "/live-build/config/hooks/normal/$(basename "$hook")"
done
rm -r "$LIVE/live-build"
printf 'rocketos\n' > "$LIVE/etc/hostname"
: > "$LIVE/etc/machine-id"
# No mount operation is needed to generate or inspect the initramfs.
kernel=$(find "$LIVE/boot" -maxdepth 1 -type f -name 'vmlinuz-*' | sort -V | tail -1)
test -s "$kernel"
release="${kernel##*vmlinuz-}"
chroot "$LIVE" lsinitramfs "/boot/initrd.img-$release" > "$WORK/initrd-files.txt"
grep -Fx scripts/live "$WORK/initrd-files.txt"
for path in /usr/sbin/grub-install /usr/bin/efibootmgr /usr/lib/grub/i386-pc /usr/lib/grub/x86_64-efi /usr/lib/user-setup/user-setup-apply; do
    test -e "$LIVE$path"
done
test -s "$LIVE/usr/share/zoneinfo/zone.tab"
for path in if-up.d if-down.d if-pre-up.d if-post-down.d; do
    test -d "$LIVE/etc/network/$path"
done
for command in unsquashfs rsync locale-gen mkfs.vfat setupcon zstd check-support-status; do
    chroot "$LIVE" /bin/sh -c 'command -v "$1" >/dev/null' sh "$command"
done
chroot "$LIVE" rsync --version > "$WORK/rsync-version.txt"
# squashfs-tools 4.5 returns 1 when reporting its version.
version_status=0
chroot "$LIVE" unsquashfs -version > "$WORK/unsquashfs-version.txt" || version_status=$?
(( version_status <= 1 ))
grep -q '^unsquashfs version ' "$WORK/unsquashfs-version.txt"
chroot "$LIVE" runuser -u nobody -- test -r /usr/share/applications/rocketos-apps-descarga.desktop
chroot "$LIVE" runuser -u nobody -- test -r /usr/share/applications/rocketos-laboratorio-descarga.desktop
cp "$kernel" "$IMAGE/live/vmlinuz"
cp "$LIVE/boot/initrd.img-$release" "$IMAGE/live/initrd.img"
chroot "$LIVE" dpkg-query -W > "$IMAGE/live/filesystem.packages"
du -sx --block-size=1 "$LIVE" | cut -f1 > "$IMAGE/live/filesystem.size"
mksquashfs "$LIVE" "$IMAGE/live/filesystem.squashfs" -noappend -comp zstd -Xcompression-level 3 -processors "${JOBS:-4}" -no-progress
unsquashfs -s "$IMAGE/live/filesystem.squashfs" > "$WORK/squashfs-superblock.txt"
install -m0644 /usr/share/grub/unicode.pf2 "$IMAGE/boot/grub/unicode.pf2"
cat > "$IMAGE/boot/grub/grub.cfg" <<GRUB
set default=0
set timeout=5
insmod all_video
if loadfont /boot/grub/unicode.pf2; then
    set gfxmode=auto
    insmod gfxterm
    terminal_output gfxterm
fi
set gfxpayload=keep
menuentry 'RocketOS ${ROCKETOS_VERSION} Ignition (live)' {
    linux /live/vmlinuz boot=live components username=rocket hostname=rocketos quiet
    initrd /live/initrd.img
}
GRUB
temporary="$ROOT/out/iso/.$NAME.partial.iso"
grub-mkrescue -o "$temporary" "$IMAGE" -- -volid ROCKETOS_IGNITION -publisher Mr.Mars
xorriso -indev "$temporary" -report_el_torito plain -ls /live
mv "$temporary" "$ROOT/out/iso/$NAME.iso"
cp "$IMAGE/live/filesystem.packages" "$ROOT/out/iso/$NAME.packages"
(
    cd "$ROOT/out/iso"
    sha256sum "$NAME.iso" > "$NAME.iso.sha256"
    sha256sum -c "$NAME.iso.sha256"
)
printf 'ISO creada en %s/out/iso/%s.iso\n' "$ROOT" "$NAME"
