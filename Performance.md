# Final rendered trials • 8.6.5

**Release blocked.** Both 215-second trials used the revised gameplay, normal speed, wide camera, real audio and a fixed 1920 × 1080 viewport. The fresh runtime ran uncapped first, then normal VSync. Each process discarded six seconds of startup for the timing gate. No league workers, gameplay recording or headless test jobs ran during these measurements. Window focus varied. Record all intervals because the display was not controlled exclusively.

| Profile | Frames | FPS | p95 ms | p99 ms | Peak ms | >50 ms | Static Δ MiB | Complete games |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| uncapped | 10058 | 46.78 | 31.915 | 37.895 | 664.542 | 42 | 3.404 | 2 |
| normal | 13938 | 64.83 | 25.52 | 27.501 | 265.773 | 14 | 2.781 | 2 |

- Uncapped logged 0 stalls with focus and 42 without. In 38 the longest interval spanned pre-draw to post-draw. The worst interval went from dead to set with 368.88 ms between draw signals, 295.47 ms from post-draw to process, 90.52 ms of football callbacks across 8 ticks, and 0.00 ms in sound cues. These costs overlap.
- Normal logged 14 stalls with focus and 0 without. In 14 the longest interval spanned pre-draw to post-draw. The worst interval went from live to dead with 254.45 ms between draw signals, 11.26 ms from post-draw to process, 7.77 ms of football callbacks across 8 ticks, and 0.08 ms in sound cues. These costs overlap.

[Device and startup results](Evidence/RCRendering.csv) · [Per-game and event windows](Evidence/RCWindows.csv) · [Outliers including startup](Evidence/RCStalls.csv)

The uncapped peak occurred without focus 8.48 seconds after sampling began, during a transition from the whistle to the next formation. Eight physics updates ran in that interval. Catch-up work can be a consequence as well as a contributor. No engine shader-directory warning returned. There is no proof of persistent binary cache hits or a causal GPU trace. The earlier checkpoint and these runs differ in gameplay, host conditions and order. Do not infer a speedup or regression caused by a single code change from the difference alone.

## Earlier checkpoint • 8.6.4


**Hold the release.** Both extended trials failed. No resolution, animation quality or speed reductions were made. See [reproduction instructions](Tests/BENCHMARK.md), [all profiles](Evidence/Rendering.csv), [event windows](Evidence/Windows.csv) and [every interval over 50 ms](Evidence/Stalls.csv), including startup.

| Profile | Viewport | Seconds | Mean FPS | p95 ms | p99 ms | Worst ms | >50 ms | First draw ms | Δ static MiB |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| normal | (1920.0, 1080.0) | 215 | 57.44 | 27.984 | 39.128 | 211.732 | 64 | 7970.07 | 2.847 |
| warm | (1920.0, 1080.0) | 20 | 50.43 | 33.228 | 49.4 | 169.031 | 10 | 5569.07 | 0.595 |
| uncapped | (1920.0, 1080.0) | 215 | 64.01 | 24.295 | 30.959 | 241.886 | 16 | 4647.95 | 2.794 |
| dummy | (1920.0, 1080.0) | 25 | 62.4 | 27.191 | 39.623 | 201.653 | 11 | 4737.77 | 0.622 |
| retina | (6227.0, 3503.0) | 25 | 54.56 | 29.145 | 35.481 | 52.557 | 1 | 4740.47 | 1.727 |
| camera | (1920.0, 1080.0) | 25 | 57.49 | 28.293 | 36.596 | 97.846 | 6 | 4210.89 | 0.137 |
| native | (2880.0, 1800.0) | 25 | 52.29 | 32.581 | 48.726 | 173.718 | 13 | 6490.75 | 0.622 |

Apple M2, 60 Hz 2880 × 1800 display at 2×, macOS 27.3, Godot 4.8 Compatibility, OpenGL over Metal. Six seconds of in-engine warmup precede each measured window. First draw includes launch. The maximized 2880 × 1588 window reported a 6227 × 3503 texture under project scaling. This is a texture-size report and cannot establish the number of shaded pixels. The separate native run in a fresh runtime fixed the viewport at the 2880 × 1800 display size and used a maximized window. The camera drill completed 12 prescribed endings including warmup. Its assisted-contact and camera-switch windows peaked at 44.72 ms each, while the deep-pass window peaked at 97.85 ms. Only normal and uncapped are full tests. Each finished seed 8200 in 20 plays, rematched to 8201 and logged 15 further plays. The first attempt stopped without a result. Its cause is unknown. The repeat prevented idle sleep for each process and recorded progress every 30 seconds.

## What the samples establish

