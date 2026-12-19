# pep: vision

**One button in the menu bar that keeps the Mac awake.** Click: awake. Click again: the Mac sleeps
as usual. That is the whole app.

## Why

A long build, a download, a presentation, a page you are reading: sometimes the Mac should just not
fall asleep. `caffeinate` needs a terminal, System Settings is the wrong place for something that
lasts an hour, and most tools for this have grown timers, rules and settings windows. pep stays a
switch.

## What it does

| Input | Result |
| --- | --- |
| Click | Toggles keeping the Mac awake |
| Right click (or Control-click) | A menu with exactly three items: **Open at Login** (on/off), **Check for Updates…** and **Quit pep** |

Other apps can press the button too: `pep://on`, `pep://off` and `pep://toggle`, for example from a
trackpad corner in [tapboard](https://github.com/raddatzk/tapboard). The URL starts pep if it isn't
running.

The icon is a pill, and it is the only status display: wide awake and staring while the Mac is kept
awake, asleep and dimmed while it isn't. The tooltip and VoiceOver say the same in words. The name
is meant as in pep pill, the thing that keeps you up all night.

## How it behaves

- **Awake means display and system.** While on, neither the display nor the Mac goes to sleep from
  inactivity, so the screen saver and the automatic lock stay away too.
- **What you do yourself still works.** Closing the lid, Apple menu → Sleep and locking the screen
  behave as always.
- **It always starts off.** Also after a login: pep never keeps the Mac awake without being asked, by
  a click or a `pep://` URL, and there is no remembered state to wonder about.
- **Nothing lingers.** When pep quits or crashes, macOS drops the request by itself.
- **Updates only when asked.** pep looks for a new version when you choose Check for Updates…, never
  in the background, and never shows a window by itself.
- **No permissions, no data.** pep needs no permission and collects nothing. Its only network access
  is the update you asked for. macOS itself keeps the login item.
- **English and German**, following the system language.

## Non-goals

No settings window, timers, schedules, per-app rules, battery rules, keyboard shortcut,
notifications, statistics, or automatic updates. A wish that needs another menu item is a wish for a
different app.

## Decisions

- **AppKit only, no SwiftUI.** `MenuBarExtra` can't tell a click from a right click; `NSStatusItem` can.
- **An IOKit power assertion** (`PreventUserIdleDisplaySleep`), the same mechanism as `caffeinate -d`.
  It is listed under the name pep in `pmset -g assertions`.
- **A URL scheme for other apps**, not Shortcuts actions. Any app can open a URL directly, while
  another app's actions only run through a shortcut the user has to make first. The price: any app,
  and a web page after the browser's question, can switch pep too. The worst case is a Mac that stays
  awake or may sleep, and the pill shows it. There is no way to ask for the state.
- **`SMAppService` for Open at Login.** The system owns the state; the menu reads it on every opening.
  If the user has blocked the item in System Settings, pep opens that page instead of failing quietly.
- **Sparkle 2 for updates**, the only dependency, as in tapboard but without its daily check
  (`SUEnableAutomaticChecks` and `SUAllowsAutomaticUpdates` are off). Updates are signed with pep's
  own EdDSA key; builds without the key, and Debug builds, grey the menu item out.
- **macOS 26 and later, Apple silicon**, built with Xcode 27, like the sibling apps.
- **Distribution:** signed with Developer ID, notarized and stapled; a disk image for downloading by
  hand, a zip for Sparkle and the Homebrew cask. See [RELEASE.md](RELEASE.md).
- **Renamed from speed** after 0.1.1, because everyone reads that as velocity. The bundle id changed
  with the name, so a copy of speed is replaced by installing pep, not by Sparkle.
