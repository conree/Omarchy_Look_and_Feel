"""Notices the owner has already seen and closed with "Got it".

A notice about something Look & Feel cannot change (another program's lines in a
file it shares) is shown once. Its fingerprint is kept here; the same notice is
not raised again until what it describes changes.
"""
from __future__ import annotations

import json
import os
import re
import stat
import tempfile
from pathlib import Path

MAX_SEEN = 64
MAX_BYTES = 16 * 1024
FINGERPRINT = re.compile(r'[0-9a-f]{64}')


def _path() -> Path:
    from manual_app_registry import _state_path
    return _state_path().parent / 'seen-notices.json'


def seen() -> set[str]:
    path = _path()
    try:
        info = path.lstat()
    except FileNotFoundError:
        return set()
    if stat.S_ISLNK(info.st_mode) or not stat.S_ISREG(info.st_mode) or info.st_uid != os.getuid() or info.st_size > MAX_BYTES:
        return set()
    try:
        data = json.loads(path.read_text('utf-8'))
    except (OSError, ValueError):
        return set()
    items = data.get('seen') if isinstance(data, dict) else None
    if not isinstance(items, list):
        return set()
    return {item for item in items[-MAX_SEEN:] if isinstance(item, str) and FINGERPRINT.fullmatch(item)}


def mark_seen(fingerprint: str) -> None:
    if not isinstance(fingerprint, str) or not FINGERPRINT.fullmatch(fingerprint):
        raise ValueError('not a notice fingerprint')
    path = _path()
    current = [item for item in _ordered() if item != fingerprint]
    current.append(fingerprint)
    payload = json.dumps({'seen': current[-MAX_SEEN:]}, separators=(',', ':')).encode('utf-8')
    fd, temporary = tempfile.mkstemp(prefix='.seen-notices-', dir=path.parent)
    try:
        os.fchmod(fd, 0o600)
        with os.fdopen(fd, 'wb') as stream:
            stream.write(payload)
        os.replace(temporary, path)
    except BaseException:
        try:
            os.unlink(temporary)
        except FileNotFoundError:
            pass
        raise


def _ordered() -> list[str]:
    path = _path()
    try:
        data = json.loads(path.read_text('utf-8')) if path.is_file() and not path.is_symlink() else {}
    except (OSError, ValueError):
        return []
    items = data.get('seen') if isinstance(data, dict) else None
    return [item for item in items or [] if isinstance(item, str) and FINGERPRINT.fullmatch(item)][-MAX_SEEN:]
