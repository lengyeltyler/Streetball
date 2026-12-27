"""Separate contact before a choice, after a run read and during a throw."""
from collections import Counter
import sys
from formations import rows_from, write, mean
from matchup_report import teams, calls, plays, names

def decisions(rows):
    for side, team in enumerate(teams):
        for i, call in enumerate(calls):
            for j in range(3):
                a = [r for r in rows if r["team"]==side and r["call"]==i and r["play"]==str(j)]
                sacks = [r for r in a if r["result"].startswith("SACK")]
                throws = [r for r in a if r["release"]>=0]
                wind = [r for r in sacks if r["wind"]>=0]
                ran = [r for r in sacks if r["wind"]<0 and r["ran"]]
                rush = Counter(names[r["tackler"]] for r in sacks if r["tackler"]>=0)
                yield dict(team=team,call=call,play=plays[j],dropbacks=len(a),sacks=len(sacks),
                           windup_sacks=len(wind),run_read_sacks=len(ran),
                           other_sacks=len(sacks)-len(wind)-len(ran),
                           time_to_sack_s=mean(r["finish"] for r in sacks),
                           first_threat_on_sack_s=mean(r["threat"] for r in sacks if r["threat"]>=0),
                           throwaways=sum(r["discard"] for r in throws),
                           returned_to_pass=sum(r["ran"] for r in throws),
                           by_defender=" | ".join(f"{n} {v}" for n,v in sorted(rush.items())))

if __name__=="__main__":
    write(sys.argv[1], decisions(rows_from(sys.argv[2:])))
