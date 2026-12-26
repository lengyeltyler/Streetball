# Streetball 8.5 · Coverage, movement and recovery

Open Play-Streetball.command on macOS or run Game/project.godot with Godot 4.8. The [first-game guide](Start-Here.md) covers the keyboard. The original ten players, field dimensions, Summer 2003 neighborhood, practice modes and scoring rules remain in place.

## What to watch

In the local Defense-8.5.mp4 drill, Aisha repeats Buttonhook against two deep from the same spot and timing. Riley gains 8.23 yards twice. On the third throw an underneath defender breaks up the pass. On the fourth, Elijah takes the alternative route for a 55-yard score. The annotations show pre-snap tendency weight, not a success probability. The scores and downs reset between these controlled reps. Gameplay-8.5.mp4 shows a separate minute of the running game with scripted keyboard play and CPU exhibition. Transitions-8.5.mp4 compares staged 8.4 and 8.5 movement, a prescribed throw, escape and assisted tackle from two views, including half speed and quarter-speed contact. All three are silent fixed-step captures. Use [live benchmarks](Performance.md) to judge frame delivery.

## Evidence

- The keyboard harness ran the input path to two final scores, 0–12 and 12–0, including a rematch. The wide and close cameras each completed 64 drive fixtures without a reported error or a clipped ball in 15,591 sampled views. A point inside the viewport can still be obscured by a body.
- Both teams at three speeds registered movement, a quick-pass animation and a reach on the first eligible tick. Switching changed the controlled defender on input. A spin buffered during the handoff triggered on possession. Release occurred after 22, 19 and 15 simulated ticks in Relaxed, Game and Classic. The harness injects keyboard events. It cannot establish physical key-to-display latency.
- All 700 prescribed contact cases across the 50 opposing pairs passed, including 591 wraps, 50 glances, 50 misses and 9 breaks. All 100 mirrored help setups joined. The smallest helper-to-other-root gap was 0.673 m, helper-to-other-head 0.394 m and helper head to ball socket 0.255 m. The largest helper root step was 0.077 m. These are joint or root measurements. Hair, hands, clothing and the football have volume.
- Consecutive frames exposed a jump when Get Up began from a manually posed fall. Capturing that pose and blending over 175 ms reduced peak head motion during the initial recovery window from 0.199 m to 0.042 m per tick across 50 trials. The full game suite ran before this final post-whistle blend. Recovery, assistance and the complete contact matrix ran again afterward. The league skips the post-whistle animation.
- Additional checks cover snap alignment after cycling calls, hidden-call isolation for matched visible stems, fading history, pass-lane crossings between ticks, a defender outside reach, and reversed defender iteration at a catch. The paired CPU read test changed target or went without a throw on 26 of 48 comparisons.

## Exploits and independent review

Claude identified risks around hidden call information, fixed priority at the catch and a safety overcommitting to a favored receiver. The defense now uses decaying observations and protects vertical depth. A separate reviewer identified premature lane checks, inconsistent Sweep alignment, contact overlap and the scoring-catch counting error. We corrected those paths and added tests. A trial with aggressive underneath positioning conceded seven first-target breakaways in the 128-snap fixture and was discarded.

The final 128 scripted reps cover two teams, four offensive calls and four defensive looks. Three throws to the first option followed by a switch left Buttonhook at 22/24 first-option catches and 7.44 yards per call, versus 23/24 and 7.85 before the final coverage changes. Two long scores came on the switched read. The fixture reuses seeds, so these are reproducible examples, not independent win probabilities.

Claude also proposed an outside-outside-center-back sequence. In a separate 192-snap diagnostic across both flanks and three release times, Schoolyard completed all 48 initial outside throws. The 24 center calls produced 12 sacks and 12 breakups. Elijah scored twice on the fourth read, both against two deep at 0.75 seconds. Maple completed 30 of its 48 outside throws and scored no long fourth-read touchdowns. This diagnostic produced 50 failed history assertions because it reused the three-straight-throws expectation despite changing targets or taking sacks. Those failures were retained. Recomputing expected shade from each actual pass or sack matched all 192 recorded values. Do not treat this diagnostic as a passing regression suite.

## Known limitations

- Short outside throws remain reliable. Changing targets can expose a big play. The [500-game report](Balance.md) and [player totals](Utilization.csv) show substantial differences in protection, explosive plays and touches. The CPU quarterbacks seldom run. Human exploitability remains an open question.
- Assistance is decided at initial impact. A second arrival adds force to the fall but cannot rewrite the whistle spot or turn an already escaped tackle into a stop. Crowded plays can hide the ball, overlap markers and obscure limb contact. A full surface collision solver is outside this build.
- Only the selected transitions and camera sequences received frame inspection. Unscripted full human games, all device input paths, M4 profiling and commercial readiness remain unverified. The sandboxed headless engine logged a macOS system-certificate lookup error at startup. Local games and tests continued. Graphical runs used the native launcher.
- No website deployment, licensing change or new assets from outside the project.
