//
//  EventMonitor.swift
//  Volmouse
//
//  Created on 2024
//  Copyright © 2024. All rights reserved.
//

import Cocoa
import os.log

protocol EventMonitorDelegate: AnyObject {
    func eventMonitor(_ monitor: EventMonitor, didDetectScrollDelta delta: CGFloat, withAltKey: Bool)
    func eventMonitor(_ monitor: EventMonitor, permissionStateDidChange granted: Bool)
    func eventMonitor(_ monitor: EventMonitor, didFailWithError error: Error, retryAttempt: Int)
}

class EventMonitor {
    weak var delegate: EventMonitorDelegate?
    private var globalMonitor: Any?
    private var isAltKeyPressed: Bool = false
    private var permissionPollingTimer: Timer?
    private var lastPermissionState: Bool = false
    private var retryAttempt: Int = 0
    private let maxRetryAttempts: Int = 3
    private let logger = Logger(subsystem: "com.volmouse.app", category: "EventMonitor")
    
    func checkAccessibilityPermission() -> Bool {
        return AXIsProcessTrusted()
    }
    
    func startMonitoring() throws {
        let hasPermission = checkAccessibilityPermission()
        lastPermissionState = hasPermission
        
        guard hasPermission else {
            // Start polling for permission changes when initially denied
            startPermissionPolling()
            logger.warning("Accessibility permission denied, starting permission polling")
            throw AccessibilityPermissionError.permissionDenied
        }
        
        do {
            // Monitor scroll wheel events
            globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.scrollWheel, .flagsChanged]) { [weak self] event in
                self?.handleEventSafely(event)
            }
            
            // Reset retry attempt on successful start
            retryAttempt = 0
            logger.info("Event monitoring started successfully")
        } catch {
            logger.error("Failed to start event monitoring: \(error.localizedDescription)")
            
            // Attempt reinitialization with exponential backoff
            attemptReinitialization()
            throw error
        }
    }
    
    func stopMonitoring() {
        // Clean up event monitor
        if let monitor = globalMonitor {
            NSEvent.removeMonitor(monitor)
            globalMonitor = nil
            logger.info("Event monitoring stopped")
        }
        
        // Clean up permission polling timer
        stopPermissionPolling()
        
        // Reset state
        isAltKeyPressed = false
        retryAttempt = 0
    }
    
    // MARK: - Error Handling and Retry Logic
    
    private func attemptReinitialization() {
        guard retryAttempt < maxRetryAttempts else {
            logger.error("Max retry attempts (\(self.maxRetryAttempts)) reached, notifying coordinator")
            delegate?.eventMonitor(self, didFailWithError: EventMonitorError.maxRetriesExceeded, retryAttempt: retryAttempt)
            return
        }
        
        retryAttempt += 1
        
        // Exponential backoff: 1s, 2s, 4s
        let delay = pow(2.0, Double(retryAttempt - 1))
        logger.info("Attempting reinitialization in \(delay) seconds (attempt \(self.retryAttempt)/\(self.maxRetryAttempts))")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            guard let self = self else { return }
            
            do {
                try self.startMonitoring()
                self.logger.info("Reinitialization successful on attempt \(self.retryAttempt)")
            } catch {
                self.logger.error("Reinitialization failed on attempt \(self.retryAttempt): \(error.localizedDescription)")
                self.attemptReinitialization()
            }
        }
    }
    
    private func handleEventSafely(_ event: NSEvent) {
        do {
            try handleEvent(event)
        } catch {
            logger.error("Error handling event: \(error.localizedDescription)")
            // Continue monitoring even after errors
        }
    }
    
    // MARK: - Permission Monitoring
    
    private func startPermissionPolling() {
        // Poll permission state every 5 seconds when initially denied
        permissionPollingTimer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { [weak self] _ in
            self?.checkPermissionStateChange()
        }
    }
    
    private func stopPermissionPolling() {
        permissionPollingTimer?.invalidate()
        permissionPollingTimer = nil
    }
    
    private func checkPermissionStateChange() {
        let currentPermissionState = checkAccessibilityPermission()
        
        // Notify coordinator when permission state changes
        if currentPermissionState != lastPermissionState {
            lastPermissionState = currentPermissionState
            delegate?.eventMonitor(self, permissionStateDidChange: currentPermissionState)
            
            // If permission was granted, stop polling and try to start monitoring
            if currentPermissionState {
                stopPermissionPolling()
                try? startMonitoring()
            }
        }
    }
    
    private func handleEvent(_ event: NSEvent) throws {
        switch event.type {
        case .flagsChanged:
            // Track Alt key state
            isAltKeyPressed = event.modifierFlags.contains(.option)
            
        case .scrollWheel:
            // Filter: Only process scroll events when Alt is held
            guard isAltKeyPressed else {
                return
            }
            
            // Calculate scroll delta from scrollingDeltaY
            // This handles both trackpad and mouse scroll events
            let scrollDelta = event.scrollingDeltaY
            
            // Only invoke delegate for Alt+scroll combinations
            delegate?.eventMonitor(self, didDetectScrollDelta: scrollDelta, withAltKey: true)
            
        default:
            break
        }
    }
}

enum AccessibilityPermissionError: Error {
    case permissionDenied
    
    var localizedDescription: String {
        switch self {
        case .permissionDenied:
            return "Accessibility permission is required to monitor global events"
        }
    }
}

enum EventMonitorError: Error {
    case maxRetriesExceeded
    
    var localizedDescription: String {
        switch self {
        case .maxRetriesExceeded:
            return "Failed to initialize event monitoring after maximum retry attempts"
        }
    }
}
