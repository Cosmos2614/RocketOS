#!/usr/bin/env bash
# Build WSL2 kernel Debian packages. Run inside a Debian/Ubuntu WSL builder.
set -Eeuo pipefail
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
source "$ROOT/kernel/sources.lock"
: "${KERNEL_COMMIT:=${1:-}}"
if [[ ! "$KERNEL_COMMIT" =~ ^[0-9a-f]{40}$ ]]; then
  echo "Set KERNEL_COMMIT to a reviewed, 40-character commit SHA." >&2
  exit 2
fi
JOBS=${JOBS:-"$(nproc)"}; OUT="$ROOT/out/kernel"; SRC="$OUT/src"; BUILD="$OUT/build"
mkdir -p "$OUT"
if [[ "${INSTALL_BUILD_DEPS:-0}" == 1 ]]; then
  sudo apt-get update
  sudo apt-get install -y build-essential bc bison flex libelf-dev libssl-dev dwarves fakeroot rsync cpio kmod debhelper
fi
for tool in git make gcc bc bison flex fakeroot dpkg-buildpackage; do command -v "$tool" >/dev/null || { echo "Missing: $tool" >&2; exit 1; }; done
if [[ ! -d "$SRC/.git" ]]; then git clone --filter=blob:none https://github.com/microsoft/WSL2-Linux-Kernel.git "$SRC"; fi
git -C "$SRC" fetch --filter=blob:none origin "$KERNEL_COMMIT"
git -C "$SRC" checkout --detach "$KERNEL_COMMIT"
[[ "$(git -C "$SRC" rev-parse HEAD)" == "$KERNEL_COMMIT" ]]
# Make the kernel build identity deterministic.  The source commit timestamp is
# the default, but a release pipeline may supply SOURCE_DATE_EPOCH explicitly.
export SOURCE_DATE_EPOCH="${SOURCE_DATE_EPOCH:-$(git -C "$SRC" show -s --format=%ct HEAD)}"
export KBUILD_BUILD_TIMESTAMP="$(date -u -d "@${SOURCE_DATE_EPOCH}" '+%a %b %d %T %Y')"
export KBUILD_BUILD_USER="${KBUILD_BUILD_USER:-rocketos}"
export KBUILD_BUILD_HOST="${KBUILD_BUILD_HOST:-rocketos-builder}"
rm -rf "$BUILD"; mkdir -p "$BUILD"
for candidate in "$SRC/Microsoft/config-wsl" "$SRC/arch/x86/configs/config-wsl"; do
  [[ -f "$candidate" ]] && { BASE_CONFIG="$candidate"; break; }
done
: "${BASE_CONFIG:=$SRC/arch/x86/configs/x86_64_defconfig}"
if [[ "$BASE_CONFIG" == *x86_64_defconfig ]]; then
  make -C "$SRC" O="$BUILD" x86_64_defconfig
else
  cp "$BASE_CONFIG" "$BUILD/.config"
fi
"$SRC/scripts/kconfig/merge_config.sh" -m -O "$BUILD" "$BUILD/.config" "$ROOT/kernel/config/rocketos-wsl2.fragment"
make -C "$SRC" O="$BUILD" olddefconfig
cp "$BUILD/.config" "$OUT/rocketos-wsl2.config"
export KDEB_PKGVERSION="${KDEB_PKGVERSION:-1rocketos1}"
make -C "$SRC" O="$BUILD" -j"$JOBS" bindeb-pkg
mkdir -p "$OUT/debs"
find "$OUT" -maxdepth 1 -type f -name '*.deb' -exec cp -t "$OUT/debs" {} +
VMLINUX=$(find "$BUILD" -maxdepth 1 -type f -name vmlinux -print -quit)
[[ -n "$VMLINUX" ]] || { echo 'Kernel build produced no vmlinux.' >&2; exit 1; }
KERNEL_RELEASE=$(make -s -C "$SRC" O="$BUILD" kernelrelease)
cp "$VMLINUX" "$OUT/vmlinux-$KERNEL_RELEASE"
# Stable name consumed by config/wsl/.wslconfig; retain the release-named copy
# for archiveability and side-by-side validation.
cp "$VMLINUX" "$OUT/vmlinux"
{
  printf 'kernel_commit=%s\n' "$KERNEL_COMMIT"
  printf 'kernel_release=%s\n' "$KERNEL_RELEASE"
  printf 'source_date_epoch=%s\n' "$SOURCE_DATE_EPOCH"
  sha256sum "$OUT/rocketos-wsl2.config" "$OUT/vmlinux" "$OUT"/debs/*.deb
} > "$OUT/build-manifest.txt"
