//
//  VolumeController.swift
//  Volmouse
//
//  Created on 2024
//  Copyright © 2024. All rights reserved.
//

import Foundation
import CoreAudio
import os.log

protocol VolumeControllerDelegate: AnyObject {
    func volumeController(_ controller: VolumeController, didChangeVolume volume: Float)
    func volumeController(_ controller: VolumeController, didChangeMuteState isMuted: Bool)
}

class VolumeController {
    weak var delegate: VolumeControllerDelegate?
    private var audioDeviceID: AudioDeviceID = 0
    private var isObserving: Bool = false
    private var isObservingDeviceChanges: Bool = false
    private let logger = Logger(subsystem: "com.volmouse.app", category: "VolumeController")
    
    init() {
        audioDeviceID = getDefaultOutputDevice()
        startObservingDeviceChanges()
    }
    
    deinit {
        stopObservingVolumeChanges()
        stopObservingDeviceChanges()
    }
    
    // MARK: - Public Methods
    
    /// Returns the current volume level of the default output device
    /// - Returns: Volume level from 0.0 (silent) to 1.0 (maximum)
    func getCurrentVolume() -> Float {
        var volume: Float32 = 0.0
        var propertySize = UInt32(MemoryLayout<Float32>.size)
        
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyVolumeScalar,
            mScope: kAudioDevicePropertyScopeOutput,
            mElement: kAudioObjectPropertyElementMain
        )
        
        let status = AudioObjectGetPropertyData(
            audioDeviceID,
            &propertyAddress,
            0,
            nil,
            &propertySize,
            &volume
        )
        
        guard status == noErr else {
            logger.error("Failed to get current volume for device \(self.audioDeviceID): OSStatus \(status)")
            return 0.0
        }
        
        return volume
    }
    
    /// Sets the volume level of the default output device
    /// - Parameter volume: Volume level from 0.0 (silent) to 1.0 (maximum)
    func setVolume(_ volume: Float) {
        let clampedVolume = max(0.0, min(1.0, volume))
        var volumeToSet = clampedVolume
        let propertySize = UInt32(MemoryLayout<Float32>.size)
        
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyVolumeScalar,
            mScope: kAudioDevicePropertyScopeOutput,
            mElement: kAudioObjectPropertyElementMain
        )
        
        let status = AudioObjectSetPropertyData(
            audioDeviceID,
            &propertyAddress,
            0,
            nil,
            propertySize,
            &volumeToSet
        )
        
        if status != noErr {
            logger.error("Failed to set volume to \(clampedVolume) for device \(self.audioDeviceID): OSStatus \(status)")
            
            // Retry once after 100ms
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
                guard let self = self else { return }
                
                var retryVolume = clampedVolume
                let retryStatus = AudioObjectSetPropertyData(
                    self.audioDeviceID,
                    &propertyAddress,
                    0,
                    nil,
                    propertySize,
                    &retryVolume
                )
                
                if retryStatus != noErr {
                    self.logger.error("Retry failed to set volume for device \(self.audioDeviceID): OSStatus \(retryStatus)")
                } else {
                    self.logger.info("Retry succeeded to set volume for device \(self.audioDeviceID)")
                }
            }
        }
    }
    
    /// Checks if the default output device is muted
    /// - Returns: true if muted, false otherwise
    func isMuted() -> Bool {
        var muted: UInt32 = 0
        var propertySize = UInt32(MemoryLayout<UInt32>.size)
        
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyMute,
            mScope: kAudioDevicePropertyScopeOutput,
            mElement: kAudioObjectPropertyElementMain
        )
        
        let status = AudioObjectGetPropertyData(
            audioDeviceID,
            &propertyAddress,
            0,
            nil,
            &propertySize,
            &muted
        )
        
        guard status == noErr else {
            logger.error("Failed to get mute state for device \(self.audioDeviceID): OSStatus \(status)")
            return false
        }
        
        return muted != 0
    }
    
    /// Adjusts the volume by a delta value, clamping to valid range
    /// - Parameter delta: Amount to adjust volume by (positive to increase, negative to decrease)
    func adjustVolume(byDelta delta: Float) {
        let currentVolume = getCurrentVolume()
        let newVolume = currentVolume + delta
        let clampedVolume = max(0.0, min(1.0, newVolume))
        setVolume(clampedVolume)
    }
    
    func startObservingVolumeChanges() {
        guard !isObserving else { return }
        
        // Register listener for volume changes
        var volumeAddress = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyVolumeScalar,
            mScope: kAudioDevicePropertyScopeOutput,
            mElement: kAudioObjectPropertyElementMain
        )
        
        let volumeStatus = AudioObjectAddPropertyListener(
            audioDeviceID,
            &volumeAddress,
            volumePropertyListener,
            Unmanaged.passUnretained(self).toOpaque()
        )
        
        if volumeStatus != noErr {
            logger.error("Failed to register volume listener for device \(self.audioDeviceID): OSStatus \(volumeStatus)")
        } else {
            logger.info("Successfully registered volume listener for device \(self.audioDeviceID)")
        }
        
        // Register listener for mute state changes
        var muteAddress = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyMute,
            mScope: kAudioDevicePropertyScopeOutput,
            mElement: kAudioObjectPropertyElementMain
        )
        
        let muteStatus = AudioObjectAddPropertyListener(
            audioDeviceID,
            &muteAddress,
            mutePropertyListener,
            Unmanaged.passUnretained(self).toOpaque()
        )
        
        if muteStatus != noErr {
            logger.error("Failed to register mute listener for device \(self.audioDeviceID): OSStatus \(muteStatus)")
        } else {
            logger.info("Successfully registered mute listener for device \(self.audioDeviceID)")
        }
        
        // Mark as observing even if one listener fails - continue monitoring
        isObserving = true
    }
    
    func stopObservingVolumeChanges() {
        guard isObserving else { return }
        
        // Remove volume listener
        var volumeAddress = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyVolumeScalar,
            mScope: kAudioDevicePropertyScopeOutput,
            mElement: kAudioObjectPropertyElementMain
        )
        
        AudioObjectRemovePropertyListener(
            audioDeviceID,
            &volumeAddress,
            volumePropertyListener,
            Unmanaged.passUnretained(self).toOpaque()
        )
        
        // Remove mute listener
        var muteAddress = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyMute,
            mScope: kAudioDevicePropertyScopeOutput,
            mElement: kAudioObjectPropertyElementMain
        )
        
        AudioObjectRemovePropertyListener(
            audioDeviceID,
            &muteAddress,
            mutePropertyListener,
            Unmanaged.passUnretained(self).toOpaque()
        )
        
        isObserving = false
    }
    
    // MARK: - Device Change Monitoring
    
    /// Starts monitoring for audio device changes
    func startObservingDeviceChanges() {
        guard !isObservingDeviceChanges else { return }
        
        var deviceAddress = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultOutputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        
        let status = AudioObjectAddPropertyListener(
            AudioObjectID(kAudioObjectSystemObject),
            &deviceAddress,
            deviceChangePropertyListener,
            Unmanaged.passUnretained(self).toOpaque()
        )
        
        if status != noErr {
            logger.error("Failed to register device change listener: OSStatus \(status)")
        } else {
            isObservingDeviceChanges = true
            logger.info("Successfully registered device change listener")
        }
    }
    
    /// Stops monitoring for audio device changes
    func stopObservingDeviceChanges() {
        guard isObservingDeviceChanges else { return }
        
        var deviceAddress = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultOutputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        
        AudioObjectRemovePropertyListener(
            AudioObjectID(kAudioObjectSystemObject),
            &deviceAddress,
            deviceChangePropertyListener,
            Unmanaged.passUnretained(self).toOpaque()
        )
        
        isObservingDeviceChanges = false
    }
    
    /// Handles audio device changes by switching to the new default device
    fileprivate func handleDeviceChange() {
        // Stop observing the old device
        stopObservingVolumeChanges()
        
        // Get the new default device
        let newDeviceID = getDefaultOutputDevice()
        
        // Only proceed if the device actually changed
        guard newDeviceID != audioDeviceID && newDeviceID != 0 else {
            // Re-register observers if we stopped them
            if !isObserving {
                startObservingVolumeChanges()
            }
            return
        }
        
        // Update to the new device
        audioDeviceID = newDeviceID
        
        // Re-register volume observers on the new device
        startObservingVolumeChanges()
        
        // Notify delegate of the volume on the new device
        let currentVolume = getCurrentVolume()
        let currentMuteState = isMuted()
        
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.delegate?.volumeController(self, didChangeVolume: currentVolume)
            self.delegate?.volumeController(self, didChangeMuteState: currentMuteState)
        }
    }
    
    // MARK: - Private Methods
    
    /// Gets the default output audio device ID
    /// - Returns: AudioDeviceID of the default output device
    private func getDefaultOutputDevice() -> AudioDeviceID {
        var deviceID: AudioDeviceID = 0
        var propertySize = UInt32(MemoryLayout<AudioDeviceID>.size)
        
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultOutputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        
        let status = AudioObjectGetPropertyData(
            AudioObjectID(kAudioObjectSystemObject),
            &propertyAddress,
            0,
            nil,
            &propertySize,
            &deviceID
        )
        
        guard status == noErr else {
            logger.error("Failed to get default output device: OSStatus \(status)")
            return 0
        }
        
        logger.info("Got default output device: \(deviceID)")
        return deviceID
    }
}

