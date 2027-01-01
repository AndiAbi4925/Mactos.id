"""Mock provider contracts only. Never connects to a running agent."""
import unittest
from dataclasses import dataclass

@dataclass(frozen=True)
class Ref:
    host: str
    provider: str
    account: str
    workspace: str
    session: str
    request: str

def observe(event, fresh=True):
    if not fresh:
        return "stale"
    return {
        ("codex", "thread/status/changed", "active"): "running",
        ("claude", "PermissionRequest", ""): "review",
        ("agy", "conversations list", "active"): "open, task unknown",
        ("agy", "conversations list", "idle"): "closed, task unknown",
    }.get(event,"unknown")

class Fixtures(unittest.TestCase):
    def test_codex(self):
        e = ("codex", "thread/status/changed", "active")
        self.assertEqual(observe(e), "running")
        self.assertEqual(observe(e, False), "stale")
    def test_claude(self):
        self.assertEqual(observe(("claude","PermissionRequest","")), "review")
    def test_antigravity(self):
        for state in ("idle","active"):
            self.assertTrue(observe(("agy","conversations list",state)).endswith("unknown"))
    def test_unknown(self):
        self.assertEqual(observe(("other","event","")), "unknown")
    def test_request_identity(self):
        fields = ["host","claude","account","demo","session","request"]
        pending = {Ref(*fields)}
        for i in range(len(fields)):
            other = fields.copy()
            other[i] += "-changed"
            self.assertNotIn(Ref(*other), pending)
        pending.remove(Ref(*fields))
        self.assertNotIn(Ref(*fields), pending)

if __name__ == "__main__":
    unittest.main()
