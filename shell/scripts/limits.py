#!/usr/bin/env python3
"""AI plan limits as a JSON list of accounts.

limits.py [ID ...]   asks nobody about the accounts with these ids

Codex leaves its limits on this computer. Claude, Antigravity and GitHub Copilot are asked through their own programs,
`claude`, `agy` and `gh`. Only names and numbers are printed; whatever else those sources hold stays there.
"""
import json
import os
import re
import shutil
import subprocess
import sys
import time
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timedelta, timezone
from pathlib import Path
from zoneinfo import ZoneInfo

HOME = Path.home()
STATE = Path(os.environ.get("SATIN_STATE") or HOME / ".local/state/satin")
PATIENCE = 600     # seconds until a program is asked again
LENGTHS = {"5h": 18000, "daily": 86400, "weekly": 604800}
MONTHS = "Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split()


def moment(v):
    if isinstance(v, (int, float)):
        return int(v / 1000 if v > 1e11 else v)
    try:
        return int(datetime.fromisoformat(v).timestamp())
    except (TypeError, ValueError):
        return 0


def clock(text, now):
    """The next time it is "Dec 31, 10:30pm (Europe/Vienna)" or, today or tomorrow, "2pm (Europe/Vienna)"."""
    m = re.search(r"(?:([A-Z][a-z]{2}) (\d+)\D+?)?(\d+)(?::(\d+))?(am|pm) \(([^)]+)\)", text)
    if not m:
        return 0
    month, day, hour, minute, half, zone = m.groups()
    now = datetime.fromtimestamp(now, ZoneInfo(zone))
    at = now.replace(hour=int(hour) % 12 + 12 * (half == "pm"), minute=int(minute or 0), second=0, microsecond=0)
    # A little in the past is the moment it is being reset.
    past = now - timedelta(hours=1)
    if month:
        at = at.replace(month=MONTHS.index(month) + 1, day=int(day))
        if at < past:
            at = at.replace(year=at.year + 1)
    elif at < past:
        at += timedelta(days=1)
    return int(at.timestamp())


def claude(v, seen):
    """The answer of `claude -p /usage`, which is meant for people."""
    windows = []
    for line in v["result"].splitlines():
        m = re.match(r"Current (session|week)(?: \(([^)]*)\))?: ([\d.]+)% used(.*)", line)
        if m:
            label = "" if m[2] in (None, "all models") else re.sub(r" only$", "", m[2])
            windows.append({"label": label, "used": float(m[3]), "resetsAt": clock(m[4], seen), "length": LENGTHS["5h" if m[1] == "session" else "weekly"]})
    return windows and {"id": "claude", "name": "Claude", "maker": "Claude", "windows": windows, "seen": int(seen)}


def codex(lines, seen):
    """The last limits recorded in a session file, one JSON object per line."""
    for line in reversed(lines):
        if "rate_limits" not in line:
            continue
        try:
            v = json.loads(line)
        except ValueError:
            continue
        limits = (v.get("payload") or {}).get("rate_limits") or {}
        windows = []
        for key, usual in (("primary", 300), ("secondary", 10080)):
            w = limits.get(key)
            if not w or not isinstance(w.get("used_percent"), (int, float)):
                continue
            resets = moment(w.get("resets_at")) or int(seen + (w.get("resets_in_seconds") or 0))
            windows.append({"label": "", "used": float(w["used_percent"]), "resetsAt": resets, "length": int((w.get("window_minutes") or usual) * 60)})
        if windows:
            return {"id": "codex", "name": "Codex", "maker": "Codex", "windows": windows, "seen": int(seen)}
    return None


def antigravity(v, seen):
    """The answer of `agy usage --json`."""
    windows = [
        {
            "label": re.sub(r"\s+models$", "", group.get("name") or "", flags=re.I),
            "used": round((1 - b["remaining_fraction"]) * 100, 1),
            "resetsAt": moment(b.get("reset_time")),
            "length": LENGTHS.get(b.get("window"), 0),
        }
        for group in v["command"]["data"]["groups"]
        for b in group.get("buckets") or []
        if isinstance(b.get("remaining_fraction"), (int, float))
    ]
    return windows and {"id": "antigravity", "name": "Antigravity", "maker": "Antigravity", "windows": windows, "seen": int(seen)}


def copilot(v, seen):
    """The answer of GitHub's copilot_internal/user."""
    resets = moment(v.get("quota_reset_date_utc"))
    length = 0
    if resets:
        end = datetime.fromtimestamp(resets, timezone.utc)
        length = resets - int(end.replace(year=end.year - (end.month == 1), month=(end.month - 2) % 12 + 1, day=1).timestamp())
    windows = []
    for key, label in (("premium_interactions", ""), ("chat", "Chat"), ("completions", "Completions")):
        q = (v.get("quota_snapshots") or {}).get(key) or {}
        if q.get("unlimited") or not q.get("entitlement") or not isinstance(q.get("percent_remaining"), (int, float)):
            continue
        windows.append({"label": label, "used": min(100.0, max(0.0, 100 - q["percent_remaining"])), "resetsAt": resets, "length": length})
    return windows and {"id": "copilot", "name": "GitHub Copilot", "maker": "Copilot", "windows": windows, "seen": int(seen)}


def ask(name, command, parse, quiet=False):
    """Asks a program, or takes its last answer when that is still fresh, there is no new one, or it should be left alone."""
    if not shutil.which(command[0]):
        return None
    cache = STATE / f"limits-{name}.json"
    try:
        old, age = json.loads(cache.read_text()), time.time() - cache.stat().st_mtime
    except (OSError, ValueError):
        old, age = None, PATIENCE
    if quiet or 0 <= age < PATIENCE:
        return old
    STATE.mkdir(parents=True, exist_ok=True)
    try:
        done = subprocess.run(command, capture_output=True, text=True, timeout=30, stdin=subprocess.DEVNULL, cwd=STATE)
        old = parse(json.loads(done.stdout), time.time()) or old
    except (OSError, ValueError, KeyError, TypeError, AttributeError, subprocess.TimeoutExpired):
        pass
    # Written after a failure too, so that a program that is signed out is not asked all the time.
    cache.write_text(json.dumps(old))
    return old


def own():
    """What the last sessions of Codex say."""
    sessions = sorted((HOME / ".codex/sessions").glob("*/*/*/*.jsonl"), key=lambda f: f.stat().st_mtime)
    for f in reversed(sessions[-5:]):
        with f.open("rb") as h:
            h.seek(max(0, f.stat().st_size - 1_000_000))
            plan = codex(h.read().decode(errors="replace").splitlines(), f.stat().st_mtime)
        if plan:
            return plan
    return None


# No settings and servers, or it would start all of the user's hooks; and no session that shows up in the history.
CLAUDE = ["claude", "-p", "/usage", "--output-format", "json", "--no-session-persistence", "--strict-mcp-config", "--setting-sources", ""]


def read(quiet=()):
    with ThreadPoolExecutor() as pool:
        plans = [
            pool.submit(ask, "claude", CLAUDE, claude, "claude" in quiet),
            pool.submit(own),
            pool.submit(ask, "antigravity", ["agy", "--log-file", os.devnull, "usage", "--json"], antigravity, "antigravity" in quiet),
            pool.submit(ask, "copilot", ["gh", "api", "copilot_internal/user"], copilot, "copilot" in quiet),
        ]
        return [p.result() for p in plans if p.result()]


if __name__ == "__main__":
    json.dump(read(sys.argv[1:]), sys.stdout)
