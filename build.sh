#!/bin/bash

# Volmouse Build Script
# This script compiles the Volmouse app without needing an Xcode project

set -e

echo "Building Volmouse..."

# Create build directory
mkdir -p build

# Compile all Swift files
swiftc \
    -o build/Volmouse \
    -module-name Volmouse \
    -target arm64-apple-macos12.0 \
    -framework Cocoa \
    -framework CoreAudio \
    -framework ServiceManagement \
    Volmouse/VolmouseApp.swift \
    Volmouse/AppCoordinator.swift \
    Volmouse/Controllers/VolumeController.swift \
    Volmouse/Controllers/EventMonitor.swift \
    Volmouse/Controllers/PreferencesManager.swift \
    Volmouse/UI/MenuBarUI.swift \
    Volmouse/Models/VolumeState.swift \
    Volmouse/Models/AppPreferences.swift \
    Volmouse/Models/PermissionState.swift

# Create app bundle structure
APP_NAME="Volmouse.app"
APP_PATH="build/$APP_NAME"

echo "Creating app bundle..."
mkdir -p "$APP_PATH/Contents/MacOS"
mkdir -p "$APP_PATH/Contents/Resources"

# Move executable
mv build/Volmouse "$APP_PATH/Contents/MacOS/"

# Create Info.plist
cat > "$APP_PATH/Contents/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleExecutable</key>
    <string>Volmouse</string>
    <key>CFBundleIdentifier</key>
    <string>com.volmouse.app</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>Volmouse</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>12.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHumanReadableCopyright</key>
    <string>Copyright © 2024. All rights reserved.</string>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSSupportsAutomaticTermination</key>
    <true/>
    <key>NSSupportsSuddenTermination</key>
    <true/>
    <key>NSAccessibilityUsageDescription</key>
    <string>Volmouse needs accessibility access to monitor global keyboard and mouse events for volume control.</string>
</dict>
</plist>
EOF

echo "✅ Build complete!"
echo "App bundle created at: $APP_PATH"
echo ""
echo "To run the app:"
echo "  open $APP_PATH"
echo ""
echo "To install to Applications:"
echo "  cp -r $APP_PATH /Applications/"
