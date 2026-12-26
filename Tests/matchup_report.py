"""Matchup, receiver and explosive-play diagnostics from production league logs."""
import sys
from collections import Counter
from pathlib import Path
import json
from formations import rows_from, mean, pct, write

teams = ["Maple Street", "Schoolyard"]
calls = ["Man", "Two deep", "Press", "Blitz"]
plays = ["Corner post", "Scissors", "Buttonhook", "Sweep"]
names = [p["name"] for p in json.loads((Path(__file__).resolve().parents[1]/"Game/Roster.json").read_text())]

def matchups(rows):
    for t, team in enumerate(teams):
        for i, play in enumerate(plays):
            for j, call in enumerate(calls):
                a = [r for r in rows if r["team"] == t and r["play"] == str(i) and r["call"] == j]
                b = [r for r in a if r["target"] >= 0 or r.get("discard")]
                c = [r for r in b if r["event"] == "catch"]
                td = sum(r["result"].startswith("TOUCHDOWN") for r in a)
                ordinary = [r for r in a if not r.get("try",r["result"].startswith("CONVERSION"))]
                converted = sum("FIRST DOWN" in r["result"] or r["result"].startswith("TOUCHDOWN") for r in ordinary)
                yield dict(team=team, play=play, defense=call, snaps=len(a), mean_gain_yd=mean(r["yards"] for r in a),
                           attempts=len(b), catches=len(c), completion_pct=pct(len(c),len(b)),
                           sack_pct=pct(sum(r["result"].startswith("SACK") for r in a), len(a)) if i!=3 else "",
                           interception_pct=pct(sum(r["return"] for r in b),len(b)),
                           td_pct=pct(td,len(a)), conversion_pct=pct(converted,len(ordinary)), tries=len(a)-len(ordinary),
                           release_space_m=mean(r["separation"] for r in b if r["target"]>=0),
                           arrival_space_m=mean(r["nearest"] for r in c if r["nearest"]<99),
                           mean_yac_yd=mean(r["yac"] for r in c),
                           mean_release_s=mean(r["release"] for r in b))

def catches(rows):
    for i, name in enumerate(names):
        targets = [r for r in rows if r["target"] == i]
        for label, a in [("all", targets), ("<=5 yd", [r for r in targets if r["depth"]<=5]),
                         (">5 yd", [r for r in targets if r["depth"]>5])]:
            c = [r for r in a if r["event"]=="catch"]
            yield dict(name=name, depth=label, targets=len(a), catches=len(c), pct=pct(len(c), len(a)),
                       release_space_m=mean(r["separation"] for r in a), arrival_space_m=mean(r["nearest"] for r in c),
                       contested=sum(r["nearest"]<.82 for r in c),
                       misses=sum(r["type"] in ("overthrow","underthrow","out","drop") for r in a),
                       defended=sum(r["event"] not in ("catch","incomplete") for r in a),
                       yac=mean(r["yac"] for r in c), tds=sum(r["result"].startswith("TOUCHDOWN") for r in c))

def audit(rows):
    for r in rows:
        if r["event"]=="catch" and (r["carrier"]!=r["target"] or r["return"] or r.get("discard")):
            raise ValueError("Invalid receiver possession")
        if r["result"].startswith("SACK") and r["release"]>=0:
            raise ValueError("Sack after release")
        if r["release"]>=0 and r["wind"]>r["release"]:
            raise ValueError("Release before windup")
        if r.get("decided_at",-1)>=0 and 0<=r["wind"]<r["decided_at"]:
            raise ValueError("Windup before read")
    for t, team in enumerate(teams):
        a = [r for r in rows if r["team"]==t and r["play"] in "012"]
        if not any(r["result"].startswith("SACK") for r in a): print("REVIEW", team, "zero sacks")
        if not any(r["ran"] for r in a): print("REVIEW", team, "zero run decisions")
        if not any(r["event"]=="lane pick" for r in a): print("REVIEW",team,"no in-transit interceptions")
    for row in matchups(rows):
        if row["snaps"]<20:continue
        if (row["attempts"]>=20 and row["completion_pct"]>=95) or (row["sack_pct"] or 0)>=35 or row["td_pct"]>=25:
            print("REVIEW",row["team"],row["play"],row["defense"],"completion/sack/TD%",row["completion_pct"],row["sack_pct"],row["td_pct"])
    for row in catches(rows):
        if row["depth"]=="all" and row["targets"]>=20 and row["pct"]>=95:
            print("REVIEW",row["name"],"completion",row["pct"])

if __name__=="__main__":
    out = Path(sys.argv[1])
    data = rows_from(sys.argv[2:])
    audit(data)
    out.mkdir(exist_ok=True,parents=True)
    write(out/"Matchups.csv",matchups(data))
    write(out/"Receiving.csv",catches(data))
    print("Games per seed",dict(Counter(Counter({r["game"]:r["seed"] for r in data}.values()).values())))
