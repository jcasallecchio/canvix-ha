#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
current="$(tr -d '\r\n' < "$root/upstream-ref.txt")"
latest="$(git ls-remote https://github.com/mir-ashiq/canvix.git HEAD | cut -f1)"
if [[ -z "$latest" ]]; then echo 'Unable to resolve upstream HEAD' >&2; exit 2; fi
printf 'Current: %s\nLatest:  %s\n' "$current" "$latest"
[[ "$current" == "$latest" ]] && exit 0
printf '%s\n' "$latest"
