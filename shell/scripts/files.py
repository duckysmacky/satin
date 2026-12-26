#!/usr/bin/env python3
"""files.py recent            the last files programs opened, newest first
files.py find WORDS...      files in the home folder whose name has all the words, best first

Prints one path per line.
"""
import os
import sys
import time
import xml.etree.ElementTree as ET
from pathlib import Path
from urllib.parse import unquote, urlparse

HOME = Path.home()
SKIP = {"node_modules", "target", "build", "dist", "__pycache__", "venv", "Library", "Steam", "graphify-out"}
DEEPEST = 7
SECONDS = 1.2
MOST = 30


def recent(source, most=12):
    try:
        marks = ET.parse(source).getroot().iter("bookmark")
    except (OSError, ET.ParseError):
        return []
    dated = sorted(((m.get("visited") or m.get("modified") or "", m.get("href") or "") for m in marks), reverse=True)
    out = []
    for _, href in dated:
        path = unquote(urlparse(href).path) if href.startswith("file://") else ""
        if path and path not in out and os.path.isfile(path):
            out.append(path)
            if len(out) == most:
                break
    return out


def find(words, root=HOME, seconds=SECONDS):
    words = [w.lower() for w in words]
    until = time.monotonic() + seconds
    found = []
    # Breadth first: what is close to the home folder is what is usually meant.
    level = [str(root)]
    for depth in range(DEEPEST):
        deeper = []
        for folder in level:
            if time.monotonic() > until:
                return ranked(found, words)
            try:
                entries = list(os.scandir(folder))
            except OSError:
                continue
            for e in entries:
                if e.name.startswith("."):
                    continue
                low = e.name.lower()
                if all(w in low for w in words):
                    found.append((depth, e.path))
                if e.name not in SKIP and e.is_dir(follow_symlinks=False):
                    deeper.append(e.path)
        level = deeper
    return ranked(found, words)


def ranked(found, words):
    def cost(item):
        depth, path = item
        name = os.path.basename(path).lower()
        return (not name.startswith(words[0]), depth, len(name))

    return [p for _, p in sorted(found, key=cost)[:MOST]]


if __name__ == "__main__":
    if sys.argv[1:] == ["recent"]:
        print("\n".join(recent(HOME / ".local/share/recently-used.xbel")))
    elif sys.argv[1:2] == ["find"] and sys.argv[2:]:
        print("\n".join(find(sys.argv[2:])))
    else:
        sys.exit(__doc__)
