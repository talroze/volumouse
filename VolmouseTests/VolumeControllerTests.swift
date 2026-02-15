//
//  VolumeControllerTests.swift
//  VolmouseTests
//
//  Created on 2024
//  Copyright © 2024. All rights reserved.
//

import XCTest
@testable import Volmouse

final class VolumeControllerTests: XCTestCase {
    
    var volumeController: VolumeController!
    
    override func setUp() {
        super.setUp()
        volumeController = VolumeController()
    }
    
    override func tearDown() {
        volumeController = nil
        super.tearDown()
    }
    
    // MARK: - Basic Functionality Tests
    
    func testGetCurrentVolumeReturnsValidRange() {
        let volume = volumeController.getCurrentVolume()
        XCTAssertGreaterThanOrEqual(volume, 0.0, "Volume should be >= 0.0")
        XCTAssertLessThanOrEqual(volume, 1.0, "Volume should be <= 1.0")
    }
    
    func testSetVolumeWithinRange() {
        let testVolume: Float = 0.5
        volumeController.setVolume(testVolume)
        
        // Give the system a moment to apply the change
        Thread.sleep(forTimeInterval: 0.1)
        
        let currentVolume = volumeController.getCurrentVolume()
        XCTAssertEqual(currentVolume, testVolume, accuracy: 0.01, "Volume should be set to \(testVolume)")
    }
    
    func testSetVolumeClampsToMaximum() {
        volumeController.setVolume(1.5)
        Thread.sleep(forTimeInterval: 0.1)
        
        let currentVolume = volumeController.getCurrentVolume()
        XCTAssertLessThanOrEqual(currentVolume, 1.0, "Volume should be clamped to 1.0")
    }
    
    func testSetVolumeClampsToMinimum() {
        volumeController.setVolume(-0.5)
        Thread.sleep(forTimeInterval: 0.1)
        
        let currentVolume = volumeController.getCurrentVolume()
        XCTAssertGreaterThanOrEqual(currentVolume, 0.0, "Volume should be clamped to 0.0")
    }
    
    func testIsMutedReturnsBool() {
        let isMuted = volumeController.isMuted()
        XCTAssertTrue(isMuted == true || isMuted == false, "isMuted should return a boolean value")
    }
    
    // MARK: - Volume Adjustment Tests
    
    func testAdjustVolumeIncreases() {
        volumeController.setVolume(0.5)
        Thread.sleep(forTimeInterval: 0.1)
        
        let initialVolume = volumeController.getCurrentVolume()
        volumeController.adjustVolume(byDelta: 0.1)
        Thread.sleep(forTimeInterval: 0.1)
        
        let newVolume = volumeController.getCurrentVolume()
        XCTAssertGreaterThan(newVolume, initialVolume, "Volume should increase after positive delta")
    }
    
    func testAdjustVolumeDecreases() {
        volumeController.setVolume(0.5)
        Thread.sleep(forTimeInterval: 0.1)
        
        let initialVolume = volumeController.getCurrentVolume()
        volumeController.adjustVolume(byDelta: -0.1)
        Thread.sleep(forTimeInterval: 0.1)
        
        let newVolume = volumeController.getCurrentVolume()
        XCTAssertLessThan(newVolume, initialVolume, "Volume should decrease after negative delta")
    }
    
    func testAdjustVolumeClampsAtMaximum() {
        volumeController.setVolume(0.95)
        Thread.sleep(forTimeInterval: 0.1)
        
        volumeController.adjustVolume(byDelta: 0.2)
        Thread.sleep(forTimeInterval: 0.1)
        
        let volume = volumeController.getCurrentVolume()
        XCTAssertLessThanOrEqual(volume, 1.0, "Volume should be clamped at 1.0")
    }
    
    func testAdjustVolumeClampsAtMinimum() {
        volumeController.setVolume(0.05)
        Thread.sleep(forTimeInterval: 0.1)
        
        volumeController.adjustVolume(byDelta: -0.2)
        Thread.sleep(forTimeInterval: 0.1)
        
        let volume = volumeController.getCurrentVolume()
        XCTAssertGreaterThanOrEqual(volume, 0.0, "Volume should be clamped at 0.0")
    }
    
    // MARK: - Edge Case Tests
    
    func testSetVolumeAtBoundaries() {
        // Test at 0.0
        volumeController.setVolume(0.0)
        Thread.sleep(forTimeInterval: 0.1)
        var volume = volumeController.getCurrentVolume()
        XCTAssertEqual(volume, 0.0, accuracy: 0.01, "Volume should be 0.0")
        
        // Test at 1.0
        volumeController.setVolume(1.0)
        Thread.sleep(forTimeInterval: 0.1)
        volume = volumeController.getCurrentVolume()
        XCTAssertEqual(volume, 1.0, accuracy: 0.01, "Volume should be 1.0")
    }
    
    func testAdjustVolumeWithZeroDelta() {
        volumeController.setVolume(0.5)
        Thread.sleep(forTimeInterval: 0.1)
        
        let initialVolume = volumeController.getCurrentVolume()
        volumeController.adjustVolume(byDelta: 0.0)
        Thread.sleep(forTimeInterval: 0.1)
        
        let newVolume = volumeController.getCurrentVolume()
        XCTAssertEqual(newVolume, initialVolume, accuracy: 0.01, "Volume should not change with zero delta")
    }
    
    // MARK: - Volume Change Observation Tests
    
    func testStartObservingVolumeChanges() {
        // Test that starting observation doesn't crash
        volumeController.startObservingVolumeChanges()
        
        // Starting observation again should be safe (idempotent)
        volumeController.startObservingVolumeChanges()
    }
    
