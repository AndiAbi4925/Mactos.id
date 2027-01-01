"""Launch only on fresh CI devices, no UI actions, TCC grants or screenshots."""
import json
import os
from pathlib import Path
import subprocess
import sys
import time


def sim(*args, timeout=90):
    print("simctl", args[0], flush=True)
    return subprocess.check_output(["xcrun", "simctl", *args], text=True, timeout=timeout)


def smoke(family, app):
    devices = json.loads(sim("list", "devices", "available", "-j"))["devices"]
    candidates = [(runtime, d) for runtime, group in devices.items() for d in group
                  if ".iOS-" in runtime and (not os.environ.get("SIM_IOS_MAJOR") or
                  ".iOS-" + os.environ["SIM_IOS_MAJOR"] + "-" in runtime) and d["name"].startswith(family) and d["state"] == "Shutdown"]
    if not candidates:
        raise RuntimeError(f"No available shutdown {family} in CI")
    runtime, device = max(candidates, key=lambda pair: (pair[0], pair[1]["name"] == "iPhone 17 Pro"))
    uid = device["udid"]
    print("Selected", device["name"], runtime, flush=True)
    try:
        sim("bootstatus", uid, "-b", timeout=420)
        sim("install", uid, str(app), timeout=240)
        pid = int(sim("launch", uid, "org.example.RemoteLab.PhoneLab").rsplit(":",1)[1].strip())
        if pid < 2:
            raise RuntimeError("No valid process ID")
        time.sleep(5)
        os.kill(pid, 0)  # existence check only
        print("PASS", family, "PhoneLab launched and process survived five seconds")
    finally:
        try:
            sim("shutdown", uid, timeout=30)
        except subprocess.SubprocessError:
            print("WARN simulator cleanup timed out or failed on disposable runner")


if __name__ == "__main__":
    if os.environ.get("GITHUB_ACTIONS") != "true" or os.environ.get("RUNNER_ENVIRONMENT") != "github-hosted":
        sys.exit("Only for temporary hosted CI runners")
    app = Path(sys.argv[1]).resolve(strict=True)
    family = sys.argv[2]
    if family not in ("iPhone", "iPad"):
        sys.exit("Expected iPhone or iPad")
    smoke(family, app)
