"""One row per team and coverage. Accept paired runs for diagnosis."""
import csv
import json
import statistics
import sys
from collections import Counter
from pathlib import Path

def rows_from(paths):
    games = {}
    rows = []
    for name in paths:
        with open(name) as f:
            for line in f:
                if line.startswith(("INVALID", "SCRIPT ERROR", "FAIL")):
                    raise ValueError(line)
                if line.startswith("ROW "):
                    rows.append(json.loads(line[4:]))
                elif line.startswith("GAME "):
                    i, score, count, *_ = json.loads(line[5:])
                    if i in games or score[0] == score[1]:
                        raise ValueError(f"Invalid game {i}")
                    games[i] = count
    if not games or set(games) != set(range(len(games))) or Counter(r["game"] for r in rows) != games:
        raise ValueError("Missing or duplicate games or rows")
    return rows

def mean(seq):
    data = list(seq)
    return round(statistics.mean(data), 3) if data else ""

def pct(n, d):
    return round(100*n/d, 2) if d else ""

def describe(rows):
    for side, team in enumerate(["Maple Street", "Schoolyard"]):
        for i, call in enumerate(["Man", "Two deep", "Press", "Blitz"]):
            snaps = [r for r in rows if r["team"] == side and r["play"] in "012" and r["call"] == i]
            throws = [r for r in snaps if r["target"] >= 0 or r.get("discard")]
            threats = [r for r in snaps if r["threat"] >= 0]
            sacks = sum(r["result"].startswith("SACK") for r in snaps)
            reads = Counter(r["decision"] for r in throws)
            yield dict(team=team, call=call, dropbacks=len(snaps), throws=len(throws),
                       completion_pct=pct(sum(r["event"] == "catch" for r in throws), len(throws)),
                       sacks=sacks, sack_pct=pct(sacks,len(snaps)), hits=sum(r["hit"] for r in snaps),
                       projected_threats=len(threats), threat_pct=pct(len(threats),len(snaps)),
                       first_threat_s=mean(r["threat"] for r in threats),
                       immediate=sum("immediate" in r["phases"] for r in snaps),
                       collapse=sum("collapse" in r["phases"] for r in snaps),
                       proximity_s=mean(r["pressure"] for r in snaps if r["pressure"] >= 0),
                       windup_s=mean(r["wind"] for r in throws), release_s=mean(r["release"] for r in throws),
                       approach_throws=reads["approach"], immediate_throws=reads["immediate"],
                       collapse_throws=reads["collapse"], openings=sum(r["opportunity"] for r in snaps),
                       run_reads=sum(r["ran"] for r in snaps), crossed=sum(r["escape"] for r in snaps),
                       uncovered_at_release=sum(r["separation"] > 2. for r in throws),
                       center=sum(r["target"] == side*5+4 for r in throws),
                       back=sum(r["target"] == side*5+3 for r in throws))

def write(out, records):
    rows = list(records)
    with Path(out).open("w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=rows[0], lineterminator="\n")
        writer.writeheader()
        writer.writerows(rows)

if __name__ == "__main__":
    write(sys.argv[1], describe(rows_from(sys.argv[2:])))
