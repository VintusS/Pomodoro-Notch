//
//  AccessibilityHelper.swift
//  Pomodoro Notch
//
//  Created by Dragomir Mindrescu on 17.01.2026.
//

import Foundation
import AppKit

struct AccessibilityHelper {
    
    /// Check if accessibility permissions are granted
    static var isAccessibilityEnabled: Bool {
        AXIsProcessTrusted()
    }
    
    /// Request accessibility permissions with system prompt
    /// Returns true if already granted, false if user needs to grant permission
    @discardableResult
    static func requestAccessibilityPermission() -> Bool {
        let options: NSDictionary = [
            kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true
        ]
        return AXIsProcessTrustedWithOptions(options)
    }
    
    /// Open System Settings to Accessibility pane
    static func openAccessibilitySettings() {
        // Try the new macOS Ventura+ URL first
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        } else if let url = URL(string: "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension") {
            NSWorkspace.shared.open(url)
        } else {
            // Fallback: open System Settings app
            NSWorkspace.shared.open(URL(fileURLWithPath: "/System/Applications/System Settings.app"))
        }
    }
    
    /// Open System Settings to Keyboard Shortcuts pane
    static func openKeyboardShortcutsSettings() {
        // Open keyboard shortcuts settings
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.keyboard?Shortcuts") {
            NSWorkspace.shared.open(url)
        } else {
            // Fallback: open System Settings app
            NSWorkspace.shared.open(URL(fileURLWithPath: "/System/Applications/System Settings.app"))
        }
    }
}
