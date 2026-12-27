# Version history

## 8.6.5 · Internal stabilization candidate

- 8.6.1 separates proximity from predicted contact. The passer can roll, find a running lane, return to a read or discard legally.
- 8.6.2 tracks eligible centers, plants receivers before high catches, updates the timing for defenders and gives the second tackler an inside pursuit angle.
- 8.6.3 resolves one primary contest per hit. Grip, recovery, leverage and secondary contact have new tests.
- 8.6.4 validates rig and card imports, uses canonical runtime paths and measures frame intervals around draw callbacks. Extended timing gates remain open.
- 8.6.5 adds unique validation schedules, drive exploits, rematch checks, optional viewport recording and corrected snap and return accounting. Initial fronts now vary by shoulder. The defense can recognize repeated late throws. Faster variations still defeat it.

## 8.6 · Original development candidate

- A fixed 60 Hz football clock, shared pre-movement reads and contact priority on the release tick replace variable integration across paces.
- Quarterbacks reassess closing lanes and expiring blocks. Targeted centers remain eligible. Kick blocks sample flight at reach entry.
- Ballistic passes use posed wrist reach, visible coverage and a timed defensive E input. The football no longer steers to a selected winner.
- A rematch resets the skeletons. Pursuit uses a bounded meeting-point estimate. Two-deep coverage accounts for threats in the flat.
- Added mirrored pocket fixtures, adversarial scripts, synthetic and displayed timing checks, play-level reporting, a performance gate and public Linux smoke verification.

## 8.5 · Coverage, movement and recovery

- Each offense leaves a separate, decaying history of observed throws, depth, crossings, runs, keeps and sideline use. Coverage can lean under a repeated route. The safety checks vertical threats first. The previous play selection no longer informs defensive anticipation.
- Check a low pass along its traveled segment. Rank eligible defenders by leverage and ability. Resolve clean catches, contests, drops, swats and turnovers. Follow the new carrier through a possession change.
- Give the CPU back a short exchange window before choosing among six lanes. Account for defender motion, blocker position and boundary room. Revisit the decision during the run. Fix inconsistent alignment after changing to Sweep with arrow keys.
- Adjust launch acceleration and blends for quick passes, spins, stiff arms, catches and escapes. Buffer brief action requests. Blend get-up motion from the grounded skeleton.
- Allow one approaching, unblocked second defender to join a wrap. Share momentum, reach and recovery. Reuse the pose buffer during contact. Widen the exit path for head and ball clearance.
- Add keyboard games, pressure and tendency scenarios, swept pass and recovery checks, and all-player reporting. Count scoring receptions even when the whistle occurs on the catch tick.

## 8.4 · Physical interactions

- Separated open-handed pursuit from contact. An approaching defender plants and tracks the runner. Only a collision can start the shared fall. The initial spot remains the ruling on the field.
- Added distinct glances, resisted escapes and missed reaches. A defender who loses grip must recover. Fixed a slow chase registering as a brush before the gap closed and a lateral push pointing back into the runner.
- Retuned blocking distance, drive and disengagement. A separated pair releases. The same pair cannot repeatedly lock on a single play.
- Revised quarterback timing, pressure reads and outlet valuation. Adjusted coverage and planted tackle leverage without altering the ten athletes' base ratings. Removed a special pursuit disadvantage against Riley.
- Cached rig lookups and added frame and event measurements. Added a contact lab, chase, release, boundary and keyboard regressions.
- Preserved the 70 × 35 field, teams, controls, seven practice activities and existing art.

## 8.3 · Neighborhood field

First preserved Git baseline. Established the neighborhood dimensions after four field trials, with centered snaps, mirrored plays, center releases, returns, kicking and both gameplay cameras. Earlier versions remain in the private development archive.

## Roadmap

1. Reproduce short outside and alternating attacks on full drives, then test coverage handoffs and early swat opportunities against counters.
2. Separate viable windup time from arrival of pressure, especially Buttonhook versus Man and Scissors versus Press. Audit lane-pick concentration, punts and scoring returns.
3. Trace recurring frame stalls at the system level and repeat both rendering orders in a quiet session. Verify memory through longer rematches.
4. Retest ball visibility, independent keyboard feel and the full holdout before personality work.
