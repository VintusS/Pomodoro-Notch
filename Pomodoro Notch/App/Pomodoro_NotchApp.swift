//
//  Pomodoro_NotchApp.swift
//  Pomodoro Notch
//
//  Created by Dragomir Mindrescu on 17.01.2026.
//

import SwiftUI
import AppKit

@main
struct Pomodoro_NotchApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    static private(set) var shared: AppDelegate!
    
    private var statusItem: NSStatusItem?
    private var notchWindowController: NotchWindowController?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Hide from Dock - make it a menu bar only app
        NSApp.setActivationPolicy(.accessory)
        
        AppDelegate.shared = self
        setupStatusItem()
        setupNotchWindow()
        setupBreakManager()
    }
    
    private func setupBreakManager() {
        BreakManager.shared.setup(with: TimerModel.shared)
    }
    
    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        
        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "timer", accessibilityDescription: "Pomodoro Timer")
            button.action = #selector(statusItemClicked)
            button.target = self
        }
        
        // Create right-click menu
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Toggle Timer", action: #selector(toggleTimer), keyEquivalent: "t"))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Settings...", action: #selector(openSettings), keyEquivalent: ","))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(quitApp), keyEquivalent: "q"))
        statusItem?.menu = menu
    }
    
    private func setupNotchWindow() {
        notchWindowController = NotchWindowController()
    }
    
    @objc private func statusItemClicked() {
        notchWindowController?.toggleExpanded()
    }
    
    @objc private func toggleTimer() {
        notchWindowController?.toggleExpanded()
    }
    
    @objc func openSettings() {
        SettingsWindowController.shared.show()
    }
    
    @objc private func quitApp() {
        NSApplication.shared.terminate(nil)
    }
}
