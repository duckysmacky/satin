import json
import os
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent / "shell/scripts"))
sys.dont_write_bytecode = True
os.environ["SATIN_STATE"] = tempfile.mkdtemp(prefix="satin-test-")
import files, limits, stash  # noqa: E402

PNG = b"\x89PNG\r\n\x1a\n" + b"\0\0\0\rIHDR" + (640).to_bytes(4, "big") + (480).to_bytes(4, "big")


class Stash(unittest.TestCase):
    def text(self, t, **more):
        return {**stash.make("text", t, text=t), **more}

    def test_the_same_thing_moves_up_and_keeps_its_pin(self):
        items = [self.text("b"), self.text("a", pinned=True)]
        items = stash.put(items, self.text("a"))
        self.assertEqual([(i["text"], i["pinned"]) for i in items], [("a", True), ("b", False)])

    def test_old_ones_go_but_pinned_ones_stay(self):
        items = [self.text("kept", pinned=True)]
        for n in range(200):
            items = stash.put(items, self.text(str(n)))
        self.assertEqual(len(items), stash.MOST["other"] + 1)
        self.assertEqual(items[-1]["text"], "kept")

    def test_a_screenshot_is_never_deleted_from_where_it_was_saved(self):
        shot = Path(tempfile.mkdtemp()) / "shot.png"
        shot.write_bytes(PNG)
        stash.main(["shot", str(shot)])
        item = stash.load()[0]
        self.assertEqual((item["w"], item["h"], item["shot"]), (640, 480, True))
        stash.main(["delete", item["id"]])
        self.assertTrue(shot.exists())
        self.assertEqual(stash.load(), [])

    def test_files_and_clear(self):
        stash.main(["files", "file:///tmp/a%20b.txt", "/tmp/c", "https://example.com"])
        item = stash.load()[0]
        self.assertEqual(item["files"], ["/tmp/a b.txt", "/tmp/c"])
        stash.main(["pin", item["id"]])
        stash.main(["code", "482913", "Bank"])
        stash.main(["clear"])
        self.assertEqual([i["kind"] for i in stash.load()], ["files"])

    def test_a_broken_index_is_an_empty_one(self):
        for bad in ("", "[]", "{", '{"items": 1}'[:9]):
            stash.INDEX.write_text(bad)
            self.assertEqual(stash.load(), [])

    def test_only_we_can_read_it(self):
        stash.main(["code", "1234", "x"])
        self.assertEqual(stash.INDEX.stat().st_mode & 0o077, 0)

    def test_the_list_is_there_from_the_start(self):
        stash.INDEX.unlink(missing_ok=True)
        stash.main(["start"])
        self.assertEqual(json.loads(stash.INDEX.read_text()), {"items": []})
        stash.main(["code", "1234", "x"])
        stash.main(["start"])
        self.assertEqual(len(stash.load()), 1)


