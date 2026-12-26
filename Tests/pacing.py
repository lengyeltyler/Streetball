"""Check an extended rendered result. Report every failed target together."""
import json
import sys
from pathlib import Path

def evaluate(result):
    args, frames, fps, median, p95, p99, peak, stalls, draws, start, end, plays = result
    issues = []
    if int(args[2]) < 150 or frames/fps < 149.9:
        issues.append("short run")
    if fps < 60:
        issues.append("average below 60 FPS")
    if p95 > 16.67:
        issues.append("p95 above 16.67 ms")
    if p99 > 25:
        issues.append("p99 above 25 ms")
    if sum(stalls.values()) > 1:
        issues.append("recurring stalls over 50 ms")
    if args[0] == "uncapped" and fps <= 90:
        print("Advisory: preferred 90 FPS not exceeded")
    print(f"{args[0]}: {fps:.2f} FPS, p95 {p95:.2f}, p99 {p99:.2f}, peak {peak:.2f} ms, "
          f"{sum(stalls.values())} stalls, static memory {(end-start)/1048576:+.2f} MiB")
    print(", ".join(issues) or "Timing targets passed. Review memory trend and hardware separately.")
    return issues

if __name__ == "__main__":
    if len(sys.argv) < 2:
        raise SystemExit("Pass one or more rendered logs")
    failures = []
    for path in sys.argv[1:]:
        lines = Path(path).read_text().splitlines()
        results = [json.loads(line[7:]) for line in lines if line.startswith("RESULT ")]
        if len(results) != 1 or any("SCRIPT ERROR" in line for line in lines):
            raise SystemExit(f"Invalid rendered log: {path}")
        failures.extend(evaluate(results[0]))
    sys.exit(int(bool(failures)))
