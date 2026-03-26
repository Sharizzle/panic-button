# Panic Button

A macOS menu bar app that executes a customizable set of actions with a single global keyboard shortcut. Hit your panic key and instantly hide all windows, mute audio, open websites, or launch apps — all at once.

## Features

- **Global hotkey** — works even when the app is in the background
- **Customizable shortcut** — any letter key with your choice of modifiers (Cmd, Option, Control, Shift)
- **Multiple simultaneous actions** — executed in order
- **Four action types:**
  - Hide all windows and show desktop
  - Mute system audio
  - Open one or more websites in your default browser
  - Launch or focus an application
- **Launch at login** support
- **Persistent settings** via UserDefaults

## Requirements

- macOS 26.2+
- Xcode 26.3+

## Building

Open `panic-button/panic-button.xcodeproj` in Xcode and build with `Cmd+B`, or run the app with `Cmd+R`.

No external dependencies or package managers required.

## Usage

1. Click the hand icon (`✋`) in the menu bar to open settings.
2. Set your preferred keyboard shortcut (default: `⌘⌥P`).
3. Add and configure actions — reorder them with the up/down arrows.
4. Press your shortcut anywhere to trigger all actions instantly.

### Action Types

| Action | Description |
|--------|-------------|
| Show Desktop | Hides all app windows and activates the Finder |
| Mute Audio | Mutes system output volume |
| Open Websites | Opens a comma-separated list of URLs in your default browser |
| Open Application | Launches an app by bundle ID (e.g. `com.apple.Safari`) |

## Notes

- Window hiding and audio muting use AppleScript under the hood, which may require Accessibility permissions on first use.
- The global hotkey is registered via the Carbon Event API.
- App selection in settings opens a file picker that reads the bundle ID automatically.
