#!/usr/bin/env bash
set -Eeuo pipefail
if [[ ${EUID} -eq 0 ]]; then SUDO=''; else SUDO=sudo; fi
"$SUDO" apt-get update
"$SUDO" apt-get install --yes --no-install-recommends \
  apt-utils build-essential bc bison flex ca-certificates cpio debhelper \
  debootstrap dwarves fakeroot git gnupg kmod libelf-dev libssl-dev live-build mmdebstrap \
  python3 rsync tar xz-utils zstd
