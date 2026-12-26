"""Validate and summarize the instrumented Godot sessions. No packages required."""
import json
import math
import sys
from collections import Counter
from pathlib import Path

from pacing import evaluate


def row(lines, key):
    matches = [json.loads(line[len(key)+1:]) for line in lines if line.startswith(key+" ")]
    if len(matches) != 1:
        raise ValueError(f"expected one {key}, got {len(matches)}")
    return matches[0]


def inspect(lines):
    issues = []
    device, startup, session, windows, memory, result = (
        row(lines, k) for k in ("DEVICE", "STARTUP", "SESSION", "WINDOWS", "MEMORY", "RESULT")
    )
    args, n, fps, median, p95, p99, peak, states, draws, start, end, plays = result
    outliers = [json.loads(item[len("OUTLIER "):]) for item in lines if item.startswith("OUTLIER ")]
    stalls = [item for item in outliers if not item["startup"]]
    if any(("SCRIPT ERROR" in line or line.startswith("ERROR:")) for line in lines):
        issues.append("engine or script error")
    if (device["display"] == "headless" or startup["engine_to_first_post_draw_ms"] <= 0 or
            draws <= 0 or not windows.get("pre_to_post_draw")):
        issues.append("missing rendered frame evidence")
    if not all(math.isfinite(x) and x > 0 for x in (n, fps, median, p95, p99, peak)):
        issues.append("invalid frame statistics")
    if not median <= p95 <= p99 <= peak or windows["measured"] != [n, median, p95, p99, peak]:
        issues.append("inconsistent measured window")
    if Counter(item["from"] for item in stalls) != states or bool(stalls) != (peak > 50):
        issues.append("stall inventory mismatch")
    if args[1] == "exact" and (
        device["viewport"] != "(1920.0, 1080.0)" or session["viewport_changes"]
    ):
        issues.append("viewport changed or was not exact 1080p")
    if args[1] == "native" and (device["viewport"].replace(".0", "") != device["screen"] or session["viewport_changes"]):
        issues.append("native viewport mismatch")
    if device["cap"] or device["vsync"] != {"normal": 1, "uncapped": 0}[args[0]]:
        issues.append("sync or frame limit mismatch")
    if plays <= 0:
        issues.append("no plays completed")
    return issues, device, startup, session, windows, memory, result, outliers


def report(path):
    lines = path.read_text().splitlines()
    issues, device, startup, session, windows, memory, result, outliers = inspect(lines)
    print(f"\n{path.name}  {device['viewport']}  {device['audio']} audio  "
          f"{startup['launch_to_first_post_draw_ms']:.1f} ms to first post-draw")
    for line in lines:
        if line.startswith(("CACHE ", "ERROR:", "WARNING:")):
            print(line)
    label = "prescribed endings" if session.get("prescribed_endings") else "complete games"
    print(f"{len(session['complete'])} {label}, {session['last_plays']} plays in last segment, "
          f"{session['focus_or_resize_events']} focus or resize events")
    print(f"Static range {min(x[1] for x in memory)/1048576:.2f}–"
          f"{max(x[1] for x in memory)/1048576:.2f} MiB, resources {memory[0][3]}→{memory[-1][3]}")
    print("window                        count    p50    p95    p99    max (ms)")
    for key, (n, median, p95, p99, peak) in windows.items():
        print(f"{key:28} {n:6d} {median:6.2f} {p95:6.2f} {p99:6.2f} {peak:7.2f}")
    print("startup  sec  from→to  total   prep   draw   tail  physics   cue  event")
    for x in outliers:
        print(f"{int(x['startup']):>3} {x['since_start_ms']/1000:7.2f} {x['from']}→{x['to']} "
              f"{x['interval_ms']:6.2f} {x['process_to_pre_ms']:6.2f} "
              f"{x['pre_to_post_ms']:6.2f} {x['post_to_process_ms']:6.2f} "
              f"{x['physics_ms']:6.2f} {x.get('cue_cpu_ms', 0):6.2f} "
              f"{'focus/resize' if x['focus_or_resize_event'] else '-'}")
    if path.stem == "camera":
        for key in ("camera_toggle_500ms", "assisted_tackle", "pass_15yd_plus", "rematch_frame"):
            if key not in windows:
                issues.append(f"missing {key} diagnostic")
    if path.stem in ("normal", "uncapped"):
        args = result[0]
        if args[:2] != [path.stem, "exact"] or len(args) != 3 or device["audio"] == "Dummy":
            issues.append("incorrect gate workload")
        issues += evaluate(result)
    if issues:
        print("Issues: " + ", ".join(issues))
    return issues


def main(folder):
    folder = Path(folder)
    issues = []
    for key in ("normal", "warm", "uncapped", "dummy", "retina", "native", "camera"):
        path = folder / f"{key}.log"
        if not path.is_file():
            if key in ("normal", "uncapped"):
                issues.append(f"missing {key} gate")
            continue
        try:
            issues.extend(report(path))
        except (ValueError, TypeError, IndexError, KeyError, ZeroDivisionError) as exc:
            issues.append(f"invalid {key} log ({exc})")
    print("\n" + ("Review required: " + ", ".join(issues) if issues
                   else "Timing gates passed. Review memory, scene coverage and device limits separately."))
    return int(bool(issues))


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("Pass the Verification/pacing.XXXXXXXX directory.")
    sys.exit(main(sys.argv[1]))
