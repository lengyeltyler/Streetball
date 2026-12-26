# Streetball 8.4 · Physical interactions

## First play

Use Godot 4.8. On defense, take an angle with WASD and tap F as you approach the carrier. Compare a square hit, an outside shoulder and a late reach. On offense try Q against a defender arriving from the side. Hold your direction through the contact. Watch for the shorter stride, the shoulder turn and the defender peeling away. The line judge uses the spot at first secured contact. A sliding fall beyond the goal line does not award a touchdown.

## Contact results

The old 1.12 m approach trigger could start the full grasp before effective reach. The defender could slow down with the arms already closing. The new approach tracks projected position and uses open hands. Only actual engagement starts the shared fall. Relative velocity, angle, player size, power and the action in progress influence the contact. Glances use a shorter impulse, escapes briefly resist the runner and misses let the defender run through. Nearby defenders clear the falling pair. Blocking checks facing, relative motion and distance before starting and breaks on separation.

Each build ran 14 prescribed approaches for 50 opposing runner/defender combinations at 60 ticks per second, 120 ticks each. The final 700 trials returned 591 wraps, 50 glances, 50 misses and 9 breaks. These are fixture counts. Separate tests forced a brush and a full escape for each pair. The slow-pursuit test failed 100 times before the closing-speed fix and zero afterward.

| Paired contact measurement | 8.3 | 8.4 |
|---|---:|---:|
| Nearer wrist within 8 cm of estimated torso surface | 10,604 / 11,141 | 10,392 / 10,392 |
| Largest measured gap | 41.76 cm | 6.00 cm |
| Largest root step | 11.53 cm | 13.67 cm |
| Largest head step | 13.38 cm | 13.74 cm |
| Largest one-tick change in runner velocity | 7.14 m/s | 7.10 m/s |
| Maximum hip overlap at 36 cm clearance | 0 | 0 |
| Largest ball socket to nearer wrist distance in grip | 23.33 cm | 23.24 cm |

The gap samples cover 15–56% of a coordinated fall. The torso model is a scaled cylinder around the hips-to-chest segment. The sample pools differ because some approaches now produce a different outcome. The measurement cannot prove finger placement, two-arm closure or mesh clearance. The velocity measurement includes the whistle when animated follow-through replaces live velocity. Hands and faces can still intersect shoulders in tight views. The second defender is support, not a second simultaneous grip.

## Football results

Two 500-game CPU samples using the same game schedule. Each seed group has four variants of opening possession and direction. Speeds rotate by group. These observations are correlated and do not predict human win rates. The accelerated 8.4 harness skips broadcast, much of the non-quarterback pose work and block arm posing. It keeps football logic and ground motion. The automation checks scoring increments, valid downs, finite ball position and bounded plays. All 500 reached a decisive final in 14,571 plays. The opening team won 220. The first four drives were insufficient in 138 games.

| Metric | Maple 8.3 | Maple 8.4 | Schoolyard 8.3 | Schoolyard 8.4 |
|---|---:|---:|---:|---:|
| Wins | 218 | 246 | 282 | 254 |
| Completion rate | 67.4% | 63.4% | 71.0% | 72.7% |
| Sacks per pass call | 4.1% | 1.4% | 1.9% | 1.4% |
| Unblocked defender within 2 m on pass calls | 40.8% | 44.7% | 12.8% | 25.7% |
| Field goals made / tried | 97 / 156 | 144 / 216 | 49 / 69 | 91 / 134 |
| Offensive touchdowns of 25+ yards | 145 | 138 | 509 | 300 |
| Net yards per scrimmage play | 5.69 | 6.00 | 8.33 | 6.24 |

Maple completed 3,166 of 4,992 and took 69 sacks on 5,061 pass calls. Schoolyard completed 3,685 of 5,072 and took 71 sacks on 5,143. Schoolyard still has a 9.3 percentage point completion advantage. Pressure remains asymmetric, and only 13 interceptions were recorded across the sample. A more even win count does not resolve these differences.

