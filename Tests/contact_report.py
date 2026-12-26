"""Count actual resolved primary contacts, including multiple contacts on one play."""
import sys
from formations import rows_from, mean, pct, write
from matchup_report import names

def report(rows):
    events = []
    for r in rows:
        contacts = r["contacts"]
        if sum(int(e[2]) for e in contacts)>1:
            raise ValueError("Multiple successful ability breaks on a snap")
        if bool(any(e[2] for e in contacts)) != r["broke"]:
            raise ValueError("Break tally disagrees with event")
        for runner, defender, broke, ahead, time in contacts:
            if runner//5 == defender//5:
                raise ValueError("Same-team tackle")
            events.append((runner, defender, broke, ahead, time, r))
    for i, name in enumerate(names):
        runner = [e for e in events if e[0]==i]
        defense = [e for e in events if e[1]==i]
        breaks = [e for e in runner if e[2]]
        stops = [e for e in breaks if e[-1]["tackler"]>=0]
        yield dict(athlete=name, contacts_as_runner=len(runner), breaks=len(breaks),
                   break_pct=pct(len(breaks),len(runner)), no_help_at_break=sum(e[3]==0 for e in breaks),
                   tackled_after_break=len(stops),mean_s_until_stop=mean(e[-1]["finish"]-e[4] for e in stops),
                   long_td_after_break=sum(e[-1]["result"].startswith("TOUCHDOWN") and e[-1]["yards"]>=25 for e in breaks),
                   primary_contacts=len(defense), beaten=sum(e[2] for e in defense),
                   helpers=sum(r["helper"]==i for r in rows))

if __name__=="__main__":
    write(sys.argv[1],report(rows_from(sys.argv[2:])))
