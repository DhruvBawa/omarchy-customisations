#!/usr/bin/env python3
"""Atomic, path-contained note library operations for the Notes widget."""
import json
import os
from pathlib import Path
import re
import sys
import tempfile
from datetime import datetime


def atomic(path, text):
    fd, temporary = tempfile.mkstemp(prefix='.' + path.name, dir=path.parent)
    try:
        with os.fdopen(fd, 'w') as stream:
            stream.write(text)
            stream.flush()
            os.fsync(stream.fileno())
        os.replace(temporary, path)
    finally:
        if os.path.exists(temporary):
            os.unlink(temporary)


def operate(directory, request):
    directory.mkdir(parents=True, exist_ok=True)
    marker = directory / '.current-note'
    def safe(name):
        if not isinstance(name, str) or Path(name).name != name or not name.endswith('.md') or name.startswith('.'):
            raise ValueError('Invalid note filename')
        path = directory / name
        if path.is_symlink():
            raise ValueError('Note symlinks are not supported')
        return path
    def fresh(title):
        stem = re.sub(r'[^\w .-]', '-', title.strip(), flags=re.UNICODE).strip(' .-')[:80]
        stem = stem or datetime.now().strftime('Note %Y-%m-%d %H-%M-%S')
        if stem.endswith('.md'):
            stem = stem[:-3]
        name, n = stem + '.md', 2
        while (directory / name).exists():
            name = f'{stem} ({n}).md'
            n += 1
        return name
    action = request.get('action', 'load')
    if action == 'load':
        name = marker.read_text().strip() if marker.exists() else 'notes.md'
        path = safe(name)
        text = path.read_text() if path.exists() else ''
    else:
        name = request['name']
        path = safe(name)
        text = request['text']
        if action == 'open':
            target = safe(request['target'])
            if not target.is_file():
                raise ValueError('That note no longer exists')
        atomic(path, text)
        if action in ('new', 'saveAs'):
            name = fresh(request.get('title', '') if action == 'saveAs' else '')
            text = '' if action == 'new' else text
            atomic(safe(name), text)
        elif action == 'rename':
            title = request.get('title', '').strip()
            if not title:
                raise ValueError('Enter a note name')
            renamed = title if title.endswith('.md') else title + '.md'
            target = safe(renamed)
            if renamed != name:
                # Linking fails if the destination exists, preserving both notes.
                os.link(path, target)
                path.unlink()
                name = renamed
        elif action == 'delete':
            trash = directory / '.trash'
            trash.mkdir(exist_ok=True)
            if trash.is_symlink():
                raise ValueError('Trash folder must not be a symlink')
            destination = trash / (datetime.now().strftime('%Y%m%d-%H%M%S-%f-') + name)
            os.replace(path, destination)
            remaining = sorted(p.name for p in directory.glob('*.md') if not p.is_symlink())
            if remaining:
                name = remaining[0]
                text = safe(name).read_text()
            else:
                name = fresh('')
                text = ''
                atomic(safe(name), text)
        elif action == 'open':
            name = request['target']
            text = target.read_text()
        elif action != 'save':
            raise ValueError('Unknown note operation')
    atomic(marker, name)
    notes = sorted(p.name for p in directory.glob('*.md') if not p.is_symlink())
    return {'ok': True, 'name': name, 'text': text, 'notes': notes}


if __name__ == '__main__':
    try:
        print(json.dumps(operate(Path(sys.argv[1]), json.load(sys.stdin))))
    except Exception as error:
        print(json.dumps({'ok': False, 'error': str(error)}))
        sys.exit(1)
