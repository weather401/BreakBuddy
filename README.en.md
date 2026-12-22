# BreakBuddy · 摸鱼搭子

**You keep an eye on the deadline. Your buddy keeps an eye on the sunset.**

A pixel-art companion that lives in the corner of your Mac or Windows desktop. Open your editor and your buddy pulls up a chair. Switch back to the desktop and they might wander over to the window. Looks like the other coworker has the late shift.

[macOS preview](https://github.com/weather401/another-day-of-the-grind/releases/download/v0.9.61-breakbuddy.1/BreakBuddy-0.9.61-macOS.zip) · [Windows x64 test build](https://github.com/weather401/another-day-of-the-grind/releases/download/v0.9.61-breakbuddy.1/BreakBuddy-0.9.61-Windows-x64.zip) · [Release notes & checksums](https://github.com/weather401/another-day-of-the-grind/releases/tag/v0.9.61-breakbuddy.1) · [简体中文](README.md) · [Build from source](docs/development.md) · [Report an issue](https://github.com/weather401/another-day-of-the-grind/issues)

![Sunset spills across the office floor as one coworker looks out the window and the other keeps coding](docs/screenshots/breakbuddy/break.webp)

> **0.9.61 Preview 1** · The Mac build is signed but lacks Apple notarization, so macOS may block it. The Windows build is unsigned and has yet to be tested on Windows hardware. Prefer the [stable Mac release](https://github.com/weather401/another-day-of-the-grind/releases/tag/v0.9.61)? Look for Another Day of the Grind. The scenes here show the preview. The repository still contains the earlier source.

## Meet your new coworker

- **macOS 13+ (Apple silicon or Intel)** Quit the old app, unzip, and drag **BreakBuddy.app** to Applications.
- **Windows 11 x64** Extract the whole archive to a permanent folder and open **BreakBuddy.exe**. Keep the PCK and DLL in the same folder.

Choose a room and character on the welcome screen. Right-click the scene or click the paw in the Mac menu bar or Windows system tray for settings. Hover over the center of the top or bottom edge for quick controls.

## Cloudview Office · A meeting that ends in 30 seconds

![Two desks face a sunny skyline, with a coffee machine and a green sofa on the left](docs/screenshots/breakbuddy/office.webp)

Two desks, one panoramic window. Your chosen character follows the app in front. The other coworker keeps their own schedule, working, getting water, or taking in the view. If your buddy mistakes your favorite app for something else, assign it a custom activity.

While following apps, pick the **30-second break** from the activity menu. Your buddy heads to the window, then picks up with whichever app is in front when the break ends. Just enough time for a stretch.

## Cozy Room · Pets welcome, rent included

![A girl draws at her desk while snow falls outside, with an orange cat by the bed and a dog by the armchair](docs/screenshots/breakbuddy/home.webp)

Switch characters and the decor changes too. Flowers and pink curtains, or model rockets and space posters? The orange cat and the dog can move in separately or together.

- **Click a pet** and see how it reacts. Fill the food and water bowls and wait for company.
- **Click the cup** while your buddy is at their desk. They'll take a sip. You're in charge of the cup on your side of the screen.
- **Pick a game in Manual mode.** The big decision is whether to play on the TV or take the handheld to bed.

| Rainy night, one more level | Snowy night, still one more level |
| --- | --- |
| ![A boy plays a TV game from a blue armchair as rain streaks the window](docs/screenshots/breakbuddy/rain.webp) | ![A girl plays a handheld game under the covers with a cat beside the bed](docs/screenshots/breakbuddy/console.webp) |

Let the light follow your local time or make golden hour last all day. Try rain, snow, fog, or a thunderstorm offline. On some nights, your buddy might drop everything to watch the fireworks.

## A smaller desk for busy screens

| Mini Cozy Room | Mini Cloudview Office |
| --- | --- |
| ![A compact view of the bed, drawing desk, and orange cat](docs/screenshots/breakbuddy/mini-home.webp) | ![Two desks under string lights on a snowy night](docs/screenshots/breakbuddy/mini-office.webp) |

**Full** shows the whole room. **Mini** keeps the action in view. Drag to move, pull a corner to resize, or enable **click-through** to reach the window behind your buddy. Ready to pet the cat again? Turn click-through off from the paw in the menu bar or system tray.

## A performance review for your buddy

The mood, energy, and focus meters in **Settings → Overview** belong to your character. Work builds focus and costs energy. Music, breaks, and sleep help them recharge. The cat has no say in your annual review.

See daily keypress and click totals, or review time spent on work, entertainment, and rest. Manually chosen activities count too. Export activity durations to CSV or clear the records locally.

<details>
<summary>See character stats and app rules in the public release</summary>

![Mood, energy, and focus in the released version](docs/screenshots/settings-character-status-en.webp)

![Custom app rules grouped by activity in the released version](docs/screenshots/settings-rules.webp)

</details>

## Privacy and local data

Local stats are disabled by default on a fresh preview install. Windows matches apps by EXE filename and stores data in `%APPDATA%\BreakBuddy`. The details below cover macOS.

**Foreground app recognition happens on your Mac. Input totals, activity durations, app rules, and preferences stay on your Mac. The app does not upload these records to the developer or other servers.**

| Information used | Purpose and storage |
| --- | --- |
| Foreground app name and identifier | Choose the companion's activity locally. Your custom app rules are saved locally. |
| Aggregate key press and mouse click counts, and idle time | Drive animations and daily totals using macOS counters. Typed text, individual key contents, and click targets are excluded from those totals. |
| Activity durations and recent character actions | Keep local work, leisure, and rest records. Export or clear duration totals yourself. |
| Window bounds, display, and session state | Detect fullscreen, lock, and sleep, and restore placement and size. App following requires no Screen Recording, Accessibility, or Input Monitoring permission. |

**Use online features when you choose.** The local forecast is off by default. When enabled, it sends the selected coordinates to MET Norway, which also receives the request IP. Choosing system location makes a one-time request and rounds coordinates to one decimal place locally. You can also select a city manually or keep using offline previews.

Update checks and downloads connect to GitHub and its download services. Weather and update requests do not include your input counts, activity records, or app rules. Launch at login is enabled by you in Settings.

See [privacy and credits](docs/privacy-and-credits.md#english) for details.

## Development and feedback

Source code is available under the [MIT License](LICENSE). Follow the [build guide](docs/development.md) for Godot and the native macOS extension. [Credits](docs/privacy-and-credits.md) list the engine, audio, weather data, and documentation references.

[Open an issue](https://github.com/weather401/another-day-of-the-grind/issues) with suggestions or a bug report. Include the app version, OS version, chip type, and steps to reproduce.