| Player | Targets in 500 | TD in 500 |
|---|---:|---:|
| Marcus Reed | 3,136 | 227 |
| Sarah Collins | 1,210 | 107 |
| Benny Brooks | 0 | 0 |
| Tommy Walsh | 425 | 283 |
| Diego Ramirez | 221 | 21 |
| Riley Parker | 2,404 | 317 |
| Cooper Mills | 1,082 | 34 |
| Aisha Bell | 0 | 0 |
| Elijah Hayes | 1,287 | 315 |
| Kim Nguyen | 299 | 12 |

The quarterbacks throw rather than receive. Touchdowns include returns. Riley went from 540 of 811 Schoolyard TDs to 317 of 678. Elijah now nearly matches him. The centers rose from 1 of 749 targets to 37 of 815 in the first 40 games. Marcus still drew 63% of Maple attempts. There are no score adjustments or target quotas.

In early 32-game probes, swapping cover assignments still left 25 long Schoolyard TDs. Disabling timed escapes in a disposable comparison cut that to three. The released game keeps timed escapes, values a planted defender more and removes a Riley-specific pursuit disadvantage. Quarterbacks consider passing lanes, arrival time, pressure and center releases. These comparisons show sensitivity to the mechanics, not an isolated estimate of each change.

In 128 additional scripted opening snaps, supplying the previous read changed the target or avoided a throw on 27 of 48 pass comparisons. With only eight conditions per call, Schoolyard's repeated Scissors averaged 23.31 yards versus 15.21 on first use, and Corner post rose from 9.99 to 18.20. Schoolyard sweeps averaged only 0.99 yards in the league. Repeated deep calls, weak sweeps and rare interceptions remain tuning priorities.

## Reproduce

Run the suite in README. From Game, run `godot --headless -s ../Tests/repeat.gd` to probe repeated calls and `godot --headless -s ../Tests/league.gd -- 0 4` for one complete group with full player updates. The latter is slower than the accelerated sample. For paired captures, pass `-- film /absolute/existing/output/folder` to contact_lab.gd in graphical mode with a fixed 60 FPS. Use a separate empty output folder per version.

The release checks covered 50 blocking pairs, 100 slow chases, 100 forced escapes, 100 boundary-first calls and both cameras across 64 plays each. Neither camera test found the ball outside the tested rectangle in 15,469 samples per camera. This cannot detect occlusion by another athlete. The largest camera step was 1.36 m. The macOS headless runs logged a system certificate lookup warning. The game is offline. Graphical tests used the local Mac launcher, simulated keyboard events and CPU play. No independent human playtest of 8.4 is claimed.

## M2 performance and known issues

The 60 FPS goal remains open. Godot 4.8 Compatibility on Apple M2, wall intervals between process callbacks after two seconds of warm-up. The exact-size test uses a fixed viewport, with the HUD scaled for that viewport. The standard Retina path can render more pixels than the requested window size. The movie is an offline edit and does not measure live FPS.

| Rendered run | Viewport | Frames | FPS | Median ms | P95 ms | P99 ms | Worst ms |
|---|---|---:|---:|---:|---:|---:|---:|
| 8.3 archived normal display | 2880 × 1620 | 30,563 | 84.90 | 11.69 | 20.40 | 26.17 | 109.90 |
| 8.4 early candidate with background activity and capture | 1920 × 1080 | 7,828 | 39.51 | 24.01 | 36.83 | 54.01 | 257.77 |
| 8.4 isolated, capture off | 1920 × 1080 | 11,409 | 57.58 | 16.66 | 26.33 | 30.25 | 195.59 |
| 8.4 normal display | 2880 × 1620 | 20,138 | 58.52 | 16.83 | 24.23 | 28.45 | 200.17 |

The ordinary display test completed two games in 346 seconds with 31 and 28 plays. The measured average fell below the archived 8.3 run. This is a regression in observed throughput. The runs were on different occasions and cannot isolate a specific code cause. In the exact 1080p repeat 25 frames exceeded 50 ms. The longest gap included 6.83 ms of measured gameplay script work. Rendering, scheduling and presentation require a separate trace. M4 performance is unverified.

## Next

Prioritize frame pacing, repeated deep routes, pressure, interceptions and shoulder clearance. Keep the existing teams and field.
