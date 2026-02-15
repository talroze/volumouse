# Volmouse

A native macOS menu bar application that lets you control system volume by scrolling your mouse while holding the Alt key.

![macOS](https://img.shields.io/badge/macOS-12.0+-blue.svg)
![Swift](https://img.shields.io/badge/Swift-5.9-orange.svg)
![License](https://img.shields.io/badge/license-MIT-green.svg)

## Features

- 🎚️ **Alt + Scroll Volume Control** - Hold Alt and scroll to adjust volume
- 📊 **Visual Volume Indicator** - Menu bar icon shows current volume level (0-4 bars)
- 🔇 **Mute State Display** - Shows when audio is muted
- 🚀 **Launch at Login** - Optional auto-start on system boot
- 🔄 **Auto Device Switching** - Automatically adapts to audio device changes
- ⚠️ **Permission Monitoring** - Visual warnings when accessibility permission is needed
- 🛡️ **Error Recovery** - Automatic retry logic with exponential backoff
- 🌓 **Dark Mode Support** - Icons adapt to menu bar appearance

## Quick Start

### Build and Run

```bash
cd volmouse
bash build.sh
open build/Volmouse.app
```

### First-Time Setup

1. The app launches and appears in your **menu bar**
2. Click the **warning triangle icon** → **Accessibility Settings...**
3. Enable **Volmouse** in System Settings → Privacy & Security → Accessibility
4. The icon changes to a **speaker icon**
5. Hold **Alt (⌥)** and scroll to control volume!

### Install to Applications

```bash
cp -r build/Volmouse.app /Applications/
```

Then enable "Launch at Login" from the menu bar dropdown.

## Usage

- **Control Volume**: Hold **Alt (⌥)** + scroll mouse/trackpad up/down
- **View Volume**: Click the menu bar icon to see exact percentage
- **Launch at Login**: Toggle from the dropdown menu
- **Quit**: Click menu bar icon → **Quit Volmouse**

## Menu Bar Icons

| Icon | Meaning |
|------|---------|
| Speaker with 0-4 bars | Current volume level (0-20%, 21-40%, 41-60%, 61-80%, 81-100%) |
| Speaker with X | Volume is muted |
| Orange warning triangle | Accessibility permission not granted |

## System Requirements

- macOS 12.0 (Monterey) or later
- Accessibility permission
- Mouse or trackpad

## Architecture

The app is built with Swift and native macOS frameworks:

- **VolumeController** - CoreAudio integration for volume control
- **EventMonitor** - Global event monitoring with Accessibility API
- **MenuBarUI** - Menu bar icon and dropdown menu (NSStatusItem)
- **PreferencesManager** - Launch at login configuration (ServiceManagement)
- **AppCoordinator** - Coordinates all components

## Building from Source

### Prerequisites

- Xcode Command Line Tools: `xcode-select --install`
- macOS 12.0 or later

### Build

```bash
bash build.sh
```

This creates `build/Volmouse.app` ready to run.

### Development

The project uses a simple build script instead of Xcode project files for easier maintenance and portability.

## Documentation

- **[QUICK_START.md](QUICK_START.md)** - Quick reference guide
- **[DEPLOYMENT.md](DEPLOYMENT.md)** - Complete deployment guide with troubleshooting
- **[.kiro/specs/volmouse/](../.kiro/specs/volmouse/)** - Design documents and requirements

## Troubleshooting

### App doesn't respond to Alt+Scroll

- Verify Accessibility permission is granted in System Settings
- Check for the warning triangle icon in the menu bar
- Try quitting and restarting the app

### App won't open (security warning)

```bash
xattr -cr build/Volmouse.app
```

### Build fails

Ensure Xcode Command Line Tools are installed:
```bash
xcode-select --install
```

## Uninstall

```bash
# Remove the app
rm -rf /Applications/Volmouse.app

# Remove preferences
defaults delete com.volmouse.app
```

Then remove from Login Items in System Settings if enabled.

## License

Copyright © 2024. All rights reserved.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## Acknowledgments

Built with native macOS frameworks:
- AppKit for UI
- CoreAudio for volume control
- ServiceManagement for launch at login
- Accessibility API for global event monitoring

---

**Enjoy controlling your volume with a simple scroll! 🎉**