- All 80 measured stalls in the two gates occurred with focus and without a focus or resize event on the sampled interval. Draw signals bracketed the largest segment on 62/64 default and 11/16 uncapped stalls. The worst default interval included 197.24 ms there. The worst uncapped interval included 198.13 ms between post-draw and the next process callback. Respective football costs were 7.54 and 4.40 ms. Football callbacks peaked elsewhere at 21.64 and 43.30 ms. Neither subsystem is exonerated.
- The full runs used CoreAudio and 118 median draws. The short Dummy, camera, warm repeat and maximized tests vary context and time. A faster repeat startup does not demonstrate persistent shader hits. Canonical paths fixed the reproducible creation failure. Preflight write, read and removal succeeded. No persistent .cache binaries appeared. The launcher now validates all card and rig import records. Automated checks cover stale and missing data.
- Resource counts stayed at 81 in the two gates. Object counts rose by 61 and 62 from startup. Static allocations include retained frame samples. This is inadequate for declaring stable long-session memory. No thermal warning was reported. AC power and load averages of 35.05, 37.01 and 36.83 were observed during the following diagnostic. This raises a system load concern. It cannot assign a particular interval to another process. No league workers or recording ran during these timings. Instruments was unavailable in the installed command line tools.
- Repeat on a quiet machine, with a reversed order, a system trace and longer repeated games. The previous 150-second results were recorded in another session. Differences in workload, host load, test duration and instrumentation preclude attributing the full change to game code. Keep all failures. Remeasure the exact prospective release with recording off after any change.

## Earlier evidence • original 8.6


### Original release gate failed

Both extended runs exceeded the average target. The uncapped run also met both frame-time percentiles. Repeated frames above 50 ms prevent a pass. Default synchronization missed both percentile targets as well.

| 1080p run | Frames | FPS | Median ms | p95 ms | p99 ms | Peak ms | >50 ms | Static memory change |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 8.5 default, archived | 8,494 | 56.63 | 17.04 | 25.39 | 30.50 | 88.07 | 4 | +1.09 MiB |
| 8.6 default | 12,307 | 82.05 | 11.83 | 20.83 | 27.31 | 155.01 | 20 | +2.22 MiB |
| 8.6 uncapped | 18,519 | 123.46 | 7.61 | 14.13 | 16.27 | 130.31 | 8 | +3.05 MiB |

Apple M2, Godot 4.8 Compatibility, OpenGL 4.1 Metal, fixed 1920 × 1080 viewport and window. Two fresh processes ran sequentially, normal VSync 1 then disabled VSync 0. Neither used an engine FPS limiter. Six seconds of warmup preceded 150 measured seconds per run. The simulation and regression workers had finished. Both started from seed 8200 with Schoolyard opening, Game speed and wide camera, ended on 26 recap entries and measured 118 median draw calls. The archived comparison is from another session. It does not isolate the contribution of a code change. Process intervals are not physical refresh or input latency.

## Where time went

Default synchronization had eight long frames in live play, five after a whistle, five before the snap, one during a pass and one during the snap. Uncapped had five live and three after a whistle. On the worst default frame, the measured football callback consumed 6.99 ms and the most recently sampled HUD draw took 0.21 ms. The worst uncapped interval recorded 4.80 ms and 0.57 ms respectively. The callback includes player decisions, skeleton advancement, inverse kinematics, interaction and presentation setup. Its per-render-interval p99 was 1.23 ms default and 1.10 ms uncapped. At high rendering rates some intervals had no physics callback.

The timing gap rules out attributing the entire stall to that measured callback. It does not distinguish render submission, driver waits, compositor scheduling, first-use resources or an unrelated process. Both processes reported that a persistent shader cache could not be created. These runs cannot establish a shader compilation cause. Thermal and power status were unavailable. GPU occupancy, allocation traces and window-server timing were not captured. The sampled static memory plateaus and then rises again. It is neither proof of a leak nor verification of stable long-session memory.

The implementation reuses ten movement-intent buffers, separates simulation stepping from presentation cadence and short-circuits reach work using geometric checks. No lower-resolution assets, reduced roster or disabled skeletal poses were used. Do not infer that these changes caused the average improvement. The next test should separate cold and warm shader use, record platform rendering and presentation events around the long frames and repeat with reversed launch order. Keep the default setting until the stalls are understood.

## Correctness at different rendering rates

The real-window comparison requested 30, 60, 90, 120 and unlimited frames per second and measured 28.23, 59.99, 87.12, 117.46 and 128.64 over four short scenarios per cap. Those checks ran under concurrent simulation load. Their purpose was result equivalence. All 20 matched the reference outcome, score, possession, elapsed football time and gain. The separate 120-case synthetic matrix covered the complete combination of both camera views, both orientations, both offenses, three speeds and five clock schedules for one offensive and defensive pairing. The maximum sampled position difference was zero after resetting unkeyed joints on rematch. No claim of determinism across all possible plays or platforms follows.

See [Engineering.md](Engineering.md) for the scripts and the hardware gate. The 8.5 report remains available in the v8.5.0 tag.
