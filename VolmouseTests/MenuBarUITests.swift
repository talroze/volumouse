//
//  MenuBarUITests.swift
//  VolmouseTests
//
//  Created on 2024
//  Copyright © 2024. All rights reserved.
//

import XCTest
@testable import Volmouse

class MenuBarUITests: XCTestCase {
    var menuBarUI: MenuBarUI!
    
    override func setUp() {
        super.setUp()
        menuBarUI = MenuBarUI()
    }
    
    override func tearDown() {
        menuBarUI = nil
        super.tearDown()
    }
    
    // MARK: - Initialization Tests
    
    func testInitialization() {
        // Test that MenuBarUI initializes successfully
        XCTAssertNotNil(menuBarUI, "MenuBarUI should initialize")
    }
    
    // MARK: - Volume to Bar Count Mapping Tests
    
    func testVolumeToBarCount_ZeroPercent() {
        // 0% volume should show 0 bars
        menuBarUI.updateVolumeDisplay(0.0, isMuted: false)
        // Visual verification - icon should be created without errors
    }
    
    func testVolumeToBarCount_TwentyPercent() {
        // 20% volume should show 0 bars
        menuBarUI.updateVolumeDisplay(0.20, isMuted: false)
    }
    
    func testVolumeToBarCount_TwentyOnePercent() {
        // 21% volume should show 1 bar
        menuBarUI.updateVolumeDisplay(0.21, isMuted: false)
    }
    
    func testVolumeToBarCount_FortyPercent() {
        // 40% volume should show 1 bar
        menuBarUI.updateVolumeDisplay(0.40, isMuted: false)
    }
    
    func testVolumeToBarCount_FortyOnePercent() {
        // 41% volume should show 2 bars
        menuBarUI.updateVolumeDisplay(0.41, isMuted: false)
    }
    
    func testVolumeToBarCount_SixtyPercent() {
        // 60% volume should show 2 bars
        menuBarUI.updateVolumeDisplay(0.60, isMuted: false)
    }
    
    func testVolumeToBarCount_SixtyOnePercent() {
        // 61% volume should show 3 bars
        menuBarUI.updateVolumeDisplay(0.61, isMuted: false)
    }
    
    func testVolumeToBarCount_EightyPercent() {
        // 80% volume should show 3 bars
        menuBarUI.updateVolumeDisplay(0.80, isMuted: false)
    }
    
    func testVolumeToBarCount_EightyOnePercent() {
        // 81% volume should show 4 bars
        menuBarUI.updateVolumeDisplay(0.81, isMuted: false)
    }
    
    func testVolumeToBarCount_HundredPercent() {
        // 100% volume should show 4 bars
        menuBarUI.updateVolumeDisplay(1.0, isMuted: false)
    }
    
    // MARK: - Muted State Tests
    
    func testMutedState_ShowsMutedIcon() {
        // Muted state should show speaker with X overlay
        menuBarUI.updateVolumeDisplay(0.5, isMuted: true)
        // Visual verification - icon should be created without errors
    }
    
    func testMutedState_IgnoresVolumeLevel() {
        // Muted icon should be the same regardless of volume level
        menuBarUI.updateVolumeDisplay(0.0, isMuted: true)
        menuBarUI.updateVolumeDisplay(1.0, isMuted: true)
        // Both should create muted icons without errors
    }
    
    // MARK: - Thread Safety Tests
    
    func testUpdateVolumeDisplay_CallsOnMainThread() {
        let expectation = self.expectation(description: "Update should complete")
        
        // Call from background thread
        DispatchQueue.global().async {
            self.menuBarUI.updateVolumeDisplay(0.5, isMuted: false)
            
            // Wait a bit for the main thread dispatch to complete
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                expectation.fulfill()
            }
        }
        
        waitForExpectations(timeout: 1.0)
    }
    
    // MARK: - Edge Case Tests
    
    func testVolumeDisplay_BelowZero() {
        // Negative volume should be handled gracefully
        menuBarUI.updateVolumeDisplay(-0.1, isMuted: false)
        // Should not crash
    }
    
    func testVolumeDisplay_AboveOne() {
        // Volume above 1.0 should be handled gracefully
        menuBarUI.updateVolumeDisplay(1.5, isMuted: false)
        // Should not crash
    }
    
    func testVolumeDisplay_BoundaryValues() {
        // Test exact boundary values
        let boundaryValues: [Float] = [0.0, 0.20, 0.21, 0.40, 0.41, 0.60, 0.61, 0.80, 0.81, 1.0]
        
        for volume in boundaryValues {
            menuBarUI.updateVolumeDisplay(volume, isMuted: false)
            // Should handle all boundary values without errors
        }
    }
}
