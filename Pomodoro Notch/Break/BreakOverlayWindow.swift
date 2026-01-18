//
//  BreakOverlayWindow.swift
//  Pomodoro Notch
//
//  Created by Dragomir Mindrescu on 17.01.2026.
//

import AppKit
import SwiftUI

class BreakOverlayWindow: NSWindow {
    
    init() {
        // Get the main screen size
        let screenFrame = NSScreen.main?.frame ?? NSRect(x: 0, y: 0, width: 1920, height: 1080)
        
        super.init(
            contentRect: screenFrame,
            styleMask: [.borderless, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        
        // Configure window properties
        backgroundColor = .clear
        isOpaque = false
        hasShadow = false
        level = .screenSaver // Above everything
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        ignoresMouseEvents = false
        acceptsMouseMovedEvents = true
        
        // Make it cover all screens
        setFrame(screenFrame, display: true)
    }
    
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

class BreakOverlayWindowController: NSWindowController {
    
    private var timerModel: TimerModel
    private var onSkipBreak: (() -> Void)?
    
    init(timerModel: TimerModel, onSkipBreak: @escaping () -> Void) {
        self.timerModel = timerModel
        self.onSkipBreak = onSkipBreak
        
        let window = BreakOverlayWindow()
        super.init(window: window)
        
        let overlayView = BreakOverlayView(
            timerModel: timerModel,
            onSkip: { [weak self] in
                self?.hide()
                onSkipBreak()
            }
        )
        
        window.contentView = NSHostingView(rootView: overlayView)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func show() {
        // Update frame to cover current main screen
        if let screenFrame = NSScreen.main?.frame {
            window?.setFrame(screenFrame, display: true)
        }
        
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
    
    func hide() {
        window?.orderOut(nil)
    }
}
