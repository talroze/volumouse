# Volmouse Deployment Guide

## Quick Start

### Build the App

```bash
cd volmouse
bash build.sh
```

This creates `build/Volmouse.app`

### Run the App

```bash
open build/Volmouse.app
```

The app will appear in your menu bar.

### Install to Applications

```bash
cp -r build/Volmouse.app /Applications/
```

Then launch from Applications or Spotlight.

## First-Time Setup

### 1. Grant Accessibility Permission

When you first run Volmouse:

1. A **warning triangle icon** will appear in the menu bar
2. Click the icon → **Accessibility Settings...**
3. System Settings will open to Privacy & Security → Accessibility
4. Click the lock icon to make changes (enter your password)
5. Enable the checkbox next to **Volmouse**
6. The warning icon will disappear

### 2. Enable Launch at Login (Optional)

1. Click the Volmouse menu bar icon
2. Check **Launch at Login**
3. The app will now start automatically when you log in

## Usage

- **Control Volume**: Hold **Alt (⌥)** + scroll mouse/trackpad up/down
- **View Volume**: Click the menu bar icon to see exact percentage
- **Quit**: Click menu bar icon → **Quit Volmouse**

## Menu Bar Icons

- **Speaker with bars (0-4)**: Current volume level
  - 0 bars: 0-20%
  - 1 bar: 21-40%
  - 2 bars: 41-60%
  - 3 bars: 61-80%
  - 4 bars: 81-100%
- **Speaker with X**: Volume is muted
- **Orange warning triangle**: Accessibility permission not granted

## Troubleshooting

### App doesn't respond to Alt+Scroll

- Verify Accessibility permission is granted
- Check for the warning triangle icon in the menu bar
- Try quitting and restarting the app

### App doesn't start at login

- Re-toggle "Launch at Login" in the menu
- Check System Settings → General → Login Items
- Verify Volmouse is listed there

### Build fails

Make sure you have:
- Xcode Command Line Tools installed: `xcode-select --install`
- macOS 12.0 or later

### App won't open (security warning)

If you get "Volmouse cannot be opened because it is from an unidentified developer":

```bash
# Remove quarantine attribute
xattr -cr build/Volmouse.app
```

Then try opening again.

## Distribution

### Create a DMG

```bash
hdiutil create -volname "Volmouse" -srcfolder build/Volmouse.app -ov -format UDZO Volmouse.dmg
```

### Code Signing (Optional)

If you have an Apple Developer account:

```bash
codesign --force --deep --sign "Developer ID Application: Your Name" build/Volmouse.app
```

## Uninstall

```bash
# Remove the app
rm -rf /Applications/Volmouse.app

# Remove preferences
defaults delete com.volmouse.app

# Remove from Login Items (if enabled)
# Go to System Settings → General → Login Items and remove Volmouse
```

## System Requirements

- macOS 12.0 (Monterey) or later
- Accessibility permission
- Mouse or trackpad

## Features

✅ Control system volume with Alt+Scroll
✅ Visual volume indicator in menu bar
✅ Mute state indication
✅ Launch at login support
✅ Automatic audio device switching
✅ Permission monitoring and warnings
✅ Error handling and retry logic
✅ Native macOS integration

## Architecture

- **VolumeController**: CoreAudio integration for volume control
- **EventMonitor**: Global event monitoring with Accessibility API
- **MenuBarUI**: Menu bar icon and dropdown menu
- **PreferencesManager**: Launch at login configuration
- **AppCoordinator**: Wires all components together

## License

Copyright © 2024. All rights reserved.
