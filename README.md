# ScarcityClock

<div align="center">

![macOS](https://img.shields.io/badge/platform-macOS-000000?style=for-the-badge&color=25D366)
![Swift Tools](https://img.shields.io/badge/swift-6.0-F54A2A?style=for-the-badge)
![License](https://img.shields.io/badge/license-MIT-4C1?style=for-the-badge)
![Menu Bar](https://img.shields.io/badge/type-native%20menu%20bar%20app-555?style=for-the-badge)

**ScarcityClock** is a minimal, native macOS menu-bar app that keeps time's
finite nature in plain view. A rolling digital countdown of raw seconds sits
quietly in your menu bar, a gentle, always-present memento mori that reminds
you to focus on what matters.

No notifications. No accounts. No network. Just the clock.

[Features](#features) · [Download](#download) · [Usage](#usage) ·
[How It Works](#how-it-works) · [Development](#development) · [License](#license)

</div>

---

## Why

We measure our lives in days, goals, and deadlines, but we rarely *feel* the
actual seconds slipping by. ScarcityClock turns an abstract concept into a
single, elegant number in your menu bar, so every glance is a small reminder to
live with intention.

## Features

- **🕢 Always-visible countdown:** Raw seconds until your chosen target,
  displayed directly in the macOS menu bar.
- **🎬 Rolling digit animation:** Changed digits roll vertically once per
  second for a tactile, mechanical-clock feel.
- **🎯 Meaningful presets:** Click the counter to pick a target:
  - Life expectancy (based on your birth date and a lifespan you choose)
  - End of year
  - End of month
  - End of today
  - Next birthday
  - Custom date & time (with optional daily / weekly / monthly / yearly repeat)
- **🍎 100% native:** Built with SwiftUI and AppKit. No third-party
  dependencies, no frameworks, no bundled runtime.
- **🚫 Zero distractions:** No Dock icon, no notifications, no pop-ups.
- **🌐 Offline first:** No network access, no databases, no polling. It never
  calls home.
- **💤 Sleep-aware:** While your Mac sleeps, no ticks are counted. On wake it
  recomputes the countdown from the actual target date, so it's always accurate.
- **💾 Remembers your choice:** Your selected target and settings persist
  across launches via `UserDefaults`.

## Download

ScarcityClock ships as a ready-to-run macOS app. Install it in seconds — no
toolchain required.

### Requirements

| Requirement | Version |
| ----------- | ------- |
| macOS       | 14.0 (Sonoma) or later |

### Install from the `.dmg`

1. Download the latest `ScarcityClock-<version>.dmg` from the
   [Releases](https://github.com/IFKA/ScarcityClock/releases) page.
2. Open the disk image and drag <kbd>ScarcityClock</kbd> into <kbd>Applications</kbd>.
3. Launch it from the Dock or Spotlight.

> **First launch:** because ScarcityClock is self-signed (no paid Apple
> Developer account), macOS may show a warning. Right-click the app in
> Applications and choose <kbd>Open</kbd> once, or open it from System
> Settings → Privacy & Security and click <kbd>Open</kbd>.

### Install with Homebrew

Coming soon.

### Uninstall

ScarcityClock stores your settings in `UserDefaults`. To remove it completely:

```bash
# Option A: use the bundled helper
./scripts/uninstall.sh

# Option B: do it manually
rm -rf "/Applications/ScarcityClock.app"
defaults delete com.ifka.scarcityclock
```

### Build it yourself

You can build the app locally. This requires the Swift toolchain and the
Xcode Command Line Tools (for `codesign`).

```bash
# Install codesign if needed
xcode-select --install

# Build a signed .app and a .dmg into ./artifacts
./scripts/build.sh
```

### Automatic releases

Push a git tag (e.g. `git tag v1.0.0 && git push --tags`) and the
[Build & Release](.github/workflows/build.yml) workflow builds the `.dmg` on
GitHub's macOS runners and publishes it as a GitHub Release automatically. You
can also trigger it manually from the Actions tab.

## Usage

1. Launch ScarcityClock. A countdown of raw seconds appears in your menu bar.
2. **Click the counter** to open settings and choose a target:
   - **Life expectancy:** set your birth date and expected lifespan.
   - **End of year / month / today:** the end of the current period.
   - **Next birthday:** the upcoming anniversary of your birth date.
   - **Custom:** pick any date and time, and optionally repeat it daily,
     weekly, monthly, or yearly.
3. The menu bar updates every second. Open settings again anytime to change
   your target.

## How It Works

ScarcityClock computes the number of whole seconds between *now* and your chosen
target date, then renders it as a string like `1846392847s`. A `Timer` fires
once per second and refreshes the menu-bar button. Because the value is always
derived from the real target date (never a decremented counter), the app stays
correct even after your Mac wakes from sleep or was fully shut down.

All settings are stored in `UserDefaults`, so your preferences are restored on
the next launch.

## Development

This project uses the Swift Package Manager.

```bash
# Clone the repository
git clone https://github.com/IFKA/ScarcityClock.git
cd ScarcityClock

# Run the app
swift run

# Build only
swift build
```

### Project Structure

```
ScarcityClock/
├── Package.swift          # Swift Package manifest (single executable product)
└── Sources/
    └── ScarcityClock/
        └── main.swift     # App, model, and menu-bar implementation
```

The entire app lives in `main.swift` for simplicity:

- **`CountdownModel`:** Observable state machine that resolves the next target
  date and persists settings.
- **`SettingsView`:** SwiftUI form for choosing a target and its parameters.
- **`AppDelegate`:** Wires up the menu-bar status item, the popover, and the
  per-second timer.

## Roadmap

- [ ] Custom digit fonts and color themes
- [ ] Additional presets (moon phases, seasons, custom events)
- [ ] Optional "life as a progress bar" view
- [ ] Apple Silicon and universal distribution

## Contributing

Contributions are welcome! Whether it's a bug report, a feature request, or a
pull request, please read the [Contributing Guidelines](CONTRIBUTING.md)
before opening a PR.

## Related

If you like ScarcityClock, you might also enjoy apps that promote focus and
intentional living: memento mori tools, time-tracking, and distraction
blockers.

## License

This project is licensed under the [MIT License](LICENSE).

---

<div align="center">

*Made with ☕ and SwiftUI by [IFKA](https://github.com/IFKA)*

</div>

---

## Support

If this project is useful to you, you can support my work:

[![Support me on Ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/zfaka)
