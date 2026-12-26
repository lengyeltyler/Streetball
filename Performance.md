# Performance investigation · Apple M2

## Conclusion

The final back-to-back run (4) measured 60.77, 59.97 and 61.01 FPS at 1080p in version order. Retina in reverse order measured 60.63 for 8.5, 60.73 for 8.4 and 63.72 for 8.3. The difference is small compared with the same 8.4 binary moving from a 124.18 FPS two-run average at 1080p to 60.59 later with VSync still reported off. The early Retina averages of 124.08 and 107.65 suggest a possible build-dependent cost at higher pixel count. The size of the original regression did not reproduce consistently. Background file synchronization was visible between tests. Its contribution, display scheduling and thermal effects remain unquantified.

The normal 150-second 1080p test of 8.5 averaged **56.63 FPS**, p95 **25.39 ms**, p99 **30.50 ms**. Three live frames and one pre-snap frame exceeded 50 ms. Static memory rose 1.09 MiB. Sustained 60, 90 uncapped, p95 at 16.67, p99 at 25 and stall-free operation remain unmet or unproven. The final matched trial improved the tail but does not override that longer result.

## Rendered tests

Godot 4.8 Compatibility, OpenGL 4.1 Metal. Each run launched a separate process in a 1920 × 1080 window. Exact uses a fixed 1920 × 1080 viewport. Retina uses the measured 2880 × 1620 render target. All games start from Schoolyard possession with game tempo, wide camera, CPU exhibition, RNG seed 2003 and paired seed 8200. No rendering effects were disabled. The first six seconds are warmup. Short trials measure 22 wall-clock seconds each. The long trial measures 150 seconds. These are process-frame intervals, not measurements of physical display refresh or button latency.

A is the 8.3 tag, B the 8.4 tag and C the 8.5 playable project. Runs 1 and 2 form the paired average. B3 checks drift in the later session. Run 4 measures A, B and C in sequence at 1080p followed by C, B and A at Retina. The sync and long trials use the normal project setting. VSync 0 means disabled. The frame limiter was zero. Timings are milliseconds. Draws are median draws per frame. Memory is the change in Godot static memory in MiB. Plays reports the ending recap length.

