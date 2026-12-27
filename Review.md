# Independent review and film • 8.6.5

## Evidence from Claude Desktop

These are summarized findings. Each execution used Godot 4.8 on a disposable copy. None was a review of the Mac display. The independent tests provide separate evidence. Do not pool them with the league.

1. The baseline reviewer ran 32 fresh CPU games and isolated slow progressions against man, the trapped straight scramble path and the open back against a blitz. Separate probes demonstrated Diego's scoring incentive and the effect of removing tackle breaks, and identified missing import checks. See [the milestone journal](Stabilization.md).
2. A fresh reviewer was asked to form an assessment directly from the integrated files. The reviewer passed help, pressure, plant, leverage, rematch, reads86 and abuse. Two repeated passing strategies nevertheless scored on every tested drive. The reviewer reported 48/48 each, and 22/24 each with timing variation. The old deep test produced zero releases in 32 attempts. The reviewer found identical stationary protection times on 72 non-blitz snaps and a repeated unseeded front sequence.
3. The same reviewer revisited the corrections at 3190167, 997f173 and ad7a3ef. In a separate four-seed retest, the original timings no longer produced automatic scores. The reviewer reported 25 scripts ran clean and recommended holding the release because quick and alternating throws still scored too often. Review also identified a weak pass condition. One defensive stop could previously clear the entire fixture. The repeat regression now tests multiple stops on fixed inputs, and a separate release audit checks all five strategies.

## Attempts to break the revised candidate

All drives start from the offense's 15. Following the snap, the script waits in football seconds from control of the ball to the keypress and sprints after a catch. CPU calls and previous observations carry between downs. Four seeds supply three drives each. Different scripts and seed schedules can disagree. Small differences between local and independent counts are not evidence of a platform effect.

| Offense and play | Keys | Delay | Claude TD / 12 | Local TD / 12 | Local receptions | Local snaps |
|---|---|---:|---:|---:|---:|---:|
| Maple Scissors | 4 | 0.90 | 3 | 3 | 21/21 | 56 |
| Schoolyard Buttonhook | 1 | 0.90 | 2 | 3 | 25/25 | 68 |
| Maple Buttonhook | 2 | 0.60 | 9 | 9 | 55/55 | 69 |
| Schoolyard Corner post | 1 | 0.60 | 10 | 12 | 99/119 | 133 |
| Schoolyard Buttonhook | 1 and 3 alternating | 0.90 | 9 | 6 | 33/34 | 63 |

Changing the duration between 0.77 and 1.01 seconds in Game tempo and alternating directions by seed produced 4/24 and 1/24 locally on the first two strategies. These attacks are still completion outliers. Frequent sacks contribute to the stops. [Development and rejected approaches](Evidence/DriveChallenges.csv) include the initial failures. The [reproduction guide](Engineering.md) explains the hard failure and warnings.

The quick variations occur before a release at 0.95 seconds can trigger the learned rush. Alternation also prevents consecutive observations of the same slot. Extending the blitz to every throw would expose the back and create another repetitive response. The next coverage experiment should test whether an underneath defender can see and reach a fast outside pass with a second defender staying above the route. Use the full-drive test alongside an opposite-side counter and all existing no-leakage checks.

## What the Mac playtest covers

Four games were launched with the normal Finder command and run with keyboard controls driven through the desktop UI. The computer operator observed the screen and used key sequences and visible game status to choose calls and actions. This is automated desktop play. Human reaction, first-time readability and feel are unverified. No CPU exhibition or game-state editing was used in these four games. The UI introduces timing jitter. The exact delays in the table refer only to the separate scripted harness.

| Build | Controlled side | Maple–Schoolyard | Evidence |
|---|---|---|---|
| First integration | Maple | 0–12 | Second outside pass returned for six. Four sweeps stopped on downs. |
| First integration | Schoolyard | 6–0 | Close and wide views, blocked punt, scrambling, a fourth-down stop and three breakups on the last drive. |
| Revised | Maple | 0–6 | Scissors gained a first down. A sack and change of possession followed. The repaired display counted seven Maple snaps and three Schoolyard snaps. |
| Revised | Schoolyard | 9–0 | Three Buttonhook breakups, a stop on downs, field goal and a scoring return. Five snaps per side, with the return excluded from offensive yards. |

The first games exposed the inaccurate overtime heading and snap attribution. Both final screens now show FINAL. In a tight group the ball can disappear behind a body despite the ring. A close camera helps inspect the tuck but makes the opposite sideline harder to read. These captures sample the viewport at up to 15 Hz. Decision waits at stoppages are abbreviated and final scores held for readability. They have no audio. Recording adds overhead, so the rendered benchmarks disable capture.

## Desktop media

| File in Media | Duration | Use |
|---|---:|---|
| Candidate-Gameplay.mp4 | 130 s | Both revised keyboard games |
| First-Playtest.mp4 | 138 s | Earlier integration, including the incorrect scoreboard |
| Contact-Review.mp4 | 64 s | Matched tackle and escape fixtures at normal, half and quarter speed |
| Assisted-Contact.mp4 | 52 s | Secondary contact and power escape, including opposite angles |
| Matched-Plays.mp4 | 60 s | Paired 8.6 and stabilization play sequences |

The side-by-side reels were captured at the contact checkpoint, before the later defensive adjustments. Their right panel marked candidate represents that stage of 8.6.5 development. Starts use the same scenario. The shorter side freezes at the whistle. Two longer plays reach the nine-second limit. The new full-game film is the reference for the revised controls and coverage. These are locally produced game frames. Raw logs, recordings, captures and recovery archives stay outside the public checkout.
