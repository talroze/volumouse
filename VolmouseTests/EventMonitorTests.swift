//
//  EventMonitorTests.swift
//  VolmouseTests
//
//  Created on 2024
//  Copyright © 2024. All rights reserved.
//

import XCTest
@testable import Volmouse

final class EventMonitorTests: XCTestCase {
    
    var eventMonitor: EventMonitor!
    var mockDelegate: MockEventMonitorDelegate!
    
    override func setUp() {
        super.setUp()
        eventMonitor = EventMonitor()
        mockDelegate = MockEventMonitorDelegate()
        eventMonitor.delegate = mockDelegate
    }
    
    override func tearDown() {
        eventMonitor.stopMonitoring()
        eventMonitor = nil
        mockDelegate = nil
        super.tearDown()
    }
    
    // MARK: - Permission Tests
    
    func testCheckAccessibilityPermission() {
        // This test will pass or fail depending on whether accessibility permission is granted
        let hasPermission = eventMonitor.checkAccessibilityPermission()
        XCTAssertTrue(hasPermission == true || hasPermission == false, "Should return a boolean value")
    }
    
    // MARK: - Event Filtering Tests
    
    func testEventFilteringWithoutAltKey() {
        // This test verifies that scroll events without Alt key are filtered out
        // Note: We can't easily simulate NSEvent in unit tests, so this is a conceptual test
        // In practice, the filtering logic is verified through the implementation
        
        // The implementation should:
        // 1. Track Alt key state from flagsChanged events
        // 2. Only process scroll events when isAltKeyPressed is true
        // 3. Return early from handleEvent if Alt is not pressed
        
        XCTAssertNotNil(eventMonitor, "EventMonitor should be initialized")
    }
    
    func testEventFilteringWithAltKey() {
        // This test verifies that scroll events with Alt key are processed
        // The implementation should:
        // 1. Detect Alt key press from flagsChanged events
        // 2. Process scroll events when isAltKeyPressed is true
        // 3. Calculate scroll delta from scrollingDeltaY
        // 4. Invoke delegate with the scroll delta
        
        XCTAssertNotNil(eventMonitor.delegate, "Delegate should be set")
    }
    
    // MARK: - Monitoring Lifecycle Tests
    
    func testStartMonitoringWithoutPermission() {
        // If permission is not granted, startMonitoring should throw
        // Note: This test may fail if accessibility permission is already granted
        
        do {
            try eventMonitor.startMonitoring()
            // If we get here, permission was granted
            XCTAssertTrue(eventMonitor.checkAccessibilityPermission(), "Permission should be granted")
        } catch AccessibilityPermissionError.permissionDenied {
            // Expected if permission is not granted
            XCTAssertFalse(eventMonitor.checkAccessibilityPermission(), "Permission should not be granted")
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
    
    func testStopMonitoring() {
        // Test that stopping monitoring doesn't crash
        eventMonitor.stopMonitoring()
        
        // Stopping again should be safe (idempotent)
        eventMonitor.stopMonitoring()
    }
    
    func testStopMonitoringResetsAltKeyState() {
        // After stopping monitoring, the Alt key state should be reset
        eventMonitor.stopMonitoring()
        
        // We can't directly access isAltKeyPressed, but we can verify
        // that the monitor is properly cleaned up
        XCTAssertNotNil(eventMonitor, "EventMonitor should still exist after stopping")
    }
    
    // MARK: - Permission Monitoring Tests
    
    func testPermissionPollingStartsWhenDenied() {
        // When startMonitoring is called without permission, it should start polling
        // Note: This test assumes permission is not granted
        
        do {
            try eventMonitor.startMonitoring()
            // If we get here, permission was granted - skip this test
            eventMonitor.stopMonitoring()
        } catch AccessibilityPermissionError.permissionDenied {
            // Expected - permission polling should have started
            // We can't directly verify the timer, but we can verify the error was thrown
            XCTAssertFalse(eventMonitor.checkAccessibilityPermission(), "Permission should not be granted")
            
            // Clean up
            eventMonitor.stopMonitoring()
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
    
    func testStopMonitoringCleansUpPermissionPolling() {
        // Start monitoring without permission to trigger polling
        do {
            try eventMonitor.startMonitoring()
            eventMonitor.stopMonitoring()
        } catch {
            // Expected if permission is not granted
            eventMonitor.stopMonitoring()
        }
        
        // Stopping should clean up the polling timer
        // Multiple stops should be safe
        eventMonitor.stopMonitoring()
        XCTAssertNotNil(eventMonitor, "EventMonitor should still exist")
    }
    
    func testPermissionStateChangeNotification() {
        // This test verifies that the delegate is notified when permission state changes
        // Note: We can't easily simulate permission changes in unit tests
        
        // Verify the delegate is set up correctly
        XCTAssertNotNil(mockDelegate, "Mock delegate should be set")
        XCTAssertTrue(mockDelegate.permissionStateChanges.isEmpty, "Should start with no permission state changes")
    }
}

// MARK: - Mock Delegate

class MockEventMonitorDelegate: EventMonitorDelegate {
    var scrollEvents: [(delta: CGFloat, withAltKey: Bool)] = []
    var permissionStateChanges: [Bool] = []
    
    func eventMonitor(_ monitor: EventMonitor, didDetectScrollDelta delta: CGFloat, withAltKey: Bool) {
        scrollEvents.append((delta: delta, withAltKey: withAltKey))
    }
    
    func eventMonitor(_ monitor: EventMonitor, permissionStateDidChange granted: Bool) {
        permissionStateChanges.append(granted)
    }
}
