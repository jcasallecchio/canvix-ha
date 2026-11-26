#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ref="${1:-$(tr -d '\r\n' < "$repo_root/upstream-ref.txt")}"
source_dir="$repo_root/canvix-src"

rm -rf "$source_dir"
git clone --filter=blob:none --no-checkout https://github.com/mir-ashiq/canvix.git "$source_dir"
git -C "$source_dir" fetch --depth=1 origin "$ref"
git -C "$source_dir" checkout --detach FETCH_HEAD
git -C "$source_dir" apply --check "$repo_root/patches/ha-http-cookie.patch"
git -C "$source_dir" apply "$repo_root/patches/ha-http-cookie.patch"
printf 'Prepared Canvix source at %s\n' "$(git -C "$source_dir" rev-parse HEAD)"
