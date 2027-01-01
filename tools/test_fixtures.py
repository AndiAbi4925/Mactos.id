"""Mock provider contracts only. Never connects to a running agent."""
import unittest
from dataclasses import dataclass
from agent_smoke import acp_list_state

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
    def test_acp_unauthorized_is_not_empty(self):
        envelope = {"jsonrpc":"2.0", "id":2}
        denied = {"code":-32000, "message":"Authentication required"}
        self.assertEqual(acp_list_state(dict(envelope, error=denied)), "authentication required")
        self.assertEqual(acp_list_state(dict(envelope, result={"sessions":[]})), "empty")

    def test_acp_rejects_irrelevant_or_inconsistent_data(self):
        envelope = {"jsonrpc":"2.0", "id":2}
        empty = {"sessions":[]}
        for payload in [dict(id=1, result=empty), dict(error={"code":-32603}),
                        dict(result=empty, error={}), dict(result={"sessions":[{"title":"SECRET"}]}),
                        dict(result=dict(empty, nextCursor="SECRET")), dict(result=None),
                        dict(error={"code":-32000, "message":"SECRET"})]:
            with self.assertRaises(RuntimeError) as caught:
                acp_list_state({**envelope, **payload})
            self.assertNotIn("SECRET", str(caught.exception))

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
