#!/usr/bin/env python3
"""Increment the add-on patch version in canvix/config.yaml."""
from pathlib import Path
from datetime import date
import re

path = Path(__file__).resolve().parents[1] / "canvix" / "config.yaml"
text = path.read_text(encoding="utf-8")
match = re.search(r'(?m)^version:\s*["\']?(\d+)\.(\d+)\.(\d+)["\']?\s*$', text)
if not match:
    raise SystemExit("Cannot find a semantic version in canvix/config.yaml")
major, minor, patch = map(int, match.groups())
version = f"{major}.{minor}.{patch + 1}"
text = text[:match.start(1)] + version + text[match.end(1):]
path.write_text(text, encoding="utf-8")
changelog = path.parent / "CHANGELOG.md"
previous = changelog.read_text(encoding="utf-8")
ref = (path.parents[1] / "upstream-ref.txt").read_text(encoding="utf-8").strip()
entry = f"## {version} — {date.today().isoformat()}\n\n- Upstream atualizado para `{ref}` após typecheck, lint, testes e build passarem.\n\n"
changelog.write_text(previous.replace("# Changelog\n\n", f"# Changelog\n\n{entry}", 1), encoding="utf-8")
print(version)
