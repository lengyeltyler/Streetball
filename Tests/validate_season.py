"""Reject incomplete, duplicated or physically contradictory validation evidence."""
import collections
import sys
from formations import rows_from
from matchup_report import audit, matchups
from contact_report import report

def require(condition, message):
    if not condition:
        raise ValueError(message)

def validate(rows, first_seed, count):
    per_game = collections.defaultdict(list)
    for r in rows:
        per_game[r["game"]].append(r)
    require(set(per_game)==set(range(count)), "Missing game")
    for i, group in per_game.items():
        require({r["seed"] for r in group}=={first_seed+i}, "Wrong or reused validation seed")
        require({r["first"] for r in group}=={i%2}, "Opening order drift")
        require({r["speed"] for r in group}=={i//4%3}, "Tempo drift")
        require({r["close_view"] for r in group}=={bool(i//4%2)}, "Camera drift")
        # A pair of scoring returns can legally consume both possessions.
        if len({r["team"] for r in group})==1:
            require(all(r["team"]==i%2 for r in group) and
                    sum(r["return"] and r["result"].startswith("RETURN TD") for r in group)==2,
                    "Missing possession")
        for r in group:
            require(r["dir"] == (1 if i%4<2 else -1)*(1-2*r["team"]), "Direction drift")
            if r["event"]=="lane pick":
                require(r["return"] and r["carrier"] in r["defense"], "Lost turnover")
            if r["hit"]:
                require(r["tackler"]>=0 and r["release"]<0, "Unconfirmed passer hit")
            if r["discard"]:
                require(r["target"]<0 and r["release"]>=0 and r["event"]!="catch", "False target on discard")
            if r["play"] in "012":
                require((r["release"]>=0) == (r["target"]>=0 or r["discard"]), "Missing pass attempt")
    require(all(r["snaps"] for r in matchups(rows)), "Missing play or defense")
    require(all(r["primary_contacts"] for r in report(rows)), "Missing defender sample")
    audit(rows)
    print("Verified",len(per_game),"distinct game seeds and",len(rows),"plays")

if __name__=="__main__":
    validate(rows_from(sys.argv[3:]), int(sys.argv[1]), int(sys.argv[2]))
