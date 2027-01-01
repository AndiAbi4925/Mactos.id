"""No install, login, prompt, tool invocation or inference. Only verified test CLIs."""
import argparse
import json
import os
from pathlib import Path
import selectors
import shlex
import subprocess
import sys
import uuid
import tempfile


def acp_list_state(reply):
    """Distinguish sign-in from an actual empty result in the anonymous test."""
    if not isinstance(reply, dict) or reply.get("jsonrpc") != "2.0" or reply.get("id") != 2:
        raise RuntimeError("unrelated ACP response")
    if "error" in reply and "result" not in reply:
        error = reply["error"]
        if (isinstance(error, dict) and error.get("code") == -32000
                and error.get("message") == "Authentication required"):
            return "authentication required"
    elif "error" not in reply:
        result = reply.get("result")
        if isinstance(result, dict) and result.get("sessions") == [] and not result.get("nextCursor"):
            return "empty"
    raise RuntimeError("unexpected ACP session/list reply in anonymous fixture")


def claude_initialization(root, cwd, run):
    # No settings outside the temporary profile. Hooks never emit instructions,
    # retain event payloads or read the transcript path.
    expected = str(uuid.uuid4())
    helper = root / "check_event.py"
    helper.write_text("""import json, sys
from pathlib import Path
event = json.load(sys.stdin)
name, expected, directory = sys.argv[1:]
field, value = {"Setup": ("trigger","init"), "SessionStart": ("source","startup")}[name]
if (event.get("hook_event_name") == name and event.get(field) == value
        and event.get("session_id") == expected
        and Path(event.get("cwd", "")).resolve() == Path(directory).resolve()):
    with (Path(__file__).parent / name).open("a") as out:
        out.write("1")
""")
    hooks = {}
    for name, matcher in (("Setup","init"),("SessionStart","startup")):
        command = shlex.join([sys.executable, "-I", str(helper), name, expected, str(cwd)])
        hooks[name] = [{"matcher": matcher, "hooks":[{"type":"command", "command":command}]}]
    config = root / "hooks.json"
    config.write_text(json.dumps({"hooks":hooks}))
    run("--init-only", "--session-id", expected, "--settings", str(config),
        "--setting-sources", "user", "--strict-mcp-config")
    for name in hooks:
        marker = root / name
        if not marker.is_file() or marker.read_text() != "1":
            raise RuntimeError(name + " fixture event missing or duplicate")
        print("PASS Claude", name, "matched synthetic ID and workspace")


def check(binary, provider):
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        cwd = root / "fixture"
        cwd.mkdir()
        options = dict(
            cwd=cwd, stderr=subprocess.DEVNULL, stdout=subprocess.PIPE,
            env=dict(PATH=os.defpath, HOME=tmp, TMPDIR=tmp, DISABLE_AUTOUPDATER="1",
                     CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC="1", DISABLE_TELEMETRY="1",
                     CLAUDE_CONFIG_DIR=str(root/"claude"), DO_NOT_TRACK="1", NO_COLOR="1",
                     XDG_CONFIG_HOME=str(root/"config"), XDG_DATA_HOME=str(root/"data"),
                     XDG_CACHE_HOME=str(root/"cache"), TERM="dumb"))

        def run(*args, expected=0):
            result = subprocess.run([binary, *args], stdin=subprocess.DEVNULL,
                                    timeout=15, **options)
            if result.returncode != expected:
                raise RuntimeError("Unexpected exit code: "+str(result.returncode))
            return result.stdout.decode().strip()

        version = run("--version")
        if provider == "claude":
            if version != "2.1.358 (Claude Code)":
                raise RuntimeError("Review new Claude CLI version before probing")
            status = json.loads(run("auth","status","--json",expected=1))
            if status.get("loggedIn") is not False or status.get("authMethod") != "none":
                raise RuntimeError("Unexpected authentication state")
            print("PASS Claude Code 2.1.358 reports no login")
            if json.loads(run("agents","--json","--cwd",str(cwd))) != []:
                raise RuntimeError("Expected no agents in isolated workspace")
            print("PASS Claude agents empty scoped list")
            claude_initialization(root, cwd, run)
            return

        if version != "1.6.7":
            raise RuntimeError("Review new Antigravity CLI version before probing")
        if run("conversations","list","--limit","1") != "No saved conversations found.":
            raise RuntimeError("Unexpected conversation list")
        print("PASS agy 1.6.7 empty saved conversation list")
        with subprocess.Popen([binary,"acp","--disable-telemetry"],
                              stdin=subprocess.PIPE, **options) as server:
            try:
                request = {"jsonrpc":"2.0","id":1,"method":"initialize",
                           "params":{"protocolVersion":1,"clientCapabilities":{},
                                     "clientInfo":{"name":"lab","version":"0.1"}}}
                server.stdin.write(json.dumps(request).encode()+b"\n")
                server.stdin.flush()
                with selectors.DefaultSelector() as sel:
                    sel.register(server.stdout, selectors.EVENT_READ)
                    if not sel.select(15):
                        raise TimeoutError("ACP initialize")
                    line = server.stdout.readline(65536)
                    if not line:
                        raise RuntimeError("ACP stopped without handshake")
                    reply = json.loads(line)
                    if reply.get("id") != 1 or reply.get("result",{}).get("protocolVersion") != 1:
                        raise RuntimeError("ACP did not confirm protocol 1")
                    caps = reply["result"].get("agentCapabilities",{})
                    print("PASS ACP initialize v1; loadSession:",caps.get("loadSession") is True,
                          "list advertised:", "list" in caps.get("sessionCapabilities",{}))
                    if "list" not in caps.get("sessionCapabilities",{}):
                        raise RuntimeError("session/list not advertised")
                    req = {"jsonrpc":"2.0","id":2,"method":"session/list",
                           "params":{"cwd":str(cwd)}}
                    server.stdin.write(json.dumps(req).encode()+b"\n")
                    server.stdin.flush()
                    if not sel.select(10):
                        raise TimeoutError("ACP session/list")
                    response = json.loads(server.stdout.readline(65536))
                    state = acp_list_state(response)
                    if state == "authentication required":
                        print("PASS ACP refuses anonymous session/list (-32000), authenticated list NOT TESTED")
                    else:
                        print("PASS ACP session/list empty scoped result")
            finally:
                server.terminate()
                try:
                    server.wait(3)
                except subprocess.TimeoutExpired:
                    server.kill()


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("provider",choices=["claude","agy"])
    parser.add_argument("binary",type=Path)
    args = parser.parse_args()
    check(args.binary.resolve(strict=True), args.provider)
