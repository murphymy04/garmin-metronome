## Metronome App

A metronome for modern Garmin watches. Vibrates (and optionally sounds a tone) at a configurable BPM, with downbeat accents and a tap-tempo screen for setting the rate by feel.

<img width="530" height="539" alt="Screenshot 2025-09-03 075359" src="https://github.com/user-attachments/assets/58c39d09-c2ba-4ff2-8500-87c263af987a" />

### Features

- **BPM range** 30–250, persisted across launches.
- **Beats per bar** 1–16. The first beat of each bar is accented with a stronger pulse and a higher-pitched tone (when sound is enabled).
- **Vibration** with configurable strength (60 / 75 / 100%) and pulse length (50 / 80 / 100 ms).
- **Sound** (only on devices that support `Attention.playTone`):
  - **Click** — built-in `TONE_KEY` for normal beats, `TONE_LOUD_BEEP` on the downbeat. Most reliable across hardware.
  - **Wood** — synthesized woodblock-style click using `ToneProfile`. Frequencies are tuned into the 2–3.5 kHz band where human hearing is most sensitive.
  - **Soft** — single-segment soft tap.
  - **Off** — silent (vibration only).
- **Tap tempo** screen for setting BPM by tapping along to a beat.
- **Glance view** showing the current BPM at a glance from the watch face.
- **Battery-friendly** — the backlight is actively suppressed while the metronome is running so you don't drain the battery during long practice sessions.

### Controls

#### Main screen

| Input | Action |
| --- | --- |
| `+` / `−` on-screen buttons | Adjust BPM by the configured step size |
| `UP` / `DOWN` hardware buttons | Adjust BPM (non-touch devices) |
| Swipe up | Open Settings |
| Swipe left | Open Tap Tempo |
| `START` / `ENTER` button | Open Tap Tempo (non-touch devices) |
| Swipe right / back | Exit |

#### Tap tempo

| Input | Action |
| --- | --- |
| Tap anywhere on screen | Register a tap |
| `SELECT` / `ENTER` button | Register a tap (non-touch devices) |
| Swipe right / back | Apply the tapped BPM and return to the main view |

The tapped BPM is computed as a rolling average over the last 8 taps. If you pause for more than 2.5 seconds, the tap history resets so you can start fresh. The displayed BPM is clamped to the same 30–250 range as the rest of the app, so the number on screen always matches what will actually be applied.

#### Settings

<img width="487" height="494" alt="Screenshot 2025-09-03 075507" src="https://github.com/user-attachments/assets/ce0a256b-499f-4d0d-89de-157cd9d55bb1" />

Reachable by swiping up on the main view:

- **Beats per Bar** — 1 through 16. Set to 1 to disable downbeat accenting.
- **BPM Step Size** — how much each `+` / `−` press changes the BPM. 1 or 5.
- **Pulse Length** — vibration duration in milliseconds. 50, 80, or 100 ms.
- **Vibration Strength** — vibration motor intensity. 60%, 75%, or 100%.
- **Sound** — pick a tone preset (only shown on devices with sound support).
- **Reset Settings** — restore everything to defaults.

### Supported devices

minApiLevel 5.0.0. Built and tested against the device list in [`manifest.xml`](manifest.xml), which covers the current generation of Garmin watches across the Vivoactive, Venu, Fenix, Epix, Forerunner, Instinct, and MARQ families.

### Building

Requires the Connect IQ SDK (developed against 9.1.0).

```sh
monkeyc -o bin/garminmetronome.prg \
        -f monkey.jungle \
        -y <path-to-developer-key> \
        -d vivoactive6_sim \
        -w
```

Or build and run from VS Code with the Monkey C extension. Use a developer key generated via `monkeydo` or the SDK manager.
