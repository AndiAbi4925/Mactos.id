"""No provider login, saved sessions or inference. Only test a fresh Codex app-server."""
import json, os, selectors, shutil, subprocess, tempfile, time

def probe():
    binary = shutil.which("codex")
    if not binary:
        raise SystemExit("BLOCKED Codex unavailable")
    with tempfile.TemporaryDirectory() as home:
        env = dict(HOME=home, CODEX_HOME=home, PATH=os.defpath, TMPDIR=home)
        print(subprocess.check_output([binary, "--version"], cwd=home, env=env, text=True, stderr=subprocess.DEVNULL, timeout=10).strip())
        with subprocess.Popen([binary, "app-server", "--listen", "stdio://"], cwd=home,
                              env=env, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                              stderr=subprocess.DEVNULL, bufsize=0) as server:
            try:
                with selectors.DefaultSelector() as sel:
                    sel.register(server.stdout, selectors.EVENT_READ)
                    started = []
                    def call(method, params, ident=None, expect_error=False):
                        msg = {"method":method, "params":params}
                        if ident is not None:
                            msg["id"] = ident
                        server.stdin.write(json.dumps(msg).encode()+b"\n")
                        if ident is None:
                            return
                        deadline = time.monotonic()+10
                        while sel.select(max(0, deadline-time.monotonic())):
                            line = server.stdout.readline(65536)
                            if not line:
                                raise RuntimeError("app-server terminated")
                            result = json.loads(line)
                            if result.get("method") == "thread/started":
                                started.append(result["params"]["thread"]["id"])
                                continue
                            if result.get("id") == ident:
                                if expect_error:
                                    if "error" not in result or "result" in result:
                                        raise RuntimeError("unexpected access to missing fixture")
                                    return result["error"]["code"]
                                if "error" in result:
                                    raise RuntimeError(method+" rejected")
                                return result["result"]
                        raise TimeoutError(method)
                    info = call("initialize", {"clientInfo":{"name":"remote_poc","version":"0.1.0"}}, 1)
                    if not info.get("userAgent"):
                        raise RuntimeError("unknown initialize result")
                    call("initialized", {})
                    print("initialize OK")
                    account = call("account/read", {"refreshToken": False}, 9)
                    if "account" not in account or account["account"] is not None:
                        raise RuntimeError("expected a signed-out isolated profile")
                    auth_required = account.get("requiresOpenaiAuth")
                    if not isinstance(auth_required, bool):
                        raise RuntimeError("unexpected auth requirement")
                    print("account/read confirmed signed out, token refresh disabled")
                    print("OpenAI auth required by fixture configuration:", auth_required)
                    threads = call("thread/list", {"cwd":home, "limit":1}, 2)
                    if threads.get("data") != []:
                        raise RuntimeError("expected empty fixture")
                    print("thread/list OK, empty isolated workspace")
                    loaded = call("thread/loaded/list", {"limit":1}, 3)
                    if loaded.get("data") != []:
                        raise RuntimeError("unexpected loaded session")
                    print("thread/loaded/list OK, no loaded sessions")
                    missing = {"threadId":"00000000-0000-4000-8000-000000000000"}
                    code = call("thread/read", missing, 4, expect_error=True)
                    if code == -32601:
                        raise RuntimeError("thread/read unsupported")
                    print("thread/read missing ID rejected, code", code)
                    # Never send a turn, attach a real account, or access a project.
                    start = call("thread/start", {
                        "cwd":home, "ephemeral":True, "sandbox":"read-only",
                        "approvalPolicy":"untrusted"
                    }, 5)
                    ref = start["thread"]["id"]
                    if not start["thread"].get("ephemeral"):
                        raise RuntimeError("fixture not ephemeral")
                    loaded = call("thread/loaded/list", {"limit":2}, 6)
                    if loaded.get("data") != [ref]:
                        raise RuntimeError("wrong loaded thread set")
                    print("thread/start + thread/loaded/list identity match")
                    detail = call("thread/read", {"threadId":ref, "includeTurns":False}, 7)["thread"]
                    if detail["id"] != ref or detail["status"]["type"] != "idle":
                        raise RuntimeError("expected idle thread")
                    print("thread/read confirmed idle, no turn requested")
                    # Detach only the ephemeral fixture created by this process.
                    reply = call("thread/unsubscribe", {"threadId":ref}, 8)
                    if reply.get("status") != "unsubscribed":
                        raise RuntimeError("unexpected unsubscribe status")
                    if not ref or started != [ref]:
                        raise RuntimeError("missing, duplicate or unrelated thread/started")
                    print("thread/started matched fixture once, unsubscribe confirmed")
            finally:
                server.terminate()
                try:
                    server.wait(3)
                except subprocess.TimeoutExpired:
                    server.kill()

if __name__ == "__main__":
    probe()
