# Can the 8.6.5 candidate ship?

**Hold.** Maple won 254 of 500 games with 5.484 points per game. Schoolyard won 246 with 5.524. This close result conceals coverage failures, late throwing decisions, and a repeatable short-pass exploit. There were 132 games beyond regulation.

## Samples

The two new groups are disjoint. [Before review](Evidence/BeforeReview/Teams.csv) used 4186302–4186801 and finished 13,779 plays. The [revised candidate](Teams.csv) used 7136501–7137000 and finished 12,587. The first group was already running when independent review exposed the repeat exploit. Only the second evaluates the changes to defensive alignment and pressure calls. Neither group was reused to tune the revised code.

Each group uses 500 distinct game seeds. Each side opened 250 times and played 250 games in each direction. Each four-game group advances the tempo and alternates camera. Individual plays on a drive share opponents, field position and adaptation. They are correlated. Paired experiments elsewhere in this project repeat seeds and cannot be pooled as new independent games. The [archived 8.6 comparison](Evidence/Original/Balance.md) has 125 four-game seed families. The 8.5 historical survey skipped some pose and blocking work. Call mix and play counts differ. Use these as descriptive comparisons.

## The price of a throw

Team order in each pair is Maple Street then Schoolyard. Rates use actual attempts for completions and called pass plays for sacks. A scramble still counts as a called pass. A completed throwaway counts as a passing attempt with no target.

| Measure | 8.5 | Original 8.6 | Before review | Candidate |
|---|---:|---:|---:|---:|
| Wins | 265 / 235 | 268 / 232 | 350 / 150 | 254 / 246 |
| Points per game | 8.21 / 8.15 | 8.84 / 8.43 | 7.94 / 5.17 | 5.48 / 5.52 |
| Pass calls | 5,697 / 5,153 | 5,567 / 4,061 | 5,211 / 4,799 | 4,649 / 4,536 |
| Completions, % | 64.19 / 76.54 | 76.30 / 81.60 | 72.39 / 77.17 | 67.07 / 72.55 |
| Sacks | 0 / 84 | 415 / 456 | 498 / 1,149 | 981 / 985 |
| Sacks, % | 0 / 1.63 | 7.45 / 11.23 | 9.56 / 23.94 | 21.10 / 21.72 |
| In-flight interceptions thrown | 0 / 0 | 7 / 31 | 8 / 47 | 10 / 90 |
| Long pass TD | 30 / 123 | 117 / 235 | 40 / 35 | 46 / 41 |
| Long rush TD | 3 / 90 | 19 / 121 | 92 / 97 | 72 / 79 |

Benny identified 887 viable openings, made 801 run reads and crossed the line 607 times. Aisha's counts were 722, 580 and 553. The QBs returned to throw after a run read 49 and 22 times. Two actual discards came from Benny and none from Aisha. A valid discard scenario is covered in Tests/pressure.gd. Opportunities and reads are per dropback. They are not independent decisions on every tick.

Of the 981 Maple sacks, 951 were in windup, seven followed run reads without a windup and 23 had neither event. Schoolyard had 946, zero and 39 respectively. The collision check remains ahead of release. Maple Buttonhook against Man alone took 224 sacks in 299 calls, 223 in windup, all by Cooper. Schoolyard Scissors against Press took 193 in 365, all in windup, all by Tommy. An average time to the first projected threat of 0.703 s in those 193 plays precedes the mean whistle at 1.710 s. A whistle includes the tackle. It is not a contact timestamp. Instrument the interval between commitment, the last feasible release and first physical contact before retuning the model. See [decision timing](Decisions.csv).

## What the defense concedes

