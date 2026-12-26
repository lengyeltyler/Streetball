# Streetball 8.6 development build

**Status — playable for testing. Stable release withheld.** Use the development/8.6 branch for this build. Main and v8.5.0 remain the stable release. No v8.6.0 tag, GitHub release, website deployment or licensing change.

On the Mac, open Play-Streetball.command in Streetball-8.6. A fresh checkout requires Godot 4.8 and a completed asset import. [Controls](Start-Here.md) explain the passing and defensive inputs.

## What changed

The quarterback can be tackled on the release tick, and the CPU checks whether a block is expiring before committing to a lane. Targeting the center removes him from blocking contention. Receiver hands reach for a ballistic pass. Defenders can cut a reachable throw in transit, including a manual attempt with E. A safety can stay deep when another defender is able to play the ball. Tempo changes how often a full football tick runs. Rematches clear residual pose data.

This build preserves the ten characters, original rig and art, Summer 2003 neighborhood, 70 × 35 yard field, rules and practice modes. The new regression suite covers mirrored pockets, motion clocks, snap eligibility, lateral rushes, interception windows, repeated calls and pursuit. The public smoke workflow runs a short subset. [Engineering.md](Engineering.md) describes independent review, controls and replication.

## Evidence and limitations

- The reconstructed 8.5 season matched all 500 archived game counters. It used a different, reduced simulation copy. The 8.6 season used the playable scripts. Of 1,000 development games, the last 500 on fresh seeds support the final totals. See [Balance.md](Balance.md).
- Two full scripted keyboard games finished 0–6 and 12–0. Both cameras completed 64 drive fixtures with zero tracked ball-center points outside the test rectangle in 13,922 samples each. An in-frame point can be obscured by bodies.
- The 120 synthetic comparisons matched after clearing rematch skeleton state. All 20 real-window checks matched their reference result, holder, score, gain, event and elapsed play time. [Performance.md](Performance.md) distinguishes those checks from extended benchmarking.
- The local comparison film pairs six Godot fixtures with identical input calls and seeds. It includes both teams and uses actual simulation frames at 1×, ½× and ¼×. Each side holds its final frame when a play ends sooner. Two long candidate runs reach the nine-second capture cutoff. The captures are silent. They are for reviewing interaction and cannot measure frame pacing.
- Independent code inspection identified two additional release blockers. Both were reproduced and fixed. The final reviewer confirmed the code paths and raised concerns about pressure and missing CPU scrambles. No independent human playtest or GPU trace was performed.

## Remaining release gates

1. Investigate why the blitz can pressure every dropback while allowing an almost automatic quick completion for Schoolyard. Trace decision timing and the ability to escape before altering ratings. Neither CPU quarterback attempted a scramble in the final 500 games.
2. Recheck receiver tracking and the pass lead model. Nearly all classified misses are short, the center outlet dominates Maple Street, and Cooper's opportunities fell sharply. The CPU sample did not demonstrate sideline catches.
3. Review long scores after missed tackles. The team ratio improved, but the absolute scoring gap widened. Separate actual coverage mistakes from acceleration and recovery limits with play-level film.
4. Address the extended frame-time failures and confirm memory behavior in repeated, instrumented trials. Inspect visible hand overlap and football occlusion in group tackles at close range.
5. Run a fresh independent release review and new validation after corrections. Do not start personality-driven decisions until these behaviors are understood.
