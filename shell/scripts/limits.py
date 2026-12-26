#!/usr/bin/env python3
"""AI plan limits, from what T3 Code and Codex leave on this computer. Prints a JSON list of accounts.

Only names and numbers are printed; whatever else those files hold stays there.
"""
import json
import sys
from datetime import datetime
from pathlib import Path

HOME = Path.home()
MAKERS = {"claudeAgent": "Claude", "opencode": "OpenCode"}
WHOLE = {"", "Session", "Weekly", "Monthly", "Overall"}


def moment(v):
    if isinstance(v, (int, float)):
        return int(v / 1000 if v > 1e11 else v)
    try:
        return int(datetime.fromisoformat(v).timestamp())
    except (TypeError, ValueError):
        return 0


def t3(v):
    limits = v.get("usageLimits") or {}
    if v.get("enabled") is False or not limits.get("windows"):
        return None
    driver = v.get("driver") or ""
    maker = MAKERS.get(driver, driver[:1].upper() + driver[1:])
    windows = [
        {
            "label": "" if (w.get("label") or "") in WHOLE else w["label"],
            "used": float(w["usedPercent"]),
            "resetsAt": moment(w.get("resetsAt")),
            "length": int((w.get("windowDurationMins") or 0) * 60),
        }
        for w in limits["windows"]
        if isinstance(w.get("usedPercent"), (int, float))
    ]
    return windows and {"id": v.get("instanceId") or driver, "name": v.get("displayName") or maker, "maker": maker, "windows": windows,
                        "seen": moment(limits.get("checkedAt"))}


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


def read():
    out = {}

    def keep(plan):
        if plan and (plan["id"] not in out or plan["seen"] > out[plan["id"]]["seen"]):
            out[plan["id"]] = plan

    for f in sorted((HOME / ".t3/caches").glob("*.json")):
        try:
            v = json.loads(f.read_text())
            keep(t3(v) if isinstance(v, dict) else None)
        except (OSError, ValueError, KeyError, TypeError, AttributeError):
            continue

    sessions = sorted((HOME / ".codex/sessions").glob("*/*/*/*.jsonl"), key=lambda f: f.stat().st_mtime)
    for f in reversed(sessions[-5:]):
        with f.open("rb") as h:
            h.seek(max(0, f.stat().st_size - 1_000_000))
            plan = codex(h.read().decode(errors="replace").splitlines(), f.stat().st_mtime)
        if plan:
            keep(plan)
            break
    return list(out.values())


if __name__ == "__main__":
    json.dump(read(), sys.stdout)
