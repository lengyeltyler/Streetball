# Streetball 8.6.5 • internal release candidate

**Hold v8.6.0.** The playable candidate is on development/8.6. Main and the most recent stable tag remain at v8.5.0. The five milestones are checkpoints within the 8.6 effort. There is no stable 8.6 tag or web deployment.

## Playing the candidate

Use the Mac launcher or import Game/project.godot with Godot 4.8. The ten characters, 70 × 35 yard neighborhood field, existing game rules and Summer 2003 assets remain in place. The first asset import may take time. [Start here](Start-Here.md).

## What changed

Quarterbacks recheck the pocket, look for diagonal escape paths and can return to a throw. Protection depends on pre-snap leverage, the actual blocker and the moving threat. The defense can react to past slow releases. Centers can release after a chip, safeties can fit them, and receivers can brake before jumping. Primary contact accounts for leverage, broken grips, assisted tackles and recovery. The launcher checks imports and the final scoreboard separates offensive snaps from return possession. Render and game testing are independent.

## Release decision

| Check | Result |
|---|---|
| Mechanics | Full headless suite passed. All 120 synthetic timing comparisons matched. Both camera checks completed 64 drives each. |
| Gameplay | Four complete games through the Finder launcher, two on the corrected candidate. Desktop keyboard automation, no independent human playtest. |
| Complete-game evidence | 500 initial games plus 500 fresh revised games. Revised sample had 12,587 plays and passed the integrity checks. |
| Repeated drives | **Failed.** Quick Corner post scored on 12 of 12 local drives and quick Buttonhook on nine of 12. |
| Protection | **Review required.** Both sides were sacked on more than one fifth of pass calls. Maple Buttonhook versus Man was sacked on nearly three quarters. |
| Performance | **Failed.** Recurrent intervals above 50 ms. See [the full hardware report](Performance.md) for focus, timing windows and measurement limits. |
| Independent engineering | Claude ran baseline and post-change checks on disposable copies. It confirmed improvement on two initial strategies and identified remaining timing variants. [Review and footage](Review.md). |

## Known issues and next work

1. Quick and alternating throws can defeat the learned rush. Counter the route combination while preserving the opposite flat, safety leverage and human counterplay. Keep the 12-drive script as a release check. The separate deterministic suite must continue to pass.
2. Trace pressure at the last viable throw time. More than 96% of sacks started after a passing motion began. Revisit the interaction of planting, route confirmation and shed timing. Preserve release-tick contact priority.
3. Investigate unusually safe short outlets, limited targets for Cooper, the uneven lane-interception distribution and scoring returns. Averages and winning percentage cannot validate these mechanisms.
4. Contact tests use joint positions and capsule approximations. Bodies can obscure the ball, forearms can overlap, and foot slides and wrist transitions merit further review. Watch the local slow-motion footage at full size.
5. Repeat the rendered tests with exclusive foreground control, frame submission and compositor traces, and a longer memory test. An empty shader-cache directory cannot verify persistent reuse.
6. Obtain human keyboard playtests after the blocking issues have been corrected. Hold the personality phase until regenerated reports and independent review support a release.

[Match results](Balance.md) · [Reproduction](Engineering.md) · [Milestones](Stabilization.md) · [Changelog](CHANGELOG.md)
