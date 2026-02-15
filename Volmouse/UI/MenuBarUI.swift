//
//  MenuBarUI.swift
//  Volmouse
//
//  Created on 2024
//  Copyright © 2024. All rights reserved.
//

import Cocoa
import os.log

protocol MenuBarUIDelegate: AnyObject {
    func menuBarUIDidRequestQuit()
    func menuBarUIDidToggleLaunchAtLogin(_ enabled: Bool)
    func menuBarUIDidRequestPermissionSettings()
}

class MenuBarUI: NSObject {
    weak var delegate: MenuBarUIDelegate?
    private var statusItem: NSStatusItem
    private var menu: NSMenu
    private var volumeLabel: NSMenuItem
    private var launchAtLoginItem: NSMenuItem
    private var accessibilitySettingsItem: NSMenuItem
    
    private var currentVolume: Float = 0.5
    private var currentMuteState: Bool = false
    private var hasAccessibilityPermission: Bool = false
    private let logger = Logger(subsystem: "com.volmouse.app", category: "MenuBarUI")
    
    override init() {
        // Create status item with variable length
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        // Create menu
        menu = NSMenu()
        
        // Create volume percentage label (non-interactive)
        volumeLabel = NSMenuItem(title: "Volume: 50%", action: nil, keyEquivalent: "")
        volumeLabel.isEnabled = false
        
        // Add "Launch at Login" toggle menu item
        launchAtLoginItem = NSMenuItem(title: "Launch at Login", action: #selector(toggleLaunchAtLogin), keyEquivalent: "")
        
        // Add "Accessibility Settings..." menu item (conditional)
        accessibilitySettingsItem = NSMenuItem(title: "Accessibility Settings...", action: #selector(openAccessibilitySettings), keyEquivalent: "")
        
        super.init()
        
        // Set targets after super.init()
        launchAtLoginItem.target = self
        accessibilitySettingsItem.target = self
        
        // Build menu
        menu.delegate = self
        menu.addItem(volumeLabel)
        menu.addItem(NSMenuItem.separator())
        menu.addItem(launchAtLoginItem)
        menu.addItem(accessibilitySettingsItem)
        menu.addItem(NSMenuItem.separator())
        
        let quitItem = NSMenuItem(title: "Quit Volmouse", action: #selector(quitApplication), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
        
        // Attach menu to status item
        statusItem.menu = menu
        
        // Set initial icon
        updateVolumeDisplay(0.5, isMuted: false)
    }
    
    func updateVolumeDisplay(_ volume: Float, isMuted: Bool) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            // Store current state
            self.currentVolume = volume
            self.currentMuteState = isMuted
            
            do {
                let icon = try self.createVolumeIcon(volume: volume, isMuted: isMuted)
                self.statusItem.button?.image = icon
                self.statusItem.button?.imagePosition = .imageOnly
                
                // Update volume label in menu
                let percentage = Int(volume * 100)
                self.volumeLabel.title = "Volume: \(percentage)%"
            } catch {
                self.logger.error("Failed to create volume icon: \(error.localizedDescription)")
                
                // Fall back to text-based display
                self.statusItem.button?.image = nil
                let percentage = Int(volume * 100)
                self.statusItem.button?.title = "\(percentage)%"
                self.statusItem.button?.imagePosition = .imageLeading
            }
        }
    }
    
    func updateLaunchAtLoginState(_ enabled: Bool) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.launchAtLoginItem.state = enabled ? .on : .off
        }
    }
    
    func updateAccessibilityPermissionState(_ granted: Bool) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.hasAccessibilityPermission = granted
            // Show/hide accessibility settings menu item based on permission state
            self.accessibilitySettingsItem.isHidden = granted
        }
    }
    
    func showPermissionWarning() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            // Create warning icon (exclamation mark in triangle)
            let warningIcon = self.createWarningIcon()
            self.statusItem.button?.image = warningIcon
            self.statusItem.button?.imagePosition = .imageOnly
            
            self.logger.warning("Showing permission warning indicator")
        }
    }
    
    func hidePermissionWarning() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            // Restore normal volume display
            self.updateVolumeDisplay(self.currentVolume, isMuted: self.currentMuteState)
            
            self.logger.info("Hiding permission warning indicator")
        }
    }
    
    // MARK: - Private Methods
    
    private func createVolumeIcon(volume: Float, isMuted: Bool) throws -> NSImage {
        let size = NSSize(width: 22, height: 22)
        let image = NSImage(size: size)
        
        guard image.lockFocus() == () else {
            throw MenuBarUIError.iconRenderingFailed
        }
        
        defer {
            image.unlockFocus()
        }
        
        if isMuted {
            drawMutedIcon(in: NSRect(origin: .zero, size: size))
        } else {
            let barCount = volumeToBarCount(volume)
            drawSpeakerIcon(in: NSRect(origin: .zero, size: size), barCount: barCount)
        }
        
        image.isTemplate = true  // Allows icon to adapt to menu bar appearance
        
        return image
    }
    
    private func volumeToBarCount(_ volume: Float) -> Int {
        // Map volume levels to bar count:
        // 0-20% = 0 bars
        // 21-40% = 1 bar
        // 41-60% = 2 bars
        // 61-80% = 3 bars
        // 81-100% = 4 bars
        let percentage = volume * 100
        
        if percentage <= 20 {
            return 0
        } else if percentage <= 40 {
            return 1
        } else if percentage <= 60 {
            return 2
        } else if percentage <= 80 {
            return 3
        } else {
            return 4
        }
    }
    
    private func drawSpeakerIcon(in rect: NSRect, barCount: Int) {
        let context = NSGraphicsContext.current?.cgContext
        context?.setFillColor(NSColor.controlTextColor.cgColor)
        
        // Draw speaker cone (left side)
        let speakerPath = NSBezierPath()
        speakerPath.move(to: NSPoint(x: 3, y: 8))
        speakerPath.line(to: NSPoint(x: 3, y: 14))
        speakerPath.line(to: NSPoint(x: 7, y: 16))
        speakerPath.line(to: NSPoint(x: 7, y: 6))
        speakerPath.close()
        NSColor.controlTextColor.setFill()
        speakerPath.fill()
        
        // Draw speaker base (small rectangle)
        let baseRect = NSRect(x: 1, y: 9.5, width: 2, height: 3)
        NSColor.controlTextColor.setFill()
        NSBezierPath(rect: baseRect).fill()
        
        // Draw volume bars (right side)
        let barWidth: CGFloat = 2
        let barSpacing: CGFloat = 2
        let startX: CGFloat = 10
        
        for i in 0..<barCount {
            let barHeight: CGFloat = 4 + CGFloat(i) * 2.5
            let barX = startX + CGFloat(i) * (barWidth + barSpacing)
            let barY = (rect.height - barHeight) / 2
            
            let barRect = NSRect(x: barX, y: barY, width: barWidth, height: barHeight)
            NSBezierPath(rect: barRect).fill()
        }
    }
    
    private func drawMutedIcon(in rect: NSRect) {
        let context = NSGraphicsContext.current?.cgContext
        context?.setFillColor(NSColor.controlTextColor.cgColor)
        
        // Draw speaker cone (same as unmuted)
        let speakerPath = NSBezierPath()
        speakerPath.move(to: NSPoint(x: 3, y: 8))
        speakerPath.line(to: NSPoint(x: 3, y: 14))
        speakerPath.line(to: NSPoint(x: 7, y: 16))
        speakerPath.line(to: NSPoint(x: 7, y: 6))
        speakerPath.close()
        NSColor.controlTextColor.setFill()
        speakerPath.fill()
        
        // Draw speaker base
        let baseRect = NSRect(x: 1, y: 9.5, width: 2, height: 3)
        NSBezierPath(rect: baseRect).fill()
        
        // Draw X overlay
        context?.setStrokeColor(NSColor.controlTextColor.cgColor)
        context?.setLineWidth(2)
        
        let xPath = NSBezierPath()
        // Diagonal line from top-left to bottom-right
        xPath.move(to: NSPoint(x: 11, y: 7))
        xPath.line(to: NSPoint(x: 19, y: 15))
        // Diagonal line from bottom-left to top-right
        xPath.move(to: NSPoint(x: 11, y: 15))
        xPath.line(to: NSPoint(x: 19, y: 7))
        
        NSColor.controlTextColor.setStroke()
        xPath.lineWidth = 2
        xPath.stroke()
    }
    
    private func createWarningIcon() -> NSImage {
        let size = NSSize(width: 22, height: 22)
        let image = NSImage(size: size)
        
        image.lockFocus()
        
        // Draw warning triangle
        let trianglePath = NSBezierPath()
        trianglePath.move(to: NSPoint(x: 11, y: 19))  // Top
        trianglePath.line(to: NSPoint(x: 3, y: 4))    // Bottom left
        trianglePath.line(to: NSPoint(x: 19, y: 4))   // Bottom right
        trianglePath.close()
        
        // Use orange/yellow color for warning
        NSColor.systemOrange.setStroke()
        trianglePath.lineWidth = 2
        trianglePath.stroke()
        
        // Draw exclamation mark
        NSColor.systemOrange.setFill()
        
        // Exclamation line
        let linePath = NSBezierPath(rect: NSRect(x: 10, y: 9, width: 2, height: 6))
        linePath.fill()
        
        // Exclamation dot
        let dotPath = NSBezierPath(ovalIn: NSRect(x: 10, y: 6, width: 2, height: 2))
        dotPath.fill()
        
        image.unlockFocus()
        image.isTemplate = false  // Use color for warning
        
        return image
    }
    
    // MARK: - Menu Actions
    
    @objc private func toggleLaunchAtLogin() {
        let newState = !launchAtLoginItem.state.boolValue
        delegate?.menuBarUIDidToggleLaunchAtLogin(newState)
    }
    
    @objc private func openAccessibilitySettings() {
        delegate?.menuBarUIDidRequestPermissionSettings()
    }
    
    @objc private func quitApplication() {
        delegate?.menuBarUIDidRequestQuit()
    }
}

// MARK: - NSMenuDelegate

extension MenuBarUI: NSMenuDelegate {
    func menuWillOpen(_ menu: NSMenu) {
        // Update volume label with current state when menu opens
        let percentage = Int(currentVolume * 100)
        volumeLabel.title = "Volume: \(percentage)%"
    }
}

// MARK: - NSControl.StateValue Extension

extension NSControl.StateValue {
    var boolValue: Bool {
        return self == .on
    }
}

// MARK: - Errors

enum MenuBarUIError: Error {
    case iconRenderingFailed
    
    var localizedDescription: String {
        switch self {
        case .iconRenderingFailed:
            return "Failed to render menu bar icon"
        }
    }
}
