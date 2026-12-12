# Another Day of the Grind

**A little corner of your desktop with a life of its own.**

While you work at your computer, your companion settles in at theirs. Back at the desktop, they might get a drink, rest, or watch the view. A cat and dog wander nearby, and the city outside changes from dawn to night, rain to snow.

[Download for macOS](https://github.com/weather401/another-day-of-the-grind/releases/latest) · [简体中文](README.md) · [Report an issue](https://github.com/weather401/another-day-of-the-grind/issues)

macOS 13+ · Universal build for Apple silicon and Intel · English and Chinese · Developer ID signed and Apple notarized

![Two coworkers in the Cloudview Office, with city lights outside at night](docs/screenshots/office-night.webp)

## A room to make your own

Choose the boy or girl in the Cozy Room. Each has different furniture, colors, and decorations. Keep a cat, a dog, or both. Your companion can work, watch TV, play games, listen to music in bed, or pause at the window.

![The girl's Cozy Room with pink curtains, flowers, a desk, and both pets](docs/screenshots/cozy-girl-day.webp)

![The boy's Cozy Room with blue bedding and space decorations](docs/screenshots/cozy-boy-day.webp)

Click a pet to see its response, refill the food and water bowls, or click the cup at the desk. Small everyday interactions make the room feel lived in.

## A different view throughout the day

Follow your Mac's local time or hold the scene at your favorite time of day. The same room moves through a pink dawn, a bright afternoon, warm evening lamps, and a city after dark.

| Dawn | Day |
| --- | --- |
| ![The girl's room at dawn](docs/screenshots/cozy-girl-dawn.webp) | ![The girl's room during the day](docs/screenshots/cozy-girl-day.webp) |

| Dusk | Night |
| --- | --- |
| ![Warm lamps and evening sky](docs/screenshots/cozy-girl-dusk.webp) | ![City lights outside at night](docs/screenshots/cozy-girl-night.webp) |

Try clear skies, clouds, fog, three rain intensities, sleet, snow, and thunderstorms with offline weather previews. Enable the local forecast whenever you want it.

| Rain at home | Snow at home |
| --- | --- |
| ![Rain outside the Cozy Room](docs/screenshots/cozy-girl-rain.webp) | ![Snow outside the Cozy Room](docs/screenshots/cozy-girl-snow.webp) |

On suitable evenings, a brief fireworks display may appear outside. Your companion can take a minute to watch, then return to their previous activity.

## Share the Cloudview Office

Two desks, two coworkers, and a wide city view. Control one coworker while the other follows their own routine. Take a rest at the desk or walk to the sofa for a nap.

![Two coworkers at their desks in the daytime office](docs/screenshots/office-day.webp)

| A rainy workday | Snow beyond the glass |
| --- | --- |
| ![Rain falling outside the office windows](docs/screenshots/office-rain.webp) | ![Snow outside the office](docs/screenshots/office-snow.webp) |

## Full or Mini, wherever it fits

Full mode shows the whole room. Mini focuses on the active area, keeping your companion close while leaving more space for your windows.

| Cozy Room · Mini | Cloudview Office · Mini |
| --- | --- |
| ![The current Mini Cozy Room with the girl and both pets](docs/screenshots/mini-cozy-girl.webp) | ![The current Mini Office with two desks and the full window view](docs/screenshots/mini-office.webp) |

- Drag the companion around. Full and Mini remember their own size and placement.
- Set the scene size from 70% to 150%, or drag its resize corner.
- Turn on click-through and use the menu bar paw icon to reach Settings.
- Hover near the top or bottom center of the scene for quick actions, characters, and weather.

## A companion for your workday

| Feature | What to try |
| --- | --- |
| Foreground app following | Computer-side work, media, music, and supported game activities. Back at the desktop, the character can choose a break. |
| Manual activities | Choose work, leisure, or rest yourself, or take a temporary 30-second window break. |
| Custom app rules | Assign activities to the apps you use. |
| Daily totals | See aggregate key presses, mouse clicks, and daily work, leisure, and rest durations. Export duration totals to CSV. |
| Sound and appearance | Adjust input, pet, and weather sound levels independently. Choose light, dark, or system settings appearance. |
| Launch at login | Enable it in Settings when you want the companion to start with your Mac. |

### A little companion with a state of their own

![Detail of the Overview character card showing the current action, Mood, Energy, and Focus](docs/screenshots/settings-character-status-en.webp)

**Settings → Overview** shows your character's portrait, current action, and whether actions are controlled manually or switched automatically. Three meters change gradually with the character's activities:

| Character state | How it changes |
| --- | --- |
| Mood | Work slowly drains it; leisure, breaks, and scene interactions help it recover. |
| Energy | Work and games use energy; rest, music, and sleep restore it. Work-related drain is paced around an eight-hour workday. |
| Focus | Builds during work and eases during downtime. Low energy also slows its growth. |

These are **virtual character stats**, not assessments of your emotions, health, or productivity. Overview also shows today's keyboard and mouse totals and recent character activities; activity durations are accumulated by day separately. These records stay on your Mac.

| Scene and display settings | Behavior and sound preferences |
| --- | --- |
| ![Appearance settings for scene, character, layout, size, time, and language](docs/screenshots/settings-appearance.webp) | ![Preferences for behavior, placement, and sounds](docs/screenshots/settings-preferences.webp) |

<details>
<summary>See custom application rules</summary>

![Application rules grouped by work, video, games, and music](docs/screenshots/settings-rules.webp)

</details>

The settings screenshots above show the Chinese interface. The app also supports English.

## Privacy and local data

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

## Your first few minutes

1. Download the macOS ZIP from [Releases](https://github.com/weather401/another-day-of-the-grind/releases/latest), unzip it, move **Another Day of the Grind.app** to Applications, and open it from Finder.
2. Use the menu bar paw icon to open **Settings → Appearance**, then choose your room, character, and layout.
3. Switch to your editor or a media app, then back to the desktop. You can also choose an activity in Manual mode.
4. Try a rainy window or snow, click a pet or the desk cup, and take a little break.

If you have an older test build, install the latest ZIP manually once to adopt the production update key. Subsequent releases can use **Check for Updates**.

## Development and feedback

Source code is available under the [MIT License](LICENSE). Follow the [build guide](docs/development.md) for Godot and the native macOS extension. [Credits](docs/privacy-and-credits.md) list the engine, audio, weather data, and documentation references.

[Open an issue](https://github.com/weather401/another-day-of-the-grind/issues) with suggestions or a bug report. Include the app version, macOS version, chip type, and steps to reproduce.