// MARK: - Property Listener Callbacks

/// Callback function for volume property changes
private func volumePropertyListener(
    inObjectID: AudioObjectID,
    inNumberAddresses: UInt32,
    inAddresses: UnsafePointer<AudioObjectPropertyAddress>,
    inClientData: UnsafeMutableRawPointer?
) -> OSStatus {
    guard let clientData = inClientData else { return noErr }
    
    let controller = Unmanaged<VolumeController>.fromOpaque(clientData).takeUnretainedValue()
    let currentVolume = controller.getCurrentVolume()
    
    // Notify delegate on main thread
    DispatchQueue.main.async {
        controller.delegate?.volumeController(controller, didChangeVolume: currentVolume)
    }
    
    return noErr
}

/// Callback function for mute property changes
private func mutePropertyListener(
    inObjectID: AudioObjectID,
    inNumberAddresses: UInt32,
    inAddresses: UnsafePointer<AudioObjectPropertyAddress>,
    inClientData: UnsafeMutableRawPointer?
) -> OSStatus {
    guard let clientData = inClientData else { return noErr }
    
    let controller = Unmanaged<VolumeController>.fromOpaque(clientData).takeUnretainedValue()
    let isMuted = controller.isMuted()
    
    // Notify delegate on main thread
    DispatchQueue.main.async {
        controller.delegate?.volumeController(controller, didChangeMuteState: isMuted)
    }
    
    return noErr
}

/// Callback function for audio device changes
private func deviceChangePropertyListener(
    inObjectID: AudioObjectID,
    inNumberAddresses: UInt32,
    inAddresses: UnsafePointer<AudioObjectPropertyAddress>,
    inClientData: UnsafeMutableRawPointer?
) -> OSStatus {
    guard let clientData = inClientData else { return noErr }
    
    let controller = Unmanaged<VolumeController>.fromOpaque(clientData).takeUnretainedValue()
    
    // Handle device change on main thread
    DispatchQueue.main.async {
        controller.handleDeviceChange()
    }
    
    return noErr
}