| Run | VSync | Frames | FPS | Median | p95 | p99 | Worst | >50 ms | Draws | Memory | Plays |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| A-exact-1 | 0 | 2609 | 118.55 | 8.63 | 14.34 | 16.59 | 103.86 | 1 | 113 | +0.38 | 2 |
| A-exact-2 | 0 | 2445 | 111.11 | 9.37 | 14.72 | 16.96 | 21.34 | 0 | 113 | +0.38 | 2 |
| A-exact-4 | 0 | 1337 | 60.77 | 16.64 | 20.79 | 27.16 | 42.53 | 0 | 113 | +0.29 | 2 |
| A-retina-1 | 0 | 2754 | 125.13 | 7.95 | 13.65 | 16.04 | 20.94 | 0 | 115 | +0.51 | 2 |
| A-retina-2 | 0 | 2707 | 123.04 | 8.30 | 13.53 | 15.49 | 26.97 | 0 | 115 | +0.51 | 2 |
| A-retina-4 | 0 | 1402 | 63.72 | 16.44 | 19.25 | 24.43 | 126.24 | 3 | 115 | +0.41 | 2 |
| B-exact-1 | 0 | 2792 | 126.91 | 8.03 | 13.54 | 15.67 | 18.55 | 0 | 117 | +0.25 | 5 |
| B-exact-2 | 0 | 2672 | 121.45 | 8.32 | 13.61 | 16.05 | 34.60 | 0 | 117 | +0.25 | 5 |
| B-exact-3 | 0 | 1334 | 60.59 | 16.77 | 19.23 | 22.58 | 31.03 | 0 | 117 | +0.16 | 5 |
| B-exact-4 | 0 | 1320 | 59.97 | 16.67 | 19.94 | 27.77 | 163.55 | 2 | 117 | +0.16 | 5 |
| B-exact-sync | 1 | 1263 | 57.35 | 16.85 | 25.06 | 28.49 | 78.83 | 1 | 117 | +0.16 | 5 |
| B-retina-1 | 0 | 2421 | 110.03 | 9.06 | 14.86 | 16.98 | 54.53 | 1 | 118 | +0.25 | 5 |
| B-retina-2 | 0 | 2316 | 105.27 | 9.77 | 15.91 | 17.65 | 45.77 | 0 | 119 | +0.20 | 5 |
| B-retina-3 | 0 | 1323 | 60.10 | 16.84 | 19.55 | 24.75 | 46.60 | 0 | 119 | +0.16 | 5 |
| B-retina-4 | 0 | 1336 | 60.73 | 16.72 | 19.29 | 22.11 | 26.12 | 0 | 118 | +0.16 | 5 |
| B-retina-sync | 1 | 1260 | 57.27 | 16.96 | 25.57 | 28.52 | 34.24 | 0 | 119 | +0.16 | 5 |
| C-exact-1 | 0 | 1360 | 61.77 | 16.58 | 19.43 | 24.25 | 35.29 | 0 | 118 | +0.15 | 4 |
| C-exact-2 | 0 | 1294 | 58.82 | 16.89 | 20.31 | 27.55 | 43.72 | 0 | 118 | +0.15 | 4 |
| C-exact-4 | 0 | 1343 | 61.01 | 16.66 | 18.98 | 23.00 | 40.37 | 0 | 118 | +0.15 | 4 |
| C-exact-long | 1 | 8494 | 56.63 | 17.04 | 25.39 | 30.50 | 88.07 | 4 | 118 | +1.09 | 26 |
| C-exact-sync | 1 | 1259 | 57.20 | 16.92 | 25.35 | 28.44 | 33.25 | 0 | 117 | +0.15 | 4 |
| C-retina-1 | 0 | 1261 | 57.28 | 16.95 | 25.20 | 40.61 | 72.93 | 2 | 119 | +0.16 | 4 |
| C-retina-2 | 0 | 1299 | 59.02 | 16.94 | 20.22 | 25.76 | 38.99 | 0 | 119 | +0.15 | 4 |
| C-retina-4 | 0 | 1334 | 60.63 | 16.77 | 18.95 | 21.95 | 35.50 | 0 | 119 | +0.15 | 4 |
| C-retina-sync | 1 | 1259 | 57.22 | 16.76 | 26.74 | 29.43 | 35.32 | 0 | 119 | +0.15 | 4 |

The two early builds ran in alternating order. The 8.5 runs bracketed additional 8.4 checks after tuning. Major capture, encoding and simulation jobs were kept out of the final measurements. One early Retina 8.4 trial may have overlapped a headless job near its end. OS services, power, thermal state and external application activity were not locked. Identical inputs and seeds produced different play lengths and contact frequency across versions. The original 84.9, 58.5 and 57.6 FPS reports are historical observations, not interchangeable with this experiment.

## Where time went

The instrumented development build averaged 1.46 ms for the scripted physics callback over 8,600 headless ticks. Timers include instrumentation and scheduling noise under concurrent load. They are nested and must not be summed. A later isolated contact drill used the same starting poses with and without the helper.

| Timed path | Mean time per invocation |
|---|---:|
| Actor motion including posing | 143 µs |
| Clip advancement | 25 µs |
| Stride and leg adjustment | 37 µs |
| Posture | 20 µs |
| Defensive decision per actor | 12 µs |
| Offensive decision per actor | 8 µs |
| Lane assignments | 13 µs |
| Collision pass with blocks | 183 µs |
| Collision pass without blocks | 72 µs |
| Reach overlay without an active reach or struggle | 5 µs |
| Active overlay | 33 µs |
| Camera | 15 µs |
| Sound update | 4 µs |

Each arm solution runs on participating players. The helper is selected once at impact and reuses a pose array. In 100 mirrored approaches with 4,604 active steps per condition, median paired contact took 0.244 ms and assisted contact 0.439 ms. The respective p95 values were 0.762 and 1.161 ms. The median difference is about 0.195 ms during an assisted fall. Neither this result nor the idle overlay cost supports attributing a persistent 26 FPS loss to tackling alone.

Render submissions include scenery, HUD and shadows. The timer does not isolate GPU passes, shader compilation, driver queues, HUD rendering or display composition. No M4 results were inferred. Static memory endpoints cannot establish an absence of leaks. A longer instrumented GPU trace is the next step if stalls persist.
