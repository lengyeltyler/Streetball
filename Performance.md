# Rendered performance and timing

## Release gate failed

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
