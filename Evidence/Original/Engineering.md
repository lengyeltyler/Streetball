# Streetball 8.6 engineering review

## Reproducing the historical result

The annotated 8.5 release and main both pointed at 6f9cbba at the start of this work. Replaying the archived 8.5 statistical harness reproduced all 500 game IDs, scores, play counts, drive counts and team-counter dictionaries. This matters because the historical harness used a modified project. It skipped most non-quarterback animation and skipped a whole block-pose loop that also set the two players' velocities. The published 8.5 table is valid for that experiment. Treat comparisons with the complete 8.6 code as descriptive. The archived 8.5 test copy is private. The public 8.5 tag is the reference for actual gameplay.

## Quarterbacks

All 84 Schoolyard sacks occurred after Aisha decided to run. None started a throw. Benny never elected to scramble on 5,697 dropbacks. All 5,697 reached release. There were zero sacks during windup for either quarterback. Of Aisha's 84, 47 came on Corner post against Press, 15 on Corner post against Man and 16 on Buttonhook against Man. No blitz produced a sack. In game 2, seed 8200, third and 2.14 yards, Aisha chose the opening on Corner post against Press. Pressure arrived at 1.397 s and the tackle at 1.529 s, 0.76 yards behind the line. This event was correctly recorded as a sack under the game's rule.

The old read required fewer than 4.8 m from passer to line to gain, best target value below 3.65, elapsed above 0.91 s, low immediate pressure and a rectangular runway free of unblocked defenders. It excluded engaged defenders even when their blocks would expire before the quarterback reached them. It latched the run decision. A laterally closing defender could enter before the passer crossed. The different route values, arm speed, blocking durations and opposing players affect those conditions together. The attribution to a run decision is exact for this schedule. No single rating was established as a necessary cause.

A second, independent fault suppressed contact for both teams. A throw reaching its animation event changed the state to air before live tackles. The new order chooses actions, advances movement, checks the line, resolves live contact, then releases only if the passer still possesses a live ball. This gives contact priority on a tied tick. It does not reconstruct sub-tick order. The regression positions a square defender 42 cm from the passer less than a millisecond before release, on both teams, both orientations and every tempo. Previously all twelve cases lost contact.

The center can no longer start blocking after accepting a target. A rusher who sheds a block no longer retreats to an artificial delay point. The CPU distinguishes urgency on a confirmed target from urgency when changing reads. It rechecks lateral closure every scramble tick, projects expiring blocks and keeps reading after 2.15 s. The same simulation step now governs quarterback animation events, reach expiration, cooldowns, flight, tackles and block clocks. Each player's movement intent is collected before integrating any position.

### Personnel experiments

Each cell represents 24 opening dropbacks for one offense, three concepts, four defensive calls and both orientations. One fixed flank, full speed, identical seed per call and concept. Values are pressure events and sacks. These are paired fixtures with repeated geometry. Do not extrapolate them to full-game rates.

| Change | Maple Street | Schoolyard |
|---|---:|---:|
| Regular personnel | 24 / 2 | 18 / 4 |
| Exchange quarterbacks | 24 / 0 | 22 / 0 |
| Exchange centers | 14 / 0 | 24 / 2 |
| Exchange defensive role ratings | 24 / 10 | 20 / 0 |
| Give everyone Marcus's ratings | 22 / 18 | 22 / 10 |
| Exchange quarterback ratings | 24 / 0 | 20 / 2 |
| Exchange two rush-role ratings | 24 / 8 | 20 / 0 |

A full quarterback or center swap moves the displaced athlete to the incoming player's opposing slot because this is a ten-person game. The ratings-only tests isolate the corresponding inputs. Same ratings retain body dimensions, role slots, signature actions and authored motion. Those differences include Benny's set-feet velocity bonus, Kim's faster start, Cooper's longer blocks and Elijah's spin. They explain why equal ratings are an incomplete symmetry control. The 168 mirrored pairs agreed on pressure time, throw start, end time and result. Switching defensive or rush ratings reversed which offense allowed more sacks. A pure team flag or field orientation cannot explain the pattern. The baseline opening drill had no sacks at ordinary ratings, even on Schoolyard, illustrating why short drills missed the game-state failure.

## Receiving

In the replay, Tommy's 281 targets averaged 0.13 yards past the line with 4.79 m to the nearest unblocked defender at release. Elijah's 1,530 averaged 4.19 yards and 2.12 m. Marcus's 3,467 averaged 10.19 yards and 0.89 m. Marcus's 1,635 failures were 1,609 swats, 20 contested picks, five failed defensive catches and one clean pick. Elijah's nine failures were all lane swats. No Tommy target failed. The selection effect is large. There is no justified numerical split assigning a percentage of the anomaly to selection versus physics.

8.5 steered a receiver to an exact landing point immediately, clamped random error back onto the field and pulled the ball toward a chosen grip late in flight. A radius test alone then secured the catch. High balls had large player-index overrides. In 8.6 a receiver reads the ball after a tracking delay. The trajectory remains ballistic and a miss can leave the field. The new reception module poses the two arms with the existing length-limited IK and checks the closest wrist, reach radius, body angle and nearby coverage. A marginal grip can fail without a random drop roll. A successful catch initiates a short tuck. These are point and radius approximations. Finger closure, both feet, body occlusion and high-speed glove contact are not fully simulated.

A completion is classified by the first applicable state among diving, sideline, contested, over the shoulder, reaching and open. A miss beyond reach is classified by its longitudinal sign. That convention also classifies lateral errors. A style label does not imply a new authored animation. In particular, sideline proximity and an over-the-shoulder turn share existing catch clips. The separate sweep exchange retains its own handoff rules.

