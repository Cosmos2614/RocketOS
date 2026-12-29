#!/bin/bash
set -euo pipefail
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
source "$ROOT/config/release.env"
cloud_docker() {
    env -u DOCKER_HOST -u DOCKER_CONTEXT -u DOCKER_TLS -u DOCKER_TLS_VERIFY -u DOCKER_CERT_PATH \
        docker --host=unix:///var/run/docker.sock "$@"
}
cloud_docker info --format '{{.ServerVersion}}'
cloud_docker build -f "$ROOT/packaging/Dockerfile.iso-builder" -t rocketos-iso-builder:bookworm "$ROOT/packaging"
mkdir -p "$ROOT/out/iso"
cloud_docker run --rm -e ROCKETOS_VERSION -e DEBIAN_SUITE \
    -e DEBIAN_MIRROR -e DEBIAN_SECURITY_MIRROR -e ROCKETOS_APT_URL \
    -e ROCKETOS_GITHUB_ACCOUNT -e ROCKETOS_APT_REPO \
    -e JOBS="${JOBS:-4}" -e ROCKETOS_INCLUDE_EXTRAS="${ROCKETOS_INCLUDE_EXTRAS:-0}" \
    -v "$ROOT:/src:ro" -v "$ROOT/out/iso:/output" rocketos-iso-builder:bookworm bash -euo pipefail -c '
tar -C /src --exclude=.git --exclude=out --exclude=work -cf - . | tar -C /build -xf -
bash scripts/build-iso.sh
for artifact in out/iso/RocketOS-*.iso out/iso/RocketOS-*.iso.sha256 out/iso/RocketOS-*.packages; do
    filename=$(basename "$artifact")
    cp "$artifact" "/output/.$filename.partial"
    mv "/output/.$filename.partial" "/output/$filename"
done
'
