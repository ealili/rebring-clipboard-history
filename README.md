# ReBring

A lightweight macOS menu bar app that brings back your clipboard history. Copy text as usual — press **Shift+Command+V** to see your last 10 copies and paste any of them instantly.

![macOS 14+](https://img.shields.io/badge/macOS-14%2B-blue) ![Swift](https://img.shields.io/badge/Swift-5.9-orange)

## Features

- **Clipboard history** — automatically tracks your last 10 text copies
- **Global shortcut** — press `Shift+Cmd+V` anywhere to open the history popup
- **Instant paste** — click any item to paste it directly into the active app
- **Menu bar app** — lives in your menu bar, no dock icon
- **Fully local** — no network calls, no backend, no data leaves your machine
- **Native macOS** — built with SwiftUI, uses system materials and SF Symbols

## Install

### Option 1: Install from a Release DMG

1. Download `ReBring.dmg` from the latest release.
2. Open the DMG and drag **ReBring.app** into **Applications**.
3. Launch ReBring from **Applications**.
4. Grant **Accessibility** permission when prompted (required for paste simulation).

### Option 2: Build Locally and Install

Requires Xcode 15+ and macOS 14+.

```bash
# From repo root
bash Scripts/bundle.sh
```

This creates the app at `dist/ReBring.app`.

Install it with either method:

```bash
# A) Copy directly to Applications
cp -R dist/ReBring.app /Applications/

# B) Or open it directly from dist
open dist/ReBring.app
```

### Create and Install the Local DMG (optional)

If you want a distributable installer DMG:

```bash
brew install create-dmg
bash Scripts/dmg.sh
open dist/ReBring.dmg
```

`Scripts/dmg.sh` always outputs the DMG to `dist/ReBring.dmg`.

### If macOS blocks opening ReBring

If macOS says it cannot verify ReBring is free of malware, this is because local builds are ad-hoc signed.

```bash
xattr -dr com.apple.quarantine /Applications/ReBring.app
```

This removes the quarantine flag added by Gatekeeper so the app can launch.

## Run from Source (Dev)

```bash
swift run ReBring
```

## Usage

| Action | How |
|---|---|
| Open clipboard history | Press `Shift+Cmd+V` or click the menu bar icon → Show History |
| Paste an item | Click any item in the popup |
| Dismiss popup | Press `Escape` or click outside |
| Clear history | Click the trash icon in the popup, or menu bar → Clear History |
| Quit | Menu bar icon → Quit ReBring |

## Permissions

ReBring needs **Accessibility** access to simulate paste (Cmd+V) into other apps.

**System Settings → Privacy & Security → Accessibility → enable ReBring**

If paste stops working after a rebuild, remove the old entry and re-add it.

## Project Structure

```
├── Package.swift                          # SPM manifest
├── Sources/ReBring/
│   ├── App/
│   │   ├── ReBringApp.swift               # @main entry point
│   │   └── AppDelegate.swift              # Menu bar, hotkey, wiring
│   ├── Models/
│   │   └── ClipboardItem.swift            # Clipboard entry model
│   ├── Services/
│   │   └── ClipboardManager.swift         # Polls NSPasteboard, stores history
│   ├── Views/
│   │   └── ClipboardHistoryView.swift     # SwiftUI popup UI
│   └── Panel/
│       ├── FloatingPanel.swift            # NSPanel subclass
│       └── PanelController.swift          # Show/hide/position + paste logic
├── Resources/
│   ├── Info.plist
│   ├── AppIcon.icns
│   └── dmg_background.png
└── Scripts/
    ├── bundle.sh                          # Build + create .app bundle
    ├── dmg.sh                             # Create distributable DMG
    └── set_dmg_icon.swift                 # Set Finder icon on DMG
```

## License

MIT