class Limits(unittest.TestCase):
    def test_claude(self):
        text = """You are currently using your subscription to power your Claude Code usage

Current session: 71% used \u00b7 4h 40m of 5h \u00b7 resets Dec 26, 2pm (Europe/Vienna)
Current week (all models): 18% used \u00b7 day 2 of 7 \u00b7 resets Jan 2, 10:30am (Europe/Vienna)
Current week (Opus only): 0% used

Last 24h: 37% used something"""
        plan = limits.claude({"result": text}, 1798288000)
        self.assertEqual([(w["label"], w["used"], w["resetsAt"], w["length"]) for w in plan["windows"]],
                         [("", 71.0, 1798290000, 18000), ("", 18.0, 1798882200, 604800), ("Opus", 0.0, 0, 604800)])
        self.assertFalse(limits.claude({"result": "Not signed in"}, 0))

    def test_clock_without_a_date(self):
        now = 1798288000     # 13:26 in Vienna
        self.assertEqual(limits.clock("resets 2pm (Europe/Vienna)", now), 1798290000)
        self.assertEqual(limits.clock("resets 12:15am (Europe/Vienna)", now), 1798326900)

    def test_codex_takes_the_last_numbers(self):
        line = lambda n: json.dumps({"payload": {"rate_limits": {"primary": {"used_percent": n, "window_minutes": 300, "resets_at": 5000}, "secondary": None}}})
        plan = limits.codex([line(10), line(20), "rate_limits {broken", "{}"], 1000)
        self.assertEqual(plan["windows"], [{"label": "", "used": 20.0, "resetsAt": 5000, "length": 18000}])
        self.assertIsNone(limits.codex(["{}"], 0))

    def test_antigravity(self):
        bucket = {"remaining_fraction": 0.75, "reset_time": "2026-12-26T12:00:00Z", "window": "5h"}
        plan = limits.antigravity({"command": {"data": {"groups": [{"name": "Gemini Models", "buckets": [bucket, {"window": "weekly"}]}]}}}, 1000)
        self.assertEqual([(w["label"], w["used"], w["resetsAt"]) for w in plan["windows"]], [("Gemini", 25.0, 1798286400)])

    def test_copilot(self):
        quota = lambda **q: {"entitlement": 300, "percent_remaining": 40.0, "unlimited": False, **q}
        v = {"quota_reset_date_utc": "2026-03-01T00:00:00Z", "quota_snapshots": {"premium_interactions": quota(), "chat": quota(unlimited=True), "completions": quota(percent_remaining=-5)}}
        plan = limits.copilot(v, 1000)
        self.assertEqual([(w["label"], w["used"], w["length"]) for w in plan["windows"]], [("", 60.0, 28 * 86400), ("Completions", 100.0, 28 * 86400)])
        self.assertFalse(limits.copilot({"message": "Not Found"}, 0))

    def test_ask_keeps_the_last_answer(self):
        parse = lambda v, seen: {"n": v["n"]}
        cache = limits.STATE / "limits-x.json"
        self.assertIsNone(limits.ask("x", ["no-such-program"], parse))
        self.assertEqual(limits.ask("x", ["echo", '{"n": 1}'], parse), {"n": 1})
        self.assertEqual(limits.ask("x", ["echo", '{"n": 2}'], parse), {"n": 1})
        os.utime(cache, (0, 0))
        self.assertEqual(limits.ask("x", ["echo", "not json"], parse), {"n": 1})
        os.utime(cache, (0, 0))
        self.assertEqual(limits.ask("x", ["echo", '{"n": 3}'], parse, True), {"n": 1})
        self.assertEqual(limits.ask("x", ["echo", '{"n": 3}'], parse), {"n": 3})


class Files(unittest.TestCase):
    def test_find(self):
        root = Path(tempfile.mkdtemp())
        for p in ("deep/er/report final.txt", "report.txt", "node_modules/report.js", ".hidden/report", "my report.md"):
            (root / p).parent.mkdir(parents=True, exist_ok=True)
            (root / p).touch()
        names = [os.path.relpath(p, root) for p in files.find(["report"], root)]
        self.assertEqual(names, ["report.txt", "deep/er/report final.txt", "my report.md"])
        self.assertEqual(files.find(["final", "report"], root), [str(root / "deep/er/report final.txt")])

    def test_recent(self):
        d = Path(tempfile.mkdtemp())
        (d / "a b").touch()
        (d / "new").touch()
        (d / "r.xbel").write_text(f'<xbel><bookmark href="file://{d}/a%20b" visited="2026-01-01"/><bookmark href="file://{d}/new" visited="2026-02-01"/>'
                                  '<bookmark href="file:///gone" visited="2026-03-01"/></xbel>')
        self.assertEqual(files.recent(d / "r.xbel"), [str(d / "new"), str(d / "a b")])
        self.assertEqual(files.recent(d / "none"), [])


if __name__ == "__main__":
    unittest.main()
