//
//  BreakManager.swift
//  Pomodoro Notch
//
//  Created by Dragomir Mindrescu on 17.01.2026.
//

import Foundation
import Combine
import AppKit
import CoreGraphics

final class BreakManager: ObservableObject {
    static let shared = BreakManager()
    
    private let settings = SettingsModel.shared
    private var timerModel: TimerModel?
    private var cancellables = Set<AnyCancellable>()
    
    private var overlayWindowController: BreakOverlayWindowController?
    private var wasInBreak = false
    private var workSpaceBeforeBreak: Int?
    
    private init() {}
    
    // MARK: - Setup
    
    func setup(with timerModel: TimerModel) {
        self.timerModel = timerModel
        
        // Listen for break state changes
        timerModel.$isBreak
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isBreak in
                self?.handleBreakStateChange(isBreak: isBreak)
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Break State Handling
    
    private func handleBreakStateChange(isBreak: Bool) {
        if isBreak && !wasInBreak {
            // Transitioning TO break
            onBreakStarted()
        } else if !isBreak && wasInBreak {
            // Transitioning FROM break
            onBreakEnded()
        }
        wasInBreak = isBreak
    }
    
    private func onBreakStarted() {
        // Switch to break space if enabled
        if settings.shouldSwitchSpace {
            switchToSpace(settings.breakSpaceNumber)
        }
        
        // Show overlay if enabled
        if settings.shouldShowOverlay, let timerModel = timerModel {
            showBreakOverlay(timerModel: timerModel)
        }
    }
    
    private func onBreakEnded() {
        // Hide overlay
        hideBreakOverlay()
        
        // Switch back to work space if enabled
        if settings.shouldSwitchSpace {
            switchToSpace(settings.workSpaceNumber)
        }
    }
    
    // MARK: - Space Switching (using CGEvent)
    
    /// Key codes for number keys 1-9
    private let numberKeyCodes: [Int: CGKeyCode] = [
        1: 18, 2: 19, 3: 20, 4: 21, 5: 23,
        6: 22, 7: 26, 8: 28, 9: 25
    ]
    
    func switchToSpace(_ spaceNumber: Int) {
        print("🔄 Attempting to switch to Desktop \(spaceNumber)")
        
        guard let keyCode = numberKeyCodes[spaceNumber] else {
            print("❌ Invalid space number: \(spaceNumber)")
            return
        }
        
        // Check for accessibility permissions
        guard AccessibilityHelper.isAccessibilityEnabled else {
            print("❌ Accessibility not enabled - requesting permission")
            AccessibilityHelper.requestAccessibilityPermission()
            return
        }
        
        print("✅ Accessibility enabled, simulating Control+\(spaceNumber) (keyCode: \(keyCode))")
        
        // Use CGEvent to simulate Control + Number key
        let source = CGEventSource(stateID: .combinedSessionState)
        
        // Create key down event
        guard let keyDown = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: true) else {
            print("❌ Failed to create keyDown event")
            return
        }
        
        // Create key up event
        guard let keyUp = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: false) else {
            print("❌ Failed to create keyUp event")
            return
        }
        
        // Add Control modifier
        keyDown.flags = [.maskControl]
        keyUp.flags = [.maskControl]
        
        // Post the events to the HID system
        keyDown.post(tap: .cghidEventTap)
        
        // Small delay between key down and key up
        usleep(50000) // 50ms
        
        keyUp.post(tap: .cghidEventTap)
        
        print("✅ Key events posted successfully")
    }
    
    // MARK: - Break Overlay
    
    private func showBreakOverlay(timerModel: TimerModel) {
        overlayWindowController = BreakOverlayWindowController(
            timerModel: timerModel,
            onSkipBreak: { [weak self] in
                self?.skipBreak()
            }
        )
        overlayWindowController?.show()
    }
    
    private func hideBreakOverlay() {
        overlayWindowController?.hide()
        overlayWindowController = nil
    }
    
    // MARK: - Actions
    
    func skipBreak() {
        hideBreakOverlay()
        timerModel?.skip()
    }
}
