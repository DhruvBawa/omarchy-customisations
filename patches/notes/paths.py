"""Resolve the two paths Quickshell must load directly from disk."""
import json
from pathlib import Path
import sys

source, target = map(Path, sys.argv[1:])
for file, token, value in [
    ("Panel.qml", "@CALCULATOR_URI@", (target / "omacalc").absolute().as_uri()),
    ("Store.qml", "@NOTE_HELPER@", str((target / "note-files.py").absolute())),
]:
    path = source / file
    text = path.read_text()
    if text.count(token) != 1:
        raise SystemExit(f"Expected one {token} in {file}")
    path.write_text(text.replace(f'"{token}"', json.dumps(value)))
