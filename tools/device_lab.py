"""Mac lab only. No raw stdout, device identifiers or build logs in the summary."""
import argparse
import json
import os
import platform
import re
import subprocess
import tempfile
from pathlib import Path
from shutil import which

ROOT = Path(__file__).resolve().parents[1]
TARGETS = (("MacLab", "macosx"), ("PhoneLab", "iphoneos"))


class Blocked(Exception):
    pass


class Failed(Exception):
    pass


def project_root(path):
    root = path.resolve()
    required = ("apple/RemoteLab.xcodeproj/project.pbxproj",
                "tools/apple-smoke.sh", "tools/apple-smoke.swift")
    if not all((root / filename).is_file() for filename in required):
        raise Blocked("choose the Mactos.id directory containing apple/ and tools/ with --project")
    return root


def xcode_issue(message):
    """Only emit fixed categories. Diagnostics may contain usernames and paths."""
    message = message.lower()
    if "commandlinetools" in message or "command line tools instance" in message:
        return "Command Line Tools selected instead of full Xcode"
    if "license" in message or "licence" in message:
        return "review the license in Xcode"
    if "firstlaunch" in message or "first launch" in message or "additional components" in message:
        return "check first launch setup in Xcode"
    if "developer directory" in message or "developer path" in message:
        return "verify active developer directory"
    return "check xcodebuild -version locally"


def run(label, args, seconds=30):
    try:
        p = subprocess.run(args, cwd=ROOT, text=True, errors="replace",
                           stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                           stderr=subprocess.PIPE if label == "Xcode" else subprocess.DEVNULL, timeout=seconds)
    except (OSError, subprocess.TimeoutExpired):
        raise Blocked(label + " unavailable or timed out") from None
    if p.returncode:
        if label == "Xcode":
            raise Blocked("Xcode exit " + str(p.returncode) + " - " + xcode_issue(p.stderr or ""))
        error = Failed if label in ("MacLab", "PhoneLab", "native smoke") else Blocked
        raise error(label + " exited with code " + str(p.returncode))
    return p.stdout.strip()


def xcode_version():
    args = ["/usr/bin/xcodebuild", "-version"]
    try:
        xc = run("Xcode", args)
    except Blocked as error:
        developer = Path("/Applications/Xcode.app/Contents/Developer")
        if ("Command Line Tools selected" not in str(error) or "DEVELOPER_DIR" in os.environ
                or not (developer / "usr/bin/xcodebuild").is_file()):
            raise
        # Only affects this preflight process and its children, never xcode-select.
        print("Command Line Tools selected. Retrying with Xcode.app for this check only.")
        os.environ["DEVELOPER_DIR"] = str(developer)
        xc = run("Xcode", args)
    if not xc.startswith("Xcode "):
        raise Blocked("unexpected Xcode output")
    return version(xc[6:])


def version(raw):
    match = re.match(r"([0-9]{1,3}(?:\.[0-9]{1,3}){1,2})(?:\s|$)", raw)
    if not match:
        raise Blocked("version unavailable")
    return match.group(1)


def iphone_version(raw):
    try:
        devices = json.loads(raw)
    except ValueError:
        raise Blocked("invalid xcdevice response") from None
    if not isinstance(devices, list):
        raise Blocked("unexpected device list")
    # Local filtering only. Never print the response, name, serial, UDID or errors.
    found = [d for d in devices if isinstance(d, dict)
             and d.get("simulator") is False
             and d.get("platform") == "com.apple.platform.iphoneos"
             and d.get("modelName") == "iPhone 17 Pro"]
    if len(found) != 1 or found[0].get("available") is not True or found[0].get("error"):
        raise Blocked("verify one available physical iPhone 17 Pro in Xcode Device Hub")
    return version(str(found[0].get("operatingSystemVersion")))


def preflight(phone, build):
    if platform.system() != "Darwin":
        raise Blocked("requires macOS")
    mac = version(run("macOS", ["/usr/bin/sw_vers", "-productVersion"]))
    chip = run("CPU", ["/usr/sbin/sysctl", "-n", "machdep.cpu.brand_string"])
    if chip != "Apple M4" or int(mac.split(".")[0]) < 14:
        raise Blocked("expected Apple M4 and macOS 14+ for this run")
    if platform.machine() != "arm64":
        raise Blocked("use a native arm64 Terminal")
    print("Mac Apple M4 arm64, macOS", mac)
    print("Xcode", xcode_version())
    for _, sdk in TARGETS:
        print(sdk, "SDK", version(run(sdk, ["/usr/bin/xcrun", "--sdk", sdk, "--show-sdk-version"])))
    for tool in ("codex", "claude", "agy"):
        # Inventory only. Do not run a CLI against a personal profile.
        print(tool, "on PATH" if which(tool) else "not found on PATH")
    phone_error = None
    if phone:
        try:
            ios = iphone_version(run("xcdevice", ["/usr/bin/xcrun", "xcdevice", "list", "--timeout", "5"]))
            print("iPhone 17 Pro available, iOS", ios)
            if int(ios.split(".")[0]) < 17:
                raise Blocked("iOS below deployment target")
        except Blocked as error:
            # Neither unsigned build nor the local smoke suite requires a device.
            phone_error = error
            print("iPhone BLOCKED", error)
    else:
        print("iPhone NOT CHECKED")
    if build:
        with tempfile.TemporaryDirectory(prefix="MactosLab-") as tmp:
            for target, sdk in TARGETS:
                run(target, ["/usr/bin/xcodebuild", "-quiet", "-project", "apple/RemoteLab.xcodeproj",
                             "-target", target, "-configuration", "Debug", "-sdk", sdk,
                             "CODE_SIGNING_ALLOWED=NO", "SYMROOT=" + tmp + "/products",
                             "OBJROOT=" + tmp + "/obj", "build"], 900)
                print("PASS unsigned build", target)
            result = run("native smoke", ["/bin/bash", "tools/apple-smoke.sh"], 300)
            passed = [row for row in result.splitlines() if row.startswith("PASS ")]
            if len(set(passed)) != 8 or len(passed) != 8 or any(
                    row.startswith("FAIL ") for row in result.splitlines()):
                raise Blocked("native smoke incomplete")
            print("PASS 8/8 native synthetic and loopback")
    else:
        print("Build and smoke NOT TESTED")
    print("NOT TESTED signing, camera, screen capture, LAN and physical latency")
    if phone_error is not None:
        raise Blocked("physical iPhone check incomplete")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--project", type=Path, default=ROOT, help="trusted checkout containing apple/ and tools/")
    parser.add_argument("--iphone", action="store_true", help="inspect local Xcode device availability")
    parser.add_argument("--build", action="store_true", help="unsigned builds and synthetic loopback tests")
    options = parser.parse_args()
    try:
        ROOT = project_root(options.project)
        preflight(options.iphone, options.build)
    except Failed as error:
        print("FAIL", error)
        raise SystemExit(1)
    except Blocked as error:
        print("BLOCKED", error)
        raise SystemExit(2)
