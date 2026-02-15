//
//  VolumeState.swift
//  Volmouse
//
//  Created on 2024
//  Copyright © 2024. All rights reserved.
//

import Foundation

struct VolumeState {
    let level: Float        // 0.0 to 1.0
    let isMuted: Bool
    let deviceName: String
    
    var percentage: Int {
        return Int(level * 100)
    }
}
