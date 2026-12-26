#!/usr/bin/env python3
"""The list of copied things. The shell only reads stash.json; every change goes through here.

stash.py start               makes an empty list if there is none
stash.py add                 what is on the clipboard now (run by `wl-paste --watch`)
stash.py files PATH|URL...   files dropped on the pill
stash.py shot PATH           a screenshot that was just saved
stash.py code CODE FROM      a login code out of a notification
stash.py copy|pin|delete ID
stash.py clear               everything that is not pinned
"""
import fcntl
import hashlib
import json
import os
import struct
import subprocess
import sys
import time
from pathlib import Path
from urllib.parse import quote, unquote, urlparse

STATE = Path(os.environ.get("SATIN_STATE") or Path.home() / ".local/state/satin")
INDEX = STATE / "stash.json"
PICTURES = STATE / "stash"
MOST = {"image": 60, "other": 150}
LONGEST_TEXT = 200_000
SECRET = {"x-kde-passwordManagerHint", "application/x-nspasteboard-concealed-type"}


def load():
    try:
        return json.loads(INDEX.read_text())["items"]
    except (FileNotFoundError, ValueError, KeyError, TypeError):
        return []


def save(items):
    tmp = INDEX.with_suffix(".tmp")
    tmp.write_text(json.dumps({"items": items}, ensure_ascii=False))
    tmp.replace(INDEX)


def drop_picture(item):
    # Only what was put into our own folder is ours to delete; a screenshot stays where it was saved.
    path = Path(item.get("path") or "/")
    if path.parent == PICTURES:
        path.unlink(missing_ok=True)


def put(items, item):
    """Newest first. The same thing copied again moves up and keeps its id and pin."""
    old = next((i for i in items if i["id"] == item["id"]), None)
    if old:
        item = {**old, **item, "pinned": old["pinned"]}
        items = [i for i in items if i is not old]
    items = [item, *items]

    seen = {"image": 0, "other": 0}
    kept = []
    for i in items:
        kind = "image" if i["kind"] == "image" else "other"
        if not i["pinned"]:
            seen[kind] += 1
            if seen[kind] > MOST[kind]:
                drop_picture(i)
                continue
        kept.append(i)
    return kept


def make(kind, key, **more):
    digest = hashlib.sha256(key if isinstance(key, bytes) else key.encode()).hexdigest()[:16]
    return {"id": digest, "kind": kind, "at": int(time.time() * 1000), "pinned": False, **more}


def png_size(data):
    return struct.unpack(">II", data[16:24]) if data[:8] == b"\x89PNG\r\n\x1a\n" and len(data) >= 24 else (0, 0)


def paths(uris):
    out = []
    for u in uris:
        u = u.strip()
        if u.startswith("file://"):
            out.append(unquote(urlparse(u).path))
        elif u.startswith("/"):
            out.append(u)
    return out


def paste(kind):
    return subprocess.run(["wl-paste", "-n", "-t", kind], capture_output=True, timeout=10).stdout


def from_clipboard():
    if os.environ.get("CLIPBOARD_STATE") in ("sensitive", "clear", "nil"):
        return None
    types = subprocess.run(["wl-paste", "-l"], capture_output=True, text=True, timeout=10).stdout.split("\n")
    if SECRET & set(types):
        return None

    if "text/uri-list" in types:
        files = paths(paste("text/uri-list").decode(errors="replace").splitlines())
        if files:
            return make("files", "\n".join(files), files=files)

    text_type = next((t for t in ("text/plain;charset=utf-8", "UTF8_STRING", "text/plain") if t in types), None)
    if "image/png" in types and not text_type:
        data = paste("image/png")
        if not data:
            return None
        w, h = png_size(data)
        item = make("image", data, w=w, h=h, bytes=len(data), shot=False)
        item["path"] = str(PICTURES / f"{item['id']}.png")
        Path(item["path"]).write_bytes(data)
        return item

    if text_type:
        text = paste(text_type).decode(errors="replace")
        if text.strip() and len(text) <= LONGEST_TEXT:
            return make("text", text, text=text)
    return None


def copy(item):
    # wl-copy stays behind to serve the clipboard, so it must not hold on to our output.
    quiet = {"stdout": subprocess.DEVNULL, "stderr": subprocess.DEVNULL, "check": True}
    if item["kind"] == "image":
        with open(item["path"], "rb") as f:
            subprocess.run(["wl-copy", "-t", "image/png"], stdin=f, **quiet)
    elif item["kind"] == "files":
        uris = "".join(f"file://{quote(p)}\r\n" for p in item["files"])
        subprocess.run(["wl-copy", "-t", "text/uri-list"], input=uris.encode(), **quiet)
    else:
        subprocess.run(["wl-copy", "-t", "text/plain;charset=utf-8"], input=item["text"].encode(), **quiet)


def main(argv):
    if not argv:
        sys.exit(__doc__)
    cmd, args = argv[0], argv[1:]
    os.umask(0o077)
    PICTURES.mkdir(parents=True, exist_ok=True)

    new = None
    if cmd == "add":
        new = from_clipboard()
    elif cmd == "files":
        files = paths(args)
        new = make("files", "\n".join(files), files=files) if files else None
    elif cmd == "shot":
        data = Path(args[0]).read_bytes()
        w, h = png_size(data)
        new = make("image", data, path=args[0], w=w, h=h, bytes=len(data), shot=True)
    elif cmd == "code":
        new = make("code", args[0], text=args[0], **{"from": args[1]})

    with open(STATE / "stash.lock", "w") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        items = load()
        if cmd in ("add", "files", "shot", "code"):
            if not new:
                return
            known = next((i for i in items if i["id"] == new["id"]), None)
            if known and known["kind"] == "image" and cmd == "add":
                # A screenshot comes twice, as a file and through the clipboard. The file is the better one.
                if known["path"] != new["path"]:
                    Path(new["path"]).unlink(missing_ok=True)
                new = {**known, "at": new["at"]}
            elif known and known["kind"] == "code" and cmd == "add":
                new = {**known, "at": new["at"]}
            save(put(items, new))
            print(new["id"])
        elif cmd == "start":
            if not INDEX.exists():
                save([])
        elif cmd == "clear":
            for i in items:
                if not i["pinned"]:
                    drop_picture(i)
            save([i for i in items if i["pinned"]])
        elif cmd in ("copy", "pin", "delete"):
            item = next((i for i in items if i["id"] == args[0]), None)
            if not item:
                sys.exit(f"no such item: {args[0]}")
            if cmd == "copy":
                copy(item)
            elif cmd == "pin":
                item["pinned"] = not item["pinned"]
                save(items)
            else:
                drop_picture(item)
                save([i for i in items if i is not item])
        else:
            sys.exit(__doc__)


if __name__ == "__main__":
    main(sys.argv[1:])