| Offense | Defense | 8.6 sack % | Candidate sack % | 8.6 completion % | Candidate completion % | Threat % | First threat s | Release s |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Maple Street | Man | 19.17 | 40.67 | 83.95 | 73.59 | 88.82 | 0.841 | 1.366 |
| Maple Street | Two deep | 3.23 | 10.27 | 62.58 | 77.0 | 85.07 | 0.936 | 1.253 |
| Maple Street | Press | 8.96 | 31.11 | 83.96 | 60.11 | 83.61 | 0.763 | 1.428 |
| Maple Street | Blitz | 0.00 | 10.44 | 78.58 | 53.45 | 97.72 | 0.498 | 0.906 |
| Schoolyard | Man | 33.41 | 37.97 | 96.93 | 59.61 | 89.58 | 1.25 | 1.675 |
| Schoolyard | Two deep | 8.78 | 1.51 | 50.27 | 61.97 | 65.76 | 1.274 | 1.302 |
| Schoolyard | Press | 6.11 | 26.34 | 92.93 | 83.58 | 83.3 | 1.065 | 1.664 |
| Schoolyard | Blitz | 0.12 | 29.57 | 98.50 | 90.92 | 91.33 | 0.534 | 1.028 |

[Formations](Formations.csv) uses a projected contact within 0.65 seconds. [Team totals](Teams.csv) preserve the original unblocked two-meter proximity measure. Threat times are conditional on seeing one. Release times exclude sacks. The two measures are deliberately different. Full [offense × defense](Matchups.csv) and [situational splits](Splits.csv) include all calls, both directions, opening possession, camera, game speed, downs and distances. Conversion is a first down or TD per ordinary snap, excluding two-point attempts.

Blitz produced 501 sacks on 2,432 calls versus one on 2,139 previously. Schoolyard still targeted its back on 650 of 683 blitz throws. Scissors against Blitz completed 395 of 396 attempts but gained 2.28 yards per snap and converted just 9.74%. Buttonhook against Press completed 228 of 229, averaged 8.81 yards per snap and remains more dangerous. Man and Press punish some calls so often that a blanket conclusion about formation strength would mislead.

## Who benefits

Read [every athlete](Utilization.csv), [catch difficulty by depth](Receiving.csv) and [primary contact outcomes](Contacts.csv) together. A target or carry counts as a touch opportunity. QB throws, block initiations, tackles, assists and returns have their own columns or reports.

- Marcus secured 1,074 of 1,791 targets and generated 1,733 YAC. Sarah's 610 catches included 605 with a defender inside 0.82 m at the sample point. She produced just 57 YAC. Separation is a proxy for contest difficulty.
- Tommy caught 194 of 198, including 192 of 194 at five yards or less. His 2.62 m mean catch clearance and only ten closely defended catches explain why this is a high-percentage sample. The remaining four outcomes were defensive plays. Diego went from 1,807 of 1,831 to 175 of 214. The center remains an eligible outlet and initiated 5,950 blocks.
- Riley caught 871 of 1,445. Cooper had 20 targets, 13 catches, 12 closely defended receptions and two scores. He initiated 1,689 blocks and made 986 tackles. His passing-game role remains narrow. Kim caught 144 of 193, initiated 5,933 blocks and scored four times. She caught 70 of 71 short passes. Elijah caught 1,147 of 1,340, ran 1,331 times and supplied 4,343 YAC.
- Riley and Elijah combined for 248 of Schoolyard's 373 TDs. Aisha accounted for 119 and Benny for 76 on Maple. There are no participation quotas. TD counts include returns. Two-point conversions are separate.

## Explosive plays and physical contact

[Long touchdowns](Explosives.csv) require at least 25 yards. Scrimmage totals were 118 and 120. The close counts hide different mechanisms. Seven of Maple's 46 long receiving TDs followed a broken tackle against 33 of Schoolyard's 41. The corresponding rushing figures were 47/72 and 66/79. Seventeen long passing scores for Maple and two for Schoolyard had no unblocked defender ahead at the catch. That snapshot cannot identify intent or prove a missed assignment. Returns add 12 and 33 long punt TDs plus 17 and two long interception TDs.

Tommy broke 457 of 1,786 valid primary contacts and Elijah 585 of 3,064. Another defender or a recovered one subsequently finished 361 and 443 of those plays respectively. A break no longer guarantees an open field. A large return disparity and 90 Schoolyard lane picks thrown versus ten for Maple deserve specific review. The sample contains 115 lane swats. Of 32 ordinary incompletions, 17 were classified short, four long, nine dropped and two out. Three dives and 95 over-shoulder catches occurred. Sideline catches remain unverified in this run.
