#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
bash "$root/scripts/prepare-source.sh"
cd "$root/canvix-src"
npm ci --no-audit --no-fund
npm run typecheck
npm run lint
npm test -- --reporter=dot
npm run build