## Interceptions and defense

8.5 only tested the middle 24–78% of flight and required the ball below 1.31 m for a pick. The arc rose linearly with duration and defenders mostly ran to the destination. A synthetic flat pass at 1 m could pass the unit test even with zero real lane picks. The 8.6 arc scales with duration squared. Tracking and flight share the arc. Lane challenges sweep successive path segments after a reaction interval until 94% of flight, with orientation, height, lateral position, catching skill and actual wrist proximity checked before a return. Terminal contests are rechecked at arrival. E requests a timed in-flight catch. F requests a breakup near the destination. The first successful segment wins. Simultaneous candidates in the same segment are ranked by catch quality, angle and distance.

In the original exploit, Schoolyard called Buttonhook to Riley three times against Two deep and switched to Elijah on the fourth. At the same 0.75 s timing, the final fixture gained 8.63, 8.63, 8.24 and 5.58 yards. The fourth ended in a tackle. The 8.5 switch scored from 55 yards. Coverage now checks for a second visible route before vacating a flat, guards outside speed mismatches and preserves safety depth when underneath help can reach the ball. A pursuing defender projects a constant-velocity meeting point and limits the prediction horizon. This addresses the old distance multiplier's undershoot on lateral pursuit. Sudden reversals still defeat this approximation.

The separate abuse test uses four repeats of each of nine keyboard scripts against four calls for both teams. It resets the spot but retains the scout history. The worst sequence produced two touchdowns, Maple Street repeatedly targeting the outside against Two deep. Passing four identical scripts is a narrow guard against a guaranteed score. The test does not rule out stronger human strategies. The blitz portion of the older counter drill uses an earlier 0.45 s throw to ensure receivers are actually observed. Counting a sack as an observed target would leak intent.

## Physical contact and architecture

The tackle matrix exercised all 100 opposing runner, defender and dive combinations. The maximum measured head step was 0.1024 m and nearest-wrist gap 0.1458 m. All 100 prescribed assist contacts joined. The smallest helper head to other head distance was 0.394 m and helper head to ball socket 0.255 m. Recovery peak was 0.042 m. Those joint measurements cannot certify mesh separation. Inspection of consecutive sweep and sack frames still shows the football hidden in crowded wraps.

The series controller remains over 1,300 lines and mixes input, downs, formation, action arbitration, special abilities, interaction and camera logic. Reception geometry is separated because it is used by catches, swats and interceptions. Tracking and passing now share one flight calculation. Movement planning reuses ten intent buffers. Existing grid, kicking, coverage, scout, tactics, engagement, contact, athlete, stride and HUD boundaries remain. Further extractions should start with typed play results and a possession transition module, then isolate block ownership and camera presentation. Keep each move behavior-preserving and compare event traces before changing AI. Index-specific traits should migrate to roster capabilities under isolated tests.

## Verification

Use Godot 4.8. From the checkout root, set GODOT to the executable path. Local test outputs are ignored by Git.

```sh
sh Tests/smoke.sh
sh Tests/run.sh
cd Game
"$GODOT" --headless -s ../Tests/league.gd -- 0 500 972801 rows > ../Verification/sample.log
cd ..
python3 Tests/report.py Verification/summary Verification/sample.log
```

The recorded sample used four contiguous ranges [0,125), [125,250), [250,375), [375,500). Pass all four logs to the report command to reproduce that layout. Missing or duplicate games, tied finals, missing rows, script errors and inconsistent reception or attempt totals stop reporting. A team can have no offensive snaps when scoring returns consume both possessions. Absent counters then contribute zero.

The matrix compares every sampled root and ball position within 1 mm and checks exact ownership, state, score and result. It feeds 30, 60, 90, 120 and irregular render schedules into a fixed 60 Hz physics clock with all three paces, both orientations, both teams and both cameras. A separate real-window script rotates the camera and tempo through twenty cap tests. Frame caps are requests. See Performance.md for actual measurements.

```sh
cd Game
"$GODOT" --disable-vsync -s ../Tests/display.gd
"$GODOT" --resolution 1920x1080 -s ../Tests/rendered.gd -- normal exact 150
"$GODOT" --resolution 1920x1080 --disable-vsync -s ../Tests/rendered.gd -- uncapped exact 150
```

Run pacing tests after all simulation workers finish. The display and benchmark scripts stay out of CI. The public workflow uses read-only permissions and a standard Linux runner. It downloads the official Godot release and checks the archive against the release's SHA-512 list. Local logs and captured media remain outside the public tree.

The first independent review identified the lane height cutoff, unconditional radius check, sideline clamping and a coverage mismatch. Its speed-only sack hypothesis was incomplete. The historical replay traced all 84 to a single class of CPU decisions. A fresh review identified the snap-target collision and latched scramble. Both cases failed before correction on both teams. The final code review confirmed those fixes and flagged the pressure imbalance and scarcity of quarterback runs. The lateral-rusher test now holds the other four defenders out of the play and checks both inward and outward velocity. Independent review was code inspection. All execution and statistical claims here come from the local harness or public CI.

For a graphical timing gate, run `python3 Tests/pacing.py Verification/normal.log Verification/uncapped.log` from the root after redirecting the two benchmark outputs. The check rejects short runs, average under 60, excessive p95 or p99 and recurring stalls. It flags the preferred uncapped target separately. The original extended 8.5 log correctly triggered all four timing failures. Review the sampled memory trend separately.
