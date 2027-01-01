"""Synthetic tests of the operator tools. No device or account access."""
import io
import json
import os
import subprocess
import unittest
import tempfile
from pathlib import Path
from contextlib import redirect_stdout
from unittest.mock import patch

import device_lab as lab
from tap_report import report


class DeviceChecks(unittest.TestCase):
    base = dict(modelName="iPhone 17 Pro", simulator=False, available=True,
                platform="com.apple.platform.iphoneos", identifier="SECRET",
                name="SECRET", operatingSystemVersion="27.3 (SECRET)")

    def test_filter(self):
        self.assertEqual(lab.iphone_version(json.dumps([
            dict(self.base, simulator=True), self.base])), "27.3")

    def test_ambiguous_or_unavailable(self):
        for rows in [[], [self.base, self.base], [dict(self.base, simulator=True)],
                     [dict(self.base, available=False)], [dict(self.base, error={"name":"SECRET"})],
                     [dict(self.base, modelName="iPhone 17 Pro Max")], [{}], {}]:
            with self.subTest(rows=rows), self.assertRaises(lab.Blocked) as caught:
                lab.iphone_version(json.dumps(rows))
            self.assertNotIn("SECRET", str(caught.exception))

    @patch("device_lab.platform.system", return_value="Linux")
    @patch("device_lab.subprocess.run")
    def test_non_mac(self, proc, _):
        with self.assertRaises(lab.Blocked):
            lab.preflight(True, True)
        proc.assert_not_called()

    @patch.dict(os.environ, {}, clear=True)
    @patch("device_lab.Path.is_file", return_value=True)
    @patch("device_lab.subprocess.run")
    def test_clt_retry_is_local(self, proc, _):
        proc.side_effect = [subprocess.CompletedProcess([], 1, "", "SECRET CommandLineTools"),
                            subprocess.CompletedProcess([], 0, "Xcode 27.3\nBuild version TEST")]
        out = io.StringIO()
        with redirect_stdout(out):
            self.assertEqual(lab.xcode_version(), "27.3")
        self.assertNotIn("SECRET", out.getvalue())
        self.assertEqual(os.environ["DEVELOPER_DIR"], "/Applications/Xcode.app/Contents/Developer")
        self.assertEqual([call.args[0] for call in proc.call_args_list],
                         [["/usr/bin/xcodebuild", "-version"]] * 2)

    @patch.dict(os.environ, {"DEVELOPER_DIR": "SECRET"})
    @patch("device_lab.subprocess.run")
    def test_respect_explicit_selection(self, proc):
        proc.return_value = subprocess.CompletedProcess([], 1, "", "SECRET CommandLineTools")
        with self.assertRaises(lab.Blocked) as caught:
            lab.xcode_version()
        self.assertNotIn("SECRET", str(caught.exception))
        self.assertEqual(proc.call_count, 1)
        self.assertEqual(os.environ["DEVELOPER_DIR"], "SECRET")

    @patch("device_lab.subprocess.run")
    def test_xcode_diagnostics(self, proc):
        for issue, label in [("license", "license"), ("first launch", "setup"),
                             ("developer path", "directory"), ("other", "version")]:
            proc.return_value = subprocess.CompletedProcess([], 1, "", "SECRET " + issue)
            with self.assertRaisesRegex(lab.Blocked, label) as caught:
                lab.xcode_version()
            self.assertNotIn("SECRET", str(caught.exception))

    def test_project_root(self):
        self.assertEqual(lab.project_root(lab.ROOT), lab.ROOT)
        with tempfile.TemporaryDirectory() as folder, self.assertRaises(lab.Blocked):
            lab.project_root(Path(folder))

    def simulate(self, smoke, devices=None):
        responses = ["27.3.1","Apple M4","Xcode 27.3\nBuild version SECRET","27.3","27.3",
                     json.dumps([self.base] if devices is None else devices),"SECRET","SECRET",smoke]
        out = io.StringIO()
        with patch("device_lab.platform.system", return_value="Darwin"), \
                patch("device_lab.platform.machine", return_value="arm64"), \
                patch("device_lab.subprocess.run", side_effect=[
                    subprocess.CompletedProcess([], 0, value) for value in responses]) as run, \
                redirect_stdout(out):
            if devices == []:
                with self.assertRaisesRegex(lab.Blocked, "physical iPhone"):
                    lab.preflight(True, True)
                self.assertIn("iPhone BLOCKED", out.getvalue())
                self.assertIn("PASS 8/8", out.getvalue())
            else:
                lab.preflight(True, True)
        args = [x[0][0] for x in run.call_args_list]
        builds = [cmd for cmd in args if "build" in cmd]
        self.assertEqual(len(builds), 2)
        self.assertTrue(all("CODE_SIGNING_ALLOWED=NO" in cmd for cmd in builds))
        self.assertNotIn("SECRET", out.getvalue())
        self.assertIn("NOT TESTED signing", out.getvalue())

    @patch("device_lab.subprocess.run")
    def test_build_failure_is_not_pass(self, proc):
        proc.return_value = subprocess.CompletedProcess([], 65, "SECRET")
        with self.assertRaises(lab.Failed) as caught:
            lab.run("PhoneLab", ["xcodebuild"])
        self.assertNotIn("SECRET", str(caught.exception))

    def test_redaction_and_unsigned(self):
        self.simulate("\n".join("PASS " + str(i) for i in range(8)))

    def test_no_iphone_still_checks_builds(self):
        self.simulate("\n".join("PASS " + str(i) for i in range(8)), devices=[])

    def test_incomplete(self):
        with self.assertRaises(lab.Blocked):
            self.simulate("PASS first\n" * 8)


class Latency(unittest.TestCase):
    def sample(self, delta=17, misses=0, taps=100, slower=0):
        s = "run,fps,contact,changed\n"
        for run in (1, 2, 3):
            for i in range(taps):
                at = i * 120
                end = "timeout" if run == 3 and i < misses else at + delta + int(i < slower)
                s += f"{run},120,{at},{end}\n"
        return s

    def check(self, raw, expected):
        out = io.StringIO()
        with redirect_stdout(out):
            self.assertEqual(report(io.StringIO(raw)), expected)
        return out.getvalue()

    def test_nearest_rank_and_strict_threshold(self):
        self.check(self.sample(slower=5), 0)
        self.check(self.sample(slower=6), 1)
        self.check(self.sample(delta=18), 1)

    def test_missing(self):
        self.assertIn("unconfirmed=1 ", self.check(self.sample(misses=1), 2))
        self.check(self.sample(taps=99), 2)
        self.check(self.sample(misses=100), 2)

    def test_bad_data(self):
        for row in ["1,120,120,119","1,0,0,1","1,120,0,1\n1,120,119,121",
                    "1,120,0,1\n1,240,240,241","1,120,0,private"]:
            with self.assertRaises(ValueError):
                self.check("run,fps,contact,changed\n"+row, 0)


if __name__ == "__main__":
    unittest.main()
