# SK-8 Scuba Compass — Refresher & Trainer

> **Live demo:** <https://nishantn15.github.io/scuba-comp/>
>
> Open on your phone in Chrome (Android) or Safari (iOS). Tap **Enable phone
> compass** and grant permission — the bezel and card move with the phone.

Single-file interactive HTML that mimics a Suunto SK-8 style dive compass and uses
your phone's magnetic-compass sensor. Built as an Open Water refresher / drill tool.

## Where the files live

```
/sdcard/Download/scuba-compass/
├── index.html   ← the app (HTML + CSS + JS, fully self-contained)
├── launch.sh    ← one-tap launcher (server + browser)
└── README.md    ← this file
```

## Launch (Termux, recommended)

```bash
bash /sdcard/Download/scuba-compass/launch.sh
```

That script:
1. Starts `python3 -m http.server 8000` in the folder (or reuses one if running)
2. Opens `http://127.0.0.1:8000/?v=<timestamp>` in your default browser

The trailing `?v=…` is a cache-buster — Android Chrome aggressively caches local
pages and will keep serving the old version unless you bypass cache. The launcher
adds a fresh timestamp on every run.

## Manual launch

```bash
cd /sdcard/Download/scuba-compass
python3 -m http.server 8000
# then in your browser:
#   http://127.0.0.1:8000/?v=<anything-different-each-time>
```

## "Why am I still seeing the old version?"

Chrome on Android caches HTML hard. Three ways to force fresh:
1. Use the cache-buster URL (`?v=<random>`).
2. Long-press reload in Chrome → **Reload from origin**.
3. Settings → Privacy → Clear browsing data → Cached images & files.

## file:// (no server) — only as a last resort

```bash
termux-open /sdcard/Download/scuba-compass/index.html
```

This *may* work on Android Chrome, but `file://` is **not** a secure context on
many builds, and the compass sensor APIs require secure context. If the heading
stays stuck at 0°, switch to the HTTP method.

## Granting compass access

- **iOS Safari** (13+): tap **Enable phone compass** → tap **Allow & start** in the
  dialog. iOS *requires* HTTPS or localhost; `file://` will not work.
- **Android Chrome**: no prompt. The app tries three sensor paths in order:
  1. `AbsoluteOrientationSensor` (Generic Sensor API — most reliable)
  2. `deviceorientationabsolute` event
  3. `deviceorientation` event
  If all three give no data within ~5 s, manual mode kicks in.

If the heading stays stuck at `000°`, swing the phone in a 3-D figure-8 for ~10 s
to calibrate the magnetometer (button: **Show figure-8 prompt** inside the
diagnostics panel).

## Diagnostics

Expand **Sensor diagnostics** at the bottom of the Compass tab. It shows:

- which sensor path is active (or `—` if none)
- event rate (Hz)
- API availability on this device
- the last raw sensor reading
- the last error message, if any

This is the fastest way to see *why* the compass isn't moving.

## Sensor self-test

The **Sensor self-test** button on the Compass tab walks through four checks:

1. Are we in a secure context? (HTTPS or localhost — required.)
2. Which compass APIs does the browser expose?
3. Do those APIs actually deliver events?
4. Does the heading change when you rotate the phone?

Each step shows ✓ / ✕ and an explanation when something fails, so you know
exactly which layer is broken.

## Smoothing

Slider in the Compass tab. Lower = snappier (twitchy on a noisy magnetometer).
Higher = stable but slow. Default `0.25` is a reasonable middle. For hand-held
underwater use, try `0.15`–`0.30`.

## Manual mode

Always available via **Manual mode** button. A slider simulates body rotation, so
the app remains useful on a desktop or any device without compass sensors.

## What's inside

- **Compass tab** — live SK-8 face. Drag the outer bezel ring to set a bearing.
  Live deviation readout turns green within ±5° of your set bearing.
- **Anatomy tab** — labelled diagram of bezel, twin index marks, lubber line,
  compass card, north arrow, side window.
- **Drills tab** — Set & follow, Reciprocal (auto +/− 180°), Square (4 × 90°),
  Triangle (3 × 120°). Each drill walks you through the legs with a kick-cycle
  counter and per-leg progress bars.
- **Refresher tab** — quick-reference text covering hold technique, setting
  bearings, reciprocal math, kick-counting calibration, square/triangle patterns,
  and common mistakes.

## Known limitations

- No raw accuracy/calibration readout. The DeviceOrientation API doesn't expose a
  consistent calibration signal across browsers. If readings drift, swing the phone
  in a figure-8 to recalibrate the magnetometer.
- Magnetic vs true north: the app reads magnetic heading. For chart work, apply
  your local declination by hand.
- iOS over `file://`: blocked by Safari. Use the HTTP server method.
- Bezel drag area is the outer ring of the compass face. On very small phones the
  touch band is narrow.

## Files

- `index.html` — the entire app (HTML + CSS + JS, no external dependencies).
- `README.md` — this file.
