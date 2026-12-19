# speed

One button in the menu bar that keeps your Mac awake.

- **Click:** the Mac and its display stay awake. Click again: it sleeps as usual.
- **Right click:** Open at Login, Check for Updates…, Quit.

No settings, no permissions, no background network access. In English and German. macOS 26 or later on Apple silicon.

## Install

```bash
brew install --cask raddatzk/tap/speed
```

Or download the disk image from the [latest release](https://github.com/raddatzk/speed/releases/latest)
and drag speed to Applications.

## Build

Needs Xcode 27 and XcodeGen (`brew install xcodegen`). Without the team's signing identity add `IDENTITY=-`.

```bash
make run
```

What speed is and deliberately isn't: [docs/VISION.md](docs/VISION.md). Releasing: [docs/RELEASE.md](docs/RELEASE.md).

MIT License
