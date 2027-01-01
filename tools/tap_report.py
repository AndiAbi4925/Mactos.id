"""Read manually annotated frame numbers only. No video, network or third-party packages."""
import csv
import sys
from fractions import Fraction
from statistics import median


def number(s):
    if not (s.isascii() and s.isdigit() and 1 <= len(s) <= 10):
        raise ValueError
    return int(s)


def report(source):
    rows = csv.reader(source, strict=True)
    if next(rows, []) != ["run", "fps", "contact", "changed"]:
        raise ValueError
    runs = {1: [], 2: [], 3: []}
    clocks = {}
    for run, rate, start, end in rows:
        run, rate, start = map(number, (run, rate, start))
        if run not in runs or not 1 <= rate <= 10000:
            raise ValueError
        if run in clocks:
            fps, last = clocks[run]
            if rate != fps or start - last < fps:
                raise ValueError
        clocks[run] = (rate, start)
        delta = None if end == "timeout" else number(end) - start
        if delta is not None and delta < 0:
            raise ValueError
        runs[run].append(delta)
    labels = []
    for run, data in runs.items():
        count = len(data)
        valid = sorted(d for d in data if d is not None)
        missing = count - len(valid)
        result = "BLOCKED"
        stats = ""
        if valid:
            unit = Fraction(1000, clocks[run][0])
            p95 = valid[(95 * len(valid) - 1) // 100] * unit
            stats = (f" confirmed_only median_ms={float(median(valid)*unit):.3f}"
                     f" p95_ms={float(p95):.3f} frame_ms={float(unit):.3f}")
            if count >= 100 and not missing:
                result = "PASS" if p95 < 150 else "FAIL"
        labels.append(result)
        print(f"run={run} taps={count} unconfirmed={missing}{stats} latency={result}")
    overall = "FAIL" if "FAIL" in labels else "BLOCKED" if "BLOCKED" in labels else "PASS"
    print("Latency only, all three runs p95 <150 ms", overall)
    return {"PASS": 0, "FAIL": 1, "BLOCKED": 2}[overall]


if __name__ == "__main__":
    try:
        raise SystemExit(report(sys.stdin))
    except (csv.Error, ValueError, UnicodeError):
        sys.exit("Invalid CSV. Check columns, frame order, rate and tap spacing.")
