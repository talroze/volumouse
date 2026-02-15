//
//  AppPreferences.swift
//  Volmouse
//
//  Created on 2024
//  Copyright © 2024. All rights reserved.
//

import Foundation

struct AppPreferences {
    var launchAtLogin: Bool
    var scrollSensitivity: Float  // Future: adjustable sensitivity
    
    static let defaults = AppPreferences(
        launchAtLogin: false,
        scrollSensitivity: 0.05  // 5% per scroll tick
    )
}
