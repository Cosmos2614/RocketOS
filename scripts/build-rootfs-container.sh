#!/bin/bash
set -euo pipefail
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
source "$ROOT/config/release.env"
cloud_docker() {
    env -u DOCKER_HOST -u DOCKER_CONTEXT -u DOCKER_TLS -u DOCKER_TLS_VERIFY -u DOCKER_CERT_PATH \
        docker --host=unix:///var/run/docker.sock "$@"
}
cloud_docker build -f "$ROOT/packaging/Dockerfile.iso-builder" -t rocketos-iso-builder:bookworm "$ROOT/packaging"
mkdir -p "$ROOT/out/rootfs"
cloud_docker run --rm -e ROCKETOS_VERSION -e DEBIAN_SUITE \
    -e DEBIAN_MIRROR -e DEBIAN_SECURITY_MIRROR -e ROCKETOS_APT_URL \
    -e ROCKETOS_GITHUB_ACCOUNT -e ROCKETOS_APT_REPO \
    -v "$ROOT:/src:ro" -v "$ROOT/out/rootfs:/output" rocketos-iso-builder:bookworm bash -euo pipefail -c '
tar -C /src --exclude=.git --exclude=out --exclude=work -cf - . | tar -C /build -xf -
bash scripts/build-rootfs.sh
for artifact in out/rootfs/RocketOS-rootfs.tar.gz out/rootfs/RocketOS-rootfs.tar.gz.sha256 out/rootfs/RocketOS-rootfs.packages; do
    filename=$(basename "$artifact")
    cp "$artifact" "/output/.$filename.partial"
    mv "/output/.$filename.partial" "/output/$filename"
done
'
