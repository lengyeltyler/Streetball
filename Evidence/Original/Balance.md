# 8.6 candidate field report

## Decision

Keep this build in development. The release race, zero in-flight interceptions and the original four-play exploit are reproducibly improved. The CPU now shows a different set of predictable failures. A win split of 268–232 hides them.

The final sample contains **500 completed games, 13,389 plays and 135 overtime games**. It uses seeds 972801–972925 with four arrangements per seed, alternating opening possession, orientation and camera and rotating the three paces by group. The four games sharing a seed are correlated. Use these counts as observed outcomes, not independent trials. The test calls production Godot physics and poses every player, advances immediately after whistles and skips wall-clock presentation delays. No gameplay script was substituted.

The separate first 500 games used seeds 867401–867525 before the rematch, pursuit and dive refinements. They produced 262–238 wins, 399 and 505 sacks, and 45 in-flight picks. The final figures below exclude those games. The historical 8.5 replay used its original modified statistical harness. [Engineering review](Engineering.md) explains the difference.

## Team outcomes

| Measure | Maple 8.5 | Maple 8.6 | Schoolyard 8.5 | Schoolyard 8.6 |
|---|---:|---:|---:|---:|
| Wins | 265 | 268 | 235 | 232 |
| Points per game | 8.21 | 8.84 | 8.15 | 8.43 |
| Passing plays | 5,697 | 5,567 | 5,153 | 4,061 |
| Throws | 5,697 | 5,152 | 5,069 | 3,604 |
| Completions | 3,657 | 3,931 | 3,880 | 2,941 |
| Completion rate | 64.19% | 76.30% | 76.54% | 81.60% |
| Sacks | 0 | 415 | 84 | 456 |
| Sacks per pass play | 0% | 7.45% | 1.63% | 11.23% |
| Pressured | 32.70% | 91.56% | 30.29% | 58.68% |
| Pressure converted to sacks | 0% | 8.14% | 5.38% | 19.14% |
| First pressure, seconds | 1.366 | 1.139 | 1.374 | 1.234 |
| Release, seconds | 1.458 | 1.308 | 1.408 | 1.341 |
| Center engagement, seconds | 0.466 | 0.467 | 0.761 | 0.782 |
| Interceptions thrown | 21 | 44 | 34 | 89 |
| In-flight interceptions thrown | 0 | 7 | 0 | 31 |
| Passing TD of 25+ yards | 30 | 117 | 123 | 235 |
| Rushing TD of 25+ yards | 3 | 19 | 90 | 121 |

Pressure means an unblocked defender sampled within two meters during live pre-release possession. It measures proximity, not a certain hit. Times begin at snap reception. Means condition on the event occurring. Center engagement counts pre-release engaged frames on plays with such frames. Total recorded engagement per participating blocker on passing plays averaged 0.478 and 0.712 seconds, including later blocking. First pressure came from a defender with no earlier block recorded on 1,270 Maple and 870 Schoolyard dropbacks. These figures do not measure every unblocked route to the quarterback.

## Pocket risks

All 871 recorded sacks followed the start of a throw. Cooper recorded all 415 against Benny. Tommy recorded 455 against Aisha and Benny recorded one. The direction splits were 214 positive and 201 negative for Benny and 220 positive and 236 negative for Aisha. A separate tackle during windup in Aisha's end zone was scored as a safety in game 180. It is excluded from both the sack and rush columns. This accounts for the extra Schoolyard dropback.

The CPU never entered its scramble state in the final sample. Neither passer crossed the line as a runner. The isolated drill proves that a closing rusher can reopen reads. It cannot establish how often that decision should occur. Further work should trace which condition prevents entry and whether early pressure leaves a realistic time to escape.

Man accounted for 226 and 278 sacks, Press 138 and 69, Two deep 51 and 108, and Blitz zero and one. Blitz put a defender within two meters on every dropback yet Schoolyard completed 854 of 867 throws against it. The additional rusher removes an underneath defender, and the passer makes a quick read. The next review should pair pressure arrival with the uncovered route, throw angle and arrival time of secondary help.

## Receiving and scoring

