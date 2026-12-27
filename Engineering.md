# Engineering verification • 8.6.5 candidate

The [historical investigation](Evidence/Original/Engineering.md) covers the 8.5 release race, receiving and lane-interception defects, field mirroring and personnel swaps. The [milestone journal](Stabilization.md) records how the replacement systems were isolated. Original 8.6 used commit 59e5ea1. Checkpoints d16bc86, 2e88e4e, 29e4782 and d28306f cover protection, receiving, contact and pacing respectively. The fifth checkpoint contains the integration and review corrections.

## Repeat the tests

Use a writable checkout, Godot 4.8 and Python 3. From the project root set GODOT to the engine executable. On macOS this is the binary inside Godot.app. Keep test, benchmark and recording sessions separate.

```sh
export GODOT=/absolute/path/to/godot
sh Tests/smoke.sh
sh Tests/run.sh
bash Tests/season.sh 7136501
(
 cd Game
 "$GODOT" --headless -s ../Tests/drive_pressure.gd -- 4 3 variants > ../Verification/variants.log
 "$GODOT" --headless -s ../Tests/drive_pressure.gd -- 6 4 vary > ../Verification/uneven.log
)
python3 -B Tests/drive_review.py Verification/variants.log
```

The first two commands check mechanics. Public Linux CI runs the smaller set. The measurement parser's tests reject mismatched sync, changed viewports, lost outliers and headless timing. macOS also runs a launcher test in a disposable home. The season script creates a new directory, imports assets, then runs two workers with non-overlapping 250-game ranges. It uses production physics and cues are muted. The harness steps directly through transitions after the whistle. It cannot measure display performance or human response. A test with a human team uses game input events and can still be automated.

The last command deliberately exits nonzero on this candidate. Keep this gate separate from the mechanical smoke job. It verifies snaps and scores across five full-drive strategies. A strategy scoring on every one of at least 12 scripted drives blocks release. Three quarters or more successful drives, or every pass caught in a sample of at least ten throws, trigger investigation. An individual team's win share never determines test success. The small seeded regression requires **two** defensive stops on the three specific 55000 drives per original exploit. Tendency fixtures also test forgetting and an immediate counterread. The deep script requires a real lob reaching ten yards for each side. The old 1.35-second request was commonly preempted by a sack. The revised request starts at 0.84 football seconds.

For a fresh holdout choose a recorded, unused seed range. Reusing 7136501 replicates this sample. Data integrity checks cover contiguous unique finals, scores, seeds, orientation, tempo, camera, opening order, plays, possession, decisions, hits, throws and event totals. Rows marked REVIEW flag statistical concerns, including 95% completions on at least 20 targets, 35% sacks or 25% touchdowns in cells with at least 20 snaps. Review the denominators. Read [rendered testing](Tests/BENCHMARK.md) for the independent hardware gate.

## Findings from the second review

- A return swaps offense and defense before the whistle. The old recap credited the new carrier's team with the snap and counted return yards as offensive yards. Drive 4 also selected the overtime label after regulation ended. The new row stores possession at snap, end possession and scrimmage eligibility separately. Six checks failed before correction. Both real overtime and regulation are tested.
- The nose always aligned 0.85 m from center. The initial leverages varied only for other defenders. Identical approach paths produced a single stationary sack time per offense. Eight looks per side now produce seven distinct whistle ticks each. Visible shoulder alignment affects first contact. No player rating or time bonus changed. Natural rematches advance with the game RNG state. Fixed paired seeds still replay exactly. [Protection controls](Evidence/Pocket.csv) cover 528 fixtures. Each mirrored pair shares the script. Equal attributes yielded 12 sacks in 24 dropbacks on both sides. Both quarterback and center substitutions changed outcomes. A single swap is not a model of a season.
- The previous repeated-play test reset field position after every snap and could pass a strategy scoring on every drive. In the new fixture both original strategies scored on three of three before changes. A developing throw to the same slot twice, released later than 0.95 seconds, now attracts pressure while the receiver remains marked. It uses observations recorded at release. A fast answer, different target, run or fading evidence changes that decision. A prototype without decay produced 12 sacks after two completions per side. It was rejected. A short switch or quick pass can still exploit the distinction.
- The first measured quick Corner post earned 6.5 yards per snap against man. Of 32 snaps, 31 ended in tackles and one in a touchdown. Close defenders often tackled after the catch while failing to disrupt it. Testing an inside shade and early eyes on the passer cut the local quick Corner post result to 10/12 and the quick Buttonhook to 7/12. The shorter drives still scored frequently. That experimental code is excluded. Investigate the point of contact between a defender's hand and the pass, plus help depth on quick passes. Preserve the counterexamples in [DriveChallenges](Evidence/DriveChallenges.csv).

## Architecture

Game/series.gd still orchestrates the snap, play transitions, possession, player movement, contact and release. It remains the biggest coupling risk. Rush projection belongs in rush.gd, QB choices in tactics.gd, observations in scout.gd, catch and flight challenges in reception.gd and coverage.gd, and contact decisions in engagement.gd. score.gd projects final results. viewport_capture.gd handles optional local capture. Keep the clock, intent collection, movement, contact and release order under a single owner. Extract a typed play-result record before moving more rule or scoring responsibilities. Replacing all state transitions at once would obscure which change caused a regression.
