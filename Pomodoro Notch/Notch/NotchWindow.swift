//
//  NotchWindow.swift
//  Pomodoro Notch
//
//  Created by Dragomir Mindrescu on 17.01.2026.
//

import Cocoa

class NotchWindow: NSWindow {
    override init(
        contentRect: NSRect,
        styleMask: NSWindow.StyleMask,
        backing: NSWindow.BackingStoreType,
        defer flag: Bool
    ) {
        super.init(
            contentRect: contentRect,
            styleMask: styleMask,
            backing: backing,
            defer: flag
        )
        
        isOpaque = false
        alphaValue = 1
        titleVisibility = .hidden
        titlebarAppearsTransparent = true
        backgroundColor = NSColor.clear
        isMovable = false
        collectionBehavior = [
            .fullScreenAuxiliary,
            .stationary,
            .canJoinAllSpaces,
            .ignoresCycle,
        ]
        level = .statusBar + 1
        hasShadow = false
        
        // IMPORTANT: Ignore mouse events by default
        // The global event monitors handle click/hover detection
        // This prevents the window from intercepting clicks on other apps
        ignoresMouseEvents = true
        acceptsMouseMovedEvents = false
    }
    
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
    
    /// Call this to enable mouse events when the notch is expanded
    /// so that buttons inside the view can be clicked
    func setMouseEventsEnabled(_ enabled: Bool) {
        ignoresMouseEvents = !enabled
        acceptsMouseMovedEvents = enabled
    }
}
