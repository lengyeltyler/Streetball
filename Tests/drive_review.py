"""Audit repeat-attack rows independently. Any deterministic sweep blocks release."""
import collections
import json
import sys
from pathlib import Path

def inspect(path):
    labels = ["center","outside","quick-hook","quick-post","alternate"]
    reports = []
    snaps = []
    complete = False
    for line in Path(path).read_text().splitlines():
        if line.startswith(("SCRIPT ERROR", "FAIL", "ERROR:")):
            raise ValueError(line)
        if line == "Failures 0":
            complete = True
        if line.startswith("SNAP "):
            snaps.append(json.loads(line[5:]))
        if not line.startswith("DRIVES "):
            continue
        team,n,scores,plays,throws,catches,label = json.loads(line[7:])
        drives = collections.defaultdict(list)
        for row in snaps:
            if row[0] != team:
                raise ValueError("wrong offense")
            key = (row[1],row[2])
            if row[3] != len(drives[key]):
                raise ValueError("missing or duplicated snap")
            drives[key].append(row)
        if (len(drives)!=n or n<12 or len(snaps)!=plays or not 0<=catches<=throws or
            sum(r[7]>=0 for r in snaps)!=throws or
            sum(d[-1][-1].startswith("TOUCHDOWN") for d in drives.values())!=scores):
            raise ValueError("invalid drive report")
        reports.append((label,n,scores,plays,throws,catches))
        snaps=[]
    if not complete or snaps or [r[0] for r in reports]!=labels:
        raise ValueError("incomplete variant log")
    return reports

if __name__=="__main__":
    blocked=False
    for label,n,td,plays,throws,catches in inspect(sys.argv[1]):
        print(f"{label} {td}/{n} scoring drives, {catches}/{throws} receptions, {plays} snaps")
        if td==n:
            print("BLOCK all scripted drives scored")
            blocked=True
        elif 4*td>=3*n or (throws>=10 and catches==throws):
            print("REVIEW persistent repeat success or perfect catch sample")
    sys.exit(int(blocked))
