//
//  Logger.swift
//  Volmouse
//
//  Created on 2024
//  Copyright © 2024. All rights reserved.
//

import Foundation
import os.log

class Logger {
    static let shared = Logger()
    
    private let log = OSLog(subsystem: "com.volmouse.app", category: "general")
    
    private init() {}
    
    // Implementation will be added in Task 9
    
    func debug(_ message: String, component: String = "") {
        os_log(.debug, log: log, "%{public}@: %{public}@", component, message)
    }
    
    func info(_ message: String, component: String = "") {
        os_log(.info, log: log, "%{public}@: %{public}@", component, message)
    }
    
    func warning(_ message: String, component: String = "") {
        os_log(.default, log: log, "%{public}@: %{public}@", component, message)
    }
    
    func error(_ message: String, component: String = "") {
        os_log(.error, log: log, "%{public}@: %{public}@", component, message)
    }
}
