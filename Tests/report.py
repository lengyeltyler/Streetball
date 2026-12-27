"""Summarize complete league logs without silently accepting missing fixtures."""
from collections import Counter
from pathlib import Path
from statistics import mean
import argparse
import csv
import json

parser = argparse.ArgumentParser()
parser.add_argument("directory", type=Path)
parser.add_argument("logs", nargs="+", type=Path)
parser.add_argument("--count", type=int, default=500)
args = parser.parse_args()
out = args.directory
out.mkdir(exist_ok=True, parents=True)
games, rows = {}, []
for path in args.logs:
    for line in path.read_text().splitlines():
        if line.startswith(("INVALID", "SCRIPT ERROR", "FAIL")):
            raise SystemExit(line)
        if line.startswith("GAME "):
            game = json.loads(line[5:])
            assert game[0] not in games and game[1][0] != game[1][1]
            games[game[0]] = game
        if line.startswith("ROW "):
            rows.append(json.loads(line[4:]))
assert set(games) == set(range(args.count))
assert Counter(r["game"] for r in rows) == {i: g[2] for i, g in games.items()}
names = [p["name"] for p in json.loads((Path(__file__).resolve().parents[1]/"Game/Roster.json").read_text())]
teams = ["Maple Street", "Schoolyard"]
calls = ["Man", "Two deep", "Press", "Blitz"]
plays = dict(zip("0123", ["Corner post", "Scissors", "Buttonhook", "Sweep"]))
def table(name, records):
    with (out/name).open("w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=records[0], lineterminator="\n")
        writer.writeheader()
        writer.writerows(records)
def avg(values):
    values = list(values)
    return round(mean(values), 3) if values else ""
def pct(n, d):
    return round(100*n/d, 2) if d else ""
def caught(r):
    return r["event"] == "catch"
def sacked(r):
    return r["result"].startswith("SACK")
def pass_safety(r):
    return r["play"] in ("0","1","2") and r["result"].startswith("SAFETY") and r["wind"]>=0 and r["target"]<0

def long_td(r):
    return r["yards"] >= 25 and r["result"].startswith("TOUCHDOWN")
def stats(group):
    passes = [r for r in group if r["play"] in ("0","1","2")]
    throws = [r for r in passes if r["target"] >= 0 or r.get("discard")]
    pressure = [r for r in passes if r["pressure"] >= 0]
    sacks = sum(map(sacked, passes))
    catches = sum(map(caught, throws))
    return dict(snaps=len(group), dropbacks=len(passes), throws=len(throws), catches=catches,
                completion_pct=pct(catches,len(throws)), sacks=sacks, sack_pct=pct(sacks,len(passes)),
                pass_safeties=sum(map(pass_safety,passes)), pressure=len(pressure), pressure_pct=pct(len(pressure),len(passes)),
                sack_on_pressure_pct=pct(sum(map(sacked,pressure)),len(pressure)),
                pressure_s=avg(r["pressure"] for r in pressure), release_s=avg(r["release"] for r in throws),
                free_pressure=sum(r["free"] for r in pressure),
                escape=sum(r["escape"] and r["target"]<0 for r in passes),
                center_block_s=avg(r["chip"] for r in passes if r["chip"]>0),
                picks=sum(r["return"] for r in throws), lane_picks=sum(r["event"]=="lane pick" for r in throws),
                net_yd=round(sum(r["yards"] for r in group if r["play"] in plays),1),
                long_pass=sum(long_td(r) and caught(r) for r in group),
                long_run=sum(long_td(r) and not caught(r) for r in group))
splits, summary, explosive = [], [], []
for team in range(2):
    group = [r for r in rows if r["team"]==team]
    totals = stats(group)
    assert totals["throws"] == sum(g[4][team].get("attempt",0) for g in games.values())
    assert totals["catches"] == sum(g[4][team].get("complete",0) for g in games.values())
    scores = [g[1] for g in games.values()]
    summary.append(dict(team=teams[team], wins=sum(s[team]>s[1-team] for s in scores),
                        points=avg(s[team] for s in scores), **totals))
    scrim = [r for r in group if r["play"] in plays]
    for field, key in [
        ("play",lambda r:plays[r["play"]]), ("call",lambda r:calls[r["call"]]),
        ("direction",lambda r:r["dir"]), ("opener",lambda r:teams[r["first"]]),
        ("tempo",lambda r:r["speed"]), ("camera",lambda r:("close" if r["close_view"] else "wide") if "close_view" in r else "unrecorded"), ("down",lambda r:r["down"]),
        ("down and yards",lambda r:str(r["down"])+(" / <=3" if r["need"]<=3 else " / 3-7" if r["need"]<=7 else " / >7"))]:
        for value in sorted(set(map(key,scrim))):
            splits.append(dict(team=teams[team], dimension=field,value=value,
                               **stats([r for r in scrim if key(r)==value])))
    for kind in ("pass","run","punt return","pick return"):
        long = [r for r in scrim if long_td(r) and caught(r)==(kind=="pass")]
        if kind.endswith("return"):
            long=[r for r in rows if r["team"]!=team and r["return"] and
                  (r["play"]=="PUNT")==kind.startswith("punt") and
                  r["return_yd"]>=25 and r["result"].startswith("RETURN TD")]
        explosive.append(dict(team=teams[team],kind=kind,count=len(long),
                              yac=avg(r["yac"] for r in long if caught(r)),
                              broken=sum(r["broke"] for r in long),
                              beaten=sum(bool(r["misses"]) for r in long),
                              no_deep_help=sum(r["ahead"]==0 for r in long if caught(r) and "ahead" in r) if kind=="pass" and any("ahead" in r for r in long) else "",
                              scorers=" | ".join(f"{names[n]} {v}" for n,v in sorted(Counter(r["carrier"] for r in long).items()))))
players=[]
for i,name in enumerate(names):
    c=Counter()
    for game in games.values():
        c.update(game[6][i])
    t=[r for r in rows if r["target"]==i]
    assert c["targets"]==len(t) and c["rec"]==sum(map(caught,t))
    # Earlier logs counted a passer tackled during windup in his own end
    # zone as a carry. Rebuild rushing totals directly from play outcomes.
    carries=[r for r in rows if r["carrier"]==i and r["play"] in plays and
             r["target"]<0 and not r.get("discard") and not r["return"] and not sacked(r) and not pass_safety(r)]
    c["carries"]=len(carries)
    c["rushing"]=sum(r["yards"] for r in carries)
    players.append(dict(team=teams[i//5],athlete=name,throws=summary[i//5]["throws"] if i in (2,7) else 0,
                        opportunities=len(t)+c["carries"],targets=len(t),catches=c["rec"],runs=c["carries"],
                        mean_depth_yd=avg(r["depth"] for r in t),release_space_m=avg(r["separation"] for r in t),
                        contested_catches=sum(caught(r) and r.get("nearest",99.)<.82 for r in t),yac_yd=round(sum(r["yac"] for r in t),1),
                        receiving_yd=round(c["receiving"],1),rushing_yd=round(c["rushing"],1),td=c["td"],
                        blocks=c["blocks"],defensive_snaps=sum(i in r["defense"] and r["play"] in plays for r in rows),
                        tackles=c["tackles"],assists=c["assists"],interceptions=c["picks"],misses=c["misses"]))
table("Teams.csv",summary)
table("Utilization.csv",players)
table("Explosives.csv",explosive)
table("Splits.csv",splits)
print(len(games),"games",len(rows),"plays",sum(g[3]>4 for g in games.values()),"OT")
print(Counter(r["event"] for r in rows))
print(Counter(r["type"] for r in rows))
