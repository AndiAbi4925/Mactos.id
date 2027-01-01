"""No provider login, saved sessions or inference. Only test a fresh Codex app-server."""
import json, os, selectors, shutil, subprocess, tempfile, time

def probe():
    binary = shutil.which("codex")
    if not binary:
        print("Codex unavailable")
        return
    with tempfile.TemporaryDirectory() as home:
        env = dict(HOME=home, CODEX_HOME=home, PATH=os.defpath, TMPDIR=home)
        print(subprocess.check_output([binary, "--version"], cwd=home, env=env, text=True).strip())
        with subprocess.Popen([binary, "app-server", "--listen", "stdio://"], cwd=home,
                              env=env, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                              stderr=subprocess.DEVNULL, bufsize=0) as server:
            try:
                with selectors.DefaultSelector() as sel:
                    sel.register(server.stdout, selectors.EVENT_READ)
                    def call(method, params, ident=None):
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
                            if result.get("id") == ident:
                                if "error" in result:
                                    raise RuntimeError(method+" rejected")
                                return result["result"]
                        raise TimeoutError(method)
                    info = call("initialize", {"clientInfo":{"name":"remote_poc","version":"0.1.0"}}, 1)
                    if not info.get("userAgent"):
                        raise RuntimeError("unknown initialize result")
                    call("initialized", {})
                    print("initialize OK")
                    threads = call("thread/list", {"cwd":home, "limit":1}, 2)
                    if threads.get("data") != []:
                        raise RuntimeError("expected empty fixture")
                    print("thread/list OK, empty isolated workspace")
            finally:
                server.terminate()
                try:
                    server.wait(3)
                except subprocess.TimeoutExpired:
                    server.kill()

if __name__ == "__main__":
    probe()
