# speed

Menu bar app for macOS 26 and later: one button that keeps the Mac awake. **Read [docs/VISION.md](docs/VISION.md) before every change**; its non-goals are the point of the app. Releasing: [docs/RELEASE.md](docs/RELEASE.md).

- Project language is English: code, comments, docs, commit messages. The app's texts are English and German: `String(localized:)` in code, translations in `App/Localizable.xcstrings` (a test checks they match).
- AppKit only, Swift 6 language mode. Sparkle 2 is the only dependency. Tests with Swift Testing.
- `project.yml` is the project; `speed.xcodeproj` and `App/Info.plist` are generated and not in git.
- Identifiers: bundle id `me.raddatz.speed`, team `MDQY93XVHF`.
- The release pipeline mirrors `../tapboard`; carry fixes over in both directions.

```bash
make test
```

```bash
make run
```

`pmset -g assertions` lists "speed keeps the Mac awake" while the button is on.
