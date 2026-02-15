//
//  AppCoordinator.swift
//  Volmouse
//
//  Created on 2024
//  Copyright © 2024. All rights reserved.
//

import Cocoa

class AppCoordinator: NSObject, NSApplicationDelegate {
    // Components
    private var eventMonitor: EventMonitor!
    private var volumeController: VolumeController!
    private var menuBarUI: MenuBarUI!
    private var preferencesManager: PreferencesManager!
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        setupComponents()
        checkAndRequestPermissions()
        
        print("Volmouse launched successfully")
    }
    
    func applicationWillTerminate(_ notification: Notification) {
        // Clean up resources
        eventMonitor?.stopMonitoring()
        volumeController?.stopObservingVolumeChanges()
        volumeController?.stopObservingDeviceChanges()
        
        print("Volmouse terminating")
    }
    
    // MARK: - Private Methods
    
    private func setupComponents() {
        // Initialize PreferencesManager
        preferencesManager = PreferencesManager.shared
        
        // Initialize VolumeController
        volumeController = VolumeController()
        volumeController.delegate = self
        
        // Initialize MenuBarUI
        menuBarUI = MenuBarUI()
        menuBarUI.delegate = self
        
        // Initialize EventMonitor
        eventMonitor = EventMonitor()
        eventMonitor.delegate = self
        
        // Set up initial volume display
        let currentVolume = volumeController.getCurrentVolume()
        let isMuted = volumeController.isMuted()
        menuBarUI.updateVolumeDisplay(currentVolume, isMuted: isMuted)
        
        // Load and update launch at login state
        let launchAtLoginEnabled = preferencesManager.loadLaunchAtLoginPreference()
        menuBarUI.updateLaunchAtLoginState(launchAtLoginEnabled)
        
        // Start observing volume changes
        volumeController.startObservingVolumeChanges()
    }
    
    private func checkAndRequestPermissions() {
        let hasPermission = eventMonitor.checkAccessibilityPermission()
        
        // Update menu bar UI with permission state
        menuBarUI.updateAccessibilityPermissionState(hasPermission)
        
        if hasPermission {
            // Start monitoring events
            try? eventMonitor.startMonitoring()
        } else {
            // Show permission warning in menu bar
            menuBarUI.showPermissionWarning()
            
            // Try to start monitoring (will begin polling for permission)
            try? eventMonitor.startMonitoring()
        }
    }
}

// MARK: - EventMonitorDelegate

extension AppCoordinator: EventMonitorDelegate {
    func eventMonitor(_ monitor: EventMonitor, didDetectScrollDelta delta: CGFloat, withAltKey: Bool) {
        // Convert scroll delta to volume adjustment
        // Positive delta = scroll up = increase volume
        // Negative delta = scroll down = decrease volume
        let volumeDelta = Float(delta) * 0.05  // 5% per scroll tick
        
        volumeController.adjustVolume(byDelta: volumeDelta)
    }
    
    func eventMonitor(_ monitor: EventMonitor, permissionStateDidChange granted: Bool) {
        // Update menu bar UI with new permission state
        menuBarUI.updateAccessibilityPermissionState(granted)
        
        if granted {
            // Permission was granted, hide warning and start monitoring
            menuBarUI.hidePermissionWarning()
            try? eventMonitor.startMonitoring()
        } else {
            // Permission was revoked, show warning
            menuBarUI.showPermissionWarning()
        }
    }
    
    func eventMonitor(_ monitor: EventMonitor, didFailWithError error: Error, retryAttempt: Int) {
        // Log the error - coordinator doesn't need to take action as EventMonitor handles retries
        print("EventMonitor failed after \(retryAttempt) attempts: \(error.localizedDescription)")
        
        // Optionally show an alert to the user after max retries
        if retryAttempt >= 3 {
            let alert = NSAlert()
            alert.messageText = "Event Monitoring Failed"
            alert.informativeText = "Volmouse was unable to start event monitoring. Please restart the application."
            alert.alertStyle = .warning
            alert.addButton(withTitle: "OK")
            alert.runModal()
        }
    }
}

// MARK: - VolumeControllerDelegate

extension AppCoordinator: VolumeControllerDelegate {
    func volumeController(_ controller: VolumeController, didChangeVolume volume: Float) {
        // Update menu bar UI with new volume
        let isMuted = controller.isMuted()
        menuBarUI.updateVolumeDisplay(volume, isMuted: isMuted)
    }
    
    func volumeController(_ controller: VolumeController, didChangeMuteState isMuted: Bool) {
        // Update menu bar UI with new mute state
        let volume = controller.getCurrentVolume()
        menuBarUI.updateVolumeDisplay(volume, isMuted: isMuted)
    }
}

// MARK: - MenuBarUIDelegate

extension AppCoordinator: MenuBarUIDelegate {
    func menuBarUIDidRequestQuit() {
        NSApplication.shared.terminate(nil)
    }
    
    func menuBarUIDidToggleLaunchAtLogin(_ enabled: Bool) {
        do {
            try preferencesManager.setLaunchAtLogin(enabled)
            menuBarUI.updateLaunchAtLoginState(enabled)
        } catch {
            // Show error alert
            let alert = NSAlert()
            alert.messageText = "Failed to Update Launch at Login"
            alert.informativeText = "Could not change launch at login setting: \(error.localizedDescription)"
            alert.alertStyle = .warning
            alert.addButton(withTitle: "OK")
            alert.runModal()
            
            // Revert UI state
            let currentState = preferencesManager.isLaunchAtLoginEnabled()
            menuBarUI.updateLaunchAtLoginState(currentState)
        }
    }
    
    func menuBarUIDidRequestPermissionSettings() {
        // Open System Preferences to Accessibility settings
        let prefpaneURL = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!
        NSWorkspace.shared.open(prefpaneURL)
    }
}