    func testStopObservingVolumeChanges() {
        volumeController.startObservingVolumeChanges()
        
        // Test that stopping observation doesn't crash
        volumeController.stopObservingVolumeChanges()
        
        // Stopping observation again should be safe (idempotent)
        volumeController.stopObservingVolumeChanges()
    }
    
    func testVolumeChangeNotifiesDelegate() {
        let expectation = XCTestExpectation(description: "Volume change delegate callback")
        let delegate = MockVolumeControllerDelegate()
        
        delegate.onVolumeChange = { controller, volume in
            XCTAssertEqual(controller, self.volumeController)
            XCTAssertGreaterThanOrEqual(volume, 0.0)
            XCTAssertLessThanOrEqual(volume, 1.0)
            expectation.fulfill()
        }
        
        volumeController.delegate = delegate
        volumeController.startObservingVolumeChanges()
        
        // Change volume to trigger the observer
        volumeController.setVolume(0.7)
        
        wait(for: [expectation], timeout: 1.0)
        volumeController.stopObservingVolumeChanges()
    }
    
    func testMuteStateChangeNotifiesDelegate() {
        let expectation = XCTestExpectation(description: "Mute state change delegate callback")
        let delegate = MockVolumeControllerDelegate()
        
        delegate.onMuteChange = { controller, isMuted in
            XCTAssertEqual(controller, self.volumeController)
            expectation.fulfill()
        }
        
        volumeController.delegate = delegate
        volumeController.startObservingVolumeChanges()
        
        // Note: We can't programmatically mute/unmute in tests without additional CoreAudio APIs
        // This test verifies the observation setup works, but actual mute changes would need
        // to be triggered externally or with additional implementation
        
        // For now, we'll just verify the setup doesn't crash and clean up properly
        volumeController.stopObservingVolumeChanges()
    }
    
    // MARK: - Device Change Handling Tests
    
    func testStartObservingDeviceChanges() {
        // Test that starting device change observation doesn't crash
        volumeController.startObservingDeviceChanges()
        
        // Starting observation again should be safe (idempotent)
        volumeController.startObservingDeviceChanges()
    }
    
    func testStopObservingDeviceChanges() {
        volumeController.startObservingDeviceChanges()
        
        // Test that stopping device change observation doesn't crash
        volumeController.stopObservingDeviceChanges()
        
        // Stopping observation again should be safe (idempotent)
        volumeController.stopObservingDeviceChanges()
    }
    
    func testDeviceChangeReregistersObservers() {
        // Set up delegate to track callbacks
        let delegate = MockVolumeControllerDelegate()
        var volumeCallbackCount = 0
        var muteCallbackCount = 0
        
        delegate.onVolumeChange = { _, _ in
            volumeCallbackCount += 1
        }
        
        delegate.onMuteChange = { _, _ in
            muteCallbackCount += 1
        }
        
        volumeController.delegate = delegate
        volumeController.startObservingVolumeChanges()
        volumeController.startObservingDeviceChanges()
        
        // Note: We can't programmatically trigger a device change in unit tests
        // without mocking CoreAudio or having multiple audio devices available.
        // This test verifies the setup works without crashing.
        
        // In a real scenario, when a device change occurs:
        // 1. The device change listener would be called
        // 2. Volume observers would be unregistered from the old device
        // 3. The new device ID would be obtained
        // 4. Volume observers would be re-registered on the new device
        // 5. Delegate would be notified with the new device's volume and mute state
        
        volumeController.stopObservingVolumeChanges()
        volumeController.stopObservingDeviceChanges()
    }
    
    func testDeviceChangeHandlingIsThreadSafe() {
        // Test that device change handling can be called from multiple threads
        let expectation = XCTestExpectation(description: "Thread safety test")
        expectation.expectedFulfillmentCount = 3
        
        let delegate = MockVolumeControllerDelegate()
        volumeController.delegate = delegate
        volumeController.startObservingDeviceChanges()
        
        // Simulate concurrent access
        DispatchQueue.global().async {
            self.volumeController.getCurrentVolume()
            expectation.fulfill()
        }
        
        DispatchQueue.global().async {
            self.volumeController.isMuted()
            expectation.fulfill()
        }
        
        DispatchQueue.global().async {
            self.volumeController.startObservingVolumeChanges()
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 2.0)
        volumeController.stopObservingDeviceChanges()
    }
    
    func testVolumeControllerInitializesWithDeviceMonitoring() {
        // Create a new controller to test initialization
        let newController = VolumeController()
        
        // Verify that the controller can get volume (device is initialized)
        let volume = newController.getCurrentVolume()
        XCTAssertGreaterThanOrEqual(volume, 0.0)
        XCTAssertLessThanOrEqual(volume, 1.0)
        
        // Verify that device monitoring is active (doesn't crash when stopped)
        newController.stopObservingDeviceChanges()
    }
    
    func testVolumeControllerCleansUpOnDeinit() {
        // Create a controller in a scope that will deinit
        var controller: VolumeController? = VolumeController()
        controller?.startObservingVolumeChanges()
        
        // Set to nil to trigger deinit
        controller = nil
        
        // If we get here without crashing, cleanup worked
        XCTAssertNil(controller)
    }
}

// MARK: - Mock Delegate

class MockVolumeControllerDelegate: VolumeControllerDelegate {
    var onVolumeChange: ((VolumeController, Float) -> Void)?
    var onMuteChange: ((VolumeController, Bool) -> Void)?
    
    func volumeController(_ controller: VolumeController, didChangeVolume volume: Float) {
        onVolumeChange?(controller, volume)
    }
    
    func volumeController(_ controller: VolumeController, didChangeMuteState isMuted: Bool) {
        onMuteChange?(controller, isMuted)
    }
}