Of 8,756 attempts, 6,872 were caught. The defense recorded 38 interceptions and 38 deflections in transit, 93 contested and two clean interceptions at arrival, 1,299 other swats and ten dropped picks. The remaining 404 incompletions were classified as 400 underthrows, one overthrow and three drops. The skew warrants a trajectory audit, especially for cross-field errors. No receiver drop quota is used.

The catch classifier recorded 3,038 open, 3,679 contested, 83 diving, 68 over-the-shoulder and four reaching catches. There were no CPU sideline classifications. The completion rates for Scissors on Maple Street (96.61%) and Corner post on Schoolyard (94.84%) deserve further investigation. There is no basis for treating the catch model as calibrated.

| Athlete | Targets | Catches | Runs | TD | Blocks | Tackles | Assists | INT |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Marcus Reed | 2,501 | 1,703 | 0 | 137 | 2,673 | 1,126 | 19 | 51 |
| Sarah Collins | 791 | 392 | 0 | 54 | 3,397 | 1,184 | 4 | 2 |
| Benny Brooks | 0 | 0 | 0 | 0 | 99 | 767 | 39 | 7 |
| Tommy Walsh | 29 | 29 | 1,768 | 142 | 769 | 457 | 0 | 23 |
| Diego Ramirez | 1,831 | 1,807 | 0 | 314 | 7,340 | 739 | 103 | 6 |
| Riley Parker | 1,923 | 1,333 | 0 | 229 | 2,021 | 1,923 | 42 | 37 |
| Cooper Mills | 28 | 21 | 0 | 2 | 1,906 | 443 | 9 | 0 |
| Aisha Bell | 0 | 0 | 0 | 2 | 96 | 660 | 36 | 6 |
| Elijah Hayes | 1,269 | 1,223 | 1,444 | 386 | 483 | 1,156 | 25 | 0 |
| Kim Nguyen | 384 | 364 | 0 | 30 | 5,523 | 1,426 | 21 | 1 |

TD includes returns. Blocks count plays with an engagement credited to the player. The linked utilization table adds throws, average depth, release separation, contested receptions, yardage, defensive scrimmage snaps and missed engagements. Opportunities there mean targets plus carries. Quarterback passing volume is listed separately. All five players defend each scrimmage snap against their team.

Tommy's 29 targets averaged 1.37 yards behind the line. His perfect completion rate persists in a small, selected set. Diego became the dominant Maple outlet with 1,807 catches on 1,831 targets and 96 long receiving touchdowns. Sarah's 392 catches and Marcus's 1,703 reflect tighter release spacing than Diego's. Cooper contributes as a blocker and the primary rusher but fell from 963 to just 28 targets. Kim remained an active center and short outlet. Riley and Elijah scored 615 of Schoolyard's 649 touchdowns including returns, up from 533 of 593. The game needs better route and pursuit decisions before adding personality-driven target preferences.

## Long gains

Schoolyard's long scoring advantage dropped from 213–33 to 356–136. The ratio narrowed from 6.45 to 2.62 while the absolute gap increased from 180 to 220. Both offenses generated more long scores. Mean YAC on long passing scores was 34.95 yards for Maple and 38.62 for Schoolyard. Three Maple and 71 Schoolyard long passing scores had no unblocked opponent ahead at reception. A recorded break occurred on 15 and 167 long passing scores and on 14 and 121 long rushing scores. The proximity and break indicators overlap. They do not prove that a particular defender missed an assignment or took a bad angle.

Long punt and interception returns are separate. Maple scored one and six, Schoolyard six and 22. In 8.5 the corresponding counts were two and one, seven and two. The data cannot reliably assign every long score to an individual coverage error.

[Teams](Teams.csv) · [Players](Utilization.csv) · [Long scores](Explosives.csv) · [Offense, defense, direction, opener, down, distance and speed](Splits.csv)

Splits exclude kicks and use the offense at the snap. Direction +1 attacks increasing field X. Distance bands are at most three, over three through seven and over seven yards. Return scores belong to the returning team in the separate long-score table. The last table's deep-help indicator only applies to completed passes. Blank rates have no denominator.
