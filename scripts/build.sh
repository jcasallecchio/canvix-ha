#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tag="${1:-canvix-ha:local}"
bash "$root/scripts/prepare-source.sh"
docker buildx build --platform linux/amd64 --load -t "$tag" -f "$root/canvix/Dockerfile" "$root"
