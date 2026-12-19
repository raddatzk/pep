# pep

One button in the menu bar that keeps your Mac awake.

- **Click:** the Mac and its display stay awake. Click again: it sleeps as usual.
- **Right click:** Open at Login, Check for Updates…, Quit.

Other apps and scripts can switch it with `pep://on`, `pep://off` and `pep://toggle`; `-g` keeps the
app you are working in at the front:

```bash
open -g pep://toggle
```

No settings, no permissions, no background network access. In English and German. macOS 26 or later on Apple silicon.

## Install

```bash
brew install --cask raddatzk/tap/pep
```

Or download the disk image from the [latest release](https://github.com/raddatzk/pep/releases/latest)
and drag pep to Applications.

## Build

Needs Xcode 27 and XcodeGen (`brew install xcodegen`). Without the team's signing identity add `IDENTITY=-`.

```bash
make run
```

What pep is and deliberately isn't: [docs/VISION.md](docs/VISION.md). Releasing: [docs/RELEASE.md](docs/RELEASE.md).

MIT License
