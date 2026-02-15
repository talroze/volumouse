# Volmouse

A native macOS menu bar application for controlling system volume with mouse scrolling.

## Project Structure

```
Volmouse/
├── Volmouse.xcodeproj/       # Xcode project file
└── Volmouse/                 # Main application source
    ├── VolmouseApp.swift     # App entry point
    ├── AppCoordinator.swift  # Application coordinator
    ├── Models/               # Data models
    │   ├── VolumeState.swift
    │   ├── AppPreferences.swift
    │   └── PermissionState.swift
    ├── Controllers/          # Business logic
    │   ├── VolumeController.swift
    │   ├── EventMonitor.swift
    │   └── PreferencesManager.swift
    ├── UI/                   # User interface
    │   └── MenuBarUI.swift
    ├── Utilities/            # Helper utilities
    │   └── Logger.swift
    ├── Assets.xcassets/      # App assets
    ├── Info.plist            # App configuration
    └── Volmouse.entitlements # App permissions
```

## Requirements

- macOS 12.0 or later
- Xcode 15.0 or later
- Swift 5.0

## Frameworks

The project uses the following macOS frameworks:
- **AppKit**: For menu bar UI and application lifecycle
- **CoreAudio**: For system volume control
- **ServiceManagement**: For launch at login functionality

## Build Configuration

- **Bundle Identifier**: `com.volmouse.app`
- **Deployment Target**: macOS 12.0
- **LSUIElement**: YES (runs as menu bar app without dock icon)

## Permissions

The app requires accessibility permissions to monitor global keyboard and mouse events. The permission request is configured in Info.plist with the key `NSAppleEventsUsageDescription`.

## Development Status

This is the initial project setup. Core functionality will be implemented in subsequent tasks:
- Task 2: Volume Controller with CoreAudio
- Task 3: Event Monitor for global input
- Task 5: Menu Bar UI
- Task 6: Preferences Manager
- Task 7: Application Coordinator integration

## Building

Open `Volmouse.xcodeproj` in Xcode and build the project (⌘B).

## License

Copyright © 2024. All rights reserved.
