//
//  SettingsWindowController.swift
//  Pomodoro Notch
//
//  Created by Dragomir Mindrescu on 17.01.2026.
//

import AppKit
import SwiftUI

class SettingsWindowController: NSWindowController {
    
    static let shared = SettingsWindowController()
    
    private init() {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 400, height: 350),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        
        window.title = "Pomodoro Notch Settings"
        window.center()
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: SettingsView())
        
        // Set minimum size
        window.minSize = NSSize(width: 380, height: 320)
        
        super.init(window: window)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func show() {
        window?.center()
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}
