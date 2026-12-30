#!/bin/bash
# Read-only integration checks for a fresh installation mounted at ROOT.
set -euo pipefail
root=${1:?Usage: check-installed.sh ROOT USER VERSION [DEBIAN_SUITE]}
user=${2:?Specify the account created by the installer}
version=${3:?Specify the expected RocketOS version}
suite=${4:-bookworm}
test -d "$root/etc"
grep -Fxq "VERSION_ID=\"$version\"" "$root/etc/os-release"
grep -Fxq "VERSION_CODENAME=\"$suite\"" "$root/etc/os-release"
test "$(chroot "$root" dpkg-query -W -f='${Version}' rocketos-base)" = "$version"
test "$(chroot "$root" dpkg-query -W -f='${Version}' rocketos-release)" = "$version"
test -z "$(chroot "$root" dpkg --audit)"
for package in calamares calamares-settings-debian libqt5webkit5; do
    status=$(chroot "$root" dpkg-query -W -f='${db:Status-Status}' "$package" 2>/dev/null || true)
    if [[ "$status" = installed ]]; then
        echo "Unexpected package in installed system: $package" >&2
        exit 1
    fi
done
for command in check-support-status setupcon zstd; do
    chroot "$root" /bin/sh -c 'command -v "$1"' sh "$command" >/dev/null
done
test "$(chroot "$root" id -u "$user")" -ne 0
chroot "$root" id -Gn "$user" | tr ' ' '\n' | grep -Fxq sudo
if [[ "$user" != rocket ]]; then
    ! grep -q '^rocket:' "$root/etc/passwd"
fi
test -s "$root/usr/share/keyrings/rocketos-archive-keyring.gpg"
for directory in if-up.d if-down.d if-pre-up.d if-post-down.d; do
    test -d "$root/etc/network/$directory"
done
grep -q "${suite}-security" "$root/etc/apt/sources.list"
grep -q " $suite main" "$root/etc/apt/sources.list.d/rocketos.list"
test -s "$root/boot/grub/grub.cfg"
! grep -Eq 'boot=live|systemd.debug_shell' "$root/boot/grub/grub.cfg"
printf 'INSTALLED_SYSTEM_CHECK_PASSED\n'
