//
//  PreferencesManager.swift
//  Volmouse
//
//  Created on 2024
//  Copyright © 2024. All rights reserved.
//

import Foundation
import ServiceManagement

class PreferencesManager {
    static let shared = PreferencesManager()
    
    private let launchAtLoginKey = "launchAtLogin"
    private let defaults = UserDefaults.standard
    
    private init() {}
    
    // MARK: - UserDefaults Methods
    
    /// Checks if launch at login is enabled
    /// - Returns: true if launch at login is enabled, false otherwise
    func isLaunchAtLoginEnabled() -> Bool {
        return defaults.bool(forKey: launchAtLoginKey)
    }
    
    /// Saves the launch at login preference to UserDefaults
    /// - Parameter enabled: true to enable launch at login, false to disable
    func saveLaunchAtLoginPreference(_ enabled: Bool) {
        defaults.set(enabled, forKey: launchAtLoginKey)
    }
    
    /// Loads the launch at login preference from UserDefaults
    /// - Returns: The saved preference, or false if not set (default value)
    func loadLaunchAtLoginPreference() -> Bool {
        // UserDefaults.bool returns false if the key doesn't exist, which is our desired default
        return defaults.bool(forKey: launchAtLoginKey)
    }
    
    // MARK: - Launch Agent Configuration
    
    /// Sets the launch at login state using Service Management framework
    /// - Parameter enabled: true to enable launch at login, false to disable
    /// - Throws: LaunchAtLoginError if the operation fails
    func setLaunchAtLogin(_ enabled: Bool) throws {
        if #available(macOS 13.0, *) {
            // Use SMAppService for macOS 13+
            let service = SMAppService.mainApp
            
            if enabled {
                // Register the app to launch at login
                if service.status == .notRegistered {
                    try service.register()
                }
            } else {
                // Unregister the app from launching at login
                if service.status == .enabled {
                    try service.unregister()
                }
            }
        } else {
            // Fallback for macOS 12 and earlier
            let bundleIdentifier = Bundle.main.bundleIdentifier ?? "com.volmouse.app"
            let success = SMLoginItemSetEnabled(bundleIdentifier as CFString, enabled)
            
            if !success {
                throw LaunchAtLoginError.failedToSetLoginItem
            }
        }
        
        // Save preference to UserDefaults
        saveLaunchAtLoginPreference(enabled)
    }
}

// MARK: - Errors

enum LaunchAtLoginError: Error {
    case failedToSetLoginItem
    
    var localizedDescription: String {
        switch self {
        case .failedToSetLoginItem:
            return "Failed to set launch at login preference"
        }
    }
}
