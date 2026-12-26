# Godot 4.8 pacing investigation

## Repeat the measurement

Use a local Mac with Godot 4.8 in Downloads or Applications. Finish import and CPU simulation workers first. Keep the window active and unobstructed. Record unrelated activity, display settings, power state and any thermal warnings. Double-click `Tests/Bench-Streetball.command` in Finder. Each invocation creates a new canonical `Verification/pacing.*/Runtime` home and leaves existing user data intact. A first import, if necessary, is separate. A cold run here means a fresh Godot user directory with already imported project data. It says nothing about the OS file cache, driver cache or hardware temperature.

On macOS the benchmark wraps each timed process in `caffeinate -di` to prevent automatic idle sleep until that process exits. Progress lines every 30 seconds allow an interrupted run to be identified.

The full sequence uses seed 8200, Schoolyard opening, game speed and wide camera. Each row has a separate process and six additional seconds of startup sampling. The launcher records the device, sync mode, FPS cap, actual view size, thermal warnings if available and .cache counts and bytes before and after each process.

| Log | Seconds | Workload |
|---|---:|---|
| normal | 215 | Default sync, exact 1920 × 1080, fresh runtime. |
| warm | 20 | Matched repeat of the opening with the same runtime. Compare startup and first_20s only. |
| uncapped | 215 | VSync disabled, exact 1920 × 1080, same runtime. |
| dummy | 25 | Uncapped with Dummy audio. Game audio logic still runs. |
| retina | 25 | Uncapped maximized window with project scaling. Report the observed viewport and scale. |
| native | 25 | Uncapped, fixed offscreen viewport at display dimensions, shown in a maximized window. |
| camera | 25 | Uncapped 1080p. Prescribed fourth-down situations alternate long throws and two-defender tackles. The camera toggles every three seconds. Each completed ending invokes the normal rematch reset. |

Only normal and uncapped qualify for the extended timing gate. Treat the short diagnostics as clues. The fourth-down drills are partial games, and their first frame includes fixture setup. Count complete games only in the ordinary workloads. Demand actual samples before claiming coverage. If neither 215-second gate reaches the end of a game, repeat with a longer duration through the existing rendered.gd interface.

For a reverse-order replicate, run `Tests/Bench-Streetball.command reverse` in Terminal. The other modes are `preflight`, `smoke`, `gates` and `diagnostics`. Run `python3 Tests/pace_review.py Verification/pacing.XXXXXXXX` for the complete report. A failed gate returns nonzero and preserves logs. No headless frame-rate sample qualifies.

## Why the cache warning appeared

The old verification launcher supplied HOME with literal parent-directory segments. Godot's macOS platform joins HOME to Library/Application Support. Its Unix directory access simplifies relative paths and checks that the result stays beneath the root. An unsimplified root can disagree with the resolved path. The GLES3 startup then attempts to enter shader_cache and falls back to creating it.

On the same Godot 4.8 installation and same precreated directory, passing a literal parent segment reproduced entry error 31 and creation error 20. With a physical absolute HOME, the directory opened, a test file round-tripped and removal succeeded. Precreating the directory alone did not solve it. The ordinary launcher already resolved its root in typical use. This isolated the path failure in the old benchmark. It does not show that a particular stall involved shader compilation.

With an imported project on macOS, run the following from Game. The second invocation is the expected-failure control.

```zsh
engine="$HOME/Downloads/Godot.app/Contents/MacOS/Godot"
mkdir -p ../Verification
scratch="$(mktemp -d "$(cd -P ../Verification && pwd -P)/cache-check.XXXXXXXX")"
mkdir -p "$scratch/Runtime" "$scratch/child"
HOME="$scratch/Runtime" "$engine" --headless -s ../Tests/cache_probe.gd
HOME="$scratch/child/../Runtime" "$engine" --headless -s ../Tests/cache_probe.gd
```

Godot's GL backend can skip binary cache reads or writes when the driver lacks the necessary program-binary entry point. Empty directories are insufficient evidence of persistence. Files surviving to the next run establish persistence, while a cache hit requires further evidence. Sources in Godot 4.8-stable include [macOS paths](https://github.com/godotengine/godot/blob/4.8-stable/platform/macos/os_macos.mm#L424-L434), [Unix root checking](https://github.com/godotengine/godot/blob/4.8-stable/drivers/unix/dir_access_unix.cpp#L343-L383), [GLES3 cache initialization](https://github.com/godotengine/godot/blob/4.8-stable/drivers/gles3/rasterizer_gles3.cpp#L337-L359) and [program-binary support](https://github.com/godotengine/godot/blob/4.8-stable/drivers/gles3/shader_gles3.cpp#L560-L662).

## Read the evidence

WINDOWS gives sample count, median, p95, p99 and maximum in milliseconds. Each OUTLIER retains the exact start and end state, focus changes, tick count and measured segments. All measured intervals above 50 ms count, regardless of attribution. Startup outliers remain separately visible. The three segments bracket Godot callbacks.

- Process to pre-draw includes script, scene and frame preparation.
- Pre-draw to post-draw spans the rendering server's draw signals.
- Post-draw to process includes engine waits, scheduling and the next physics work.

A value of −1 indicates no ordered draw pair inside that interval. The game callback, last sampled HUD command generation and sound cue work can overlap the above segments. Never add them together. These timestamps alone cannot isolate GPU occupancy, display presentation, audio mixing, background process interruptions or a shader compilation. Use a separate Instruments trace where available and label the measurement overhead.

MEMORY lists elapsed milliseconds, Godot static bytes, object count, resource count and reported video bytes every five seconds. Zero video bytes may mean unavailable. The recorder itself retains per-frame samples until the run ends. Compare object and resource trends over repeated games before inferring leaks or declaring stable memory. Process intervals measure engine pacing and do not measure physical display refresh.
