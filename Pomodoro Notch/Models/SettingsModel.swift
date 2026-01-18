//
//  SettingsModel.swift
//  Pomodoro Notch
//
//  Created by Dragomir Mindrescu on 17.01.2026.
//

import Foundation
import SwiftUI
import Combine

// MARK: - Break Mode Enum

enum BreakMode: Int, CaseIterable, Identifiable {
    case none = 0
    case spaceSwitch = 1
    case overlay = 2
    case both = 3
    
    var id: Int { rawValue }
    
    var title: String {
        switch self {
        case .none: return "None"
        case .spaceSwitch: return "Switch Space"
        case .overlay: return "Break Overlay"
        case .both: return "Both"
        }
    }
    
    var description: String {
        switch self {
        case .none: return "No automatic action"
        case .spaceSwitch: return "Switch to a different desktop"
        case .overlay: return "Show fullscreen break screen"
        case .both: return "Switch space and show overlay"
        }
    }
}

final class SettingsModel: ObservableObject {
    static let shared = SettingsModel()
    
    // MARK: - Timer Durations (stored in minutes)
    
    @AppStorage("workDuration") var workDuration: Int = 25 {
        didSet { objectWillChange.send() }
    }
    
    @AppStorage("shortBreakDuration") var shortBreakDuration: Int = 5 {
        didSet { objectWillChange.send() }
    }
    
    @AppStorage("longBreakDuration") var longBreakDuration: Int = 15 {
        didSet { objectWillChange.send() }
    }
    
    // MARK: - Session Configuration
    
    @AppStorage("sessionsBeforeLongBreak") var sessionsBeforeLongBreak: Int = 4 {
        didSet { objectWillChange.send() }
    }
    
    // MARK: - Sound & Notifications
    
    @AppStorage("soundEnabled") var soundEnabled: Bool = true {
        didSet { objectWillChange.send() }
    }
    
    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = true {
        didSet { objectWillChange.send() }
    }
    
    // MARK: - Break Management
    
    @AppStorage("autoStartBreak") var autoStartBreak: Bool = false {
        didSet { objectWillChange.send() }
    }
    
    @AppStorage("autoStartWork") var autoStartWork: Bool = false {
        didSet { objectWillChange.send() }
    }
    
    @AppStorage("breakModeRaw") private var breakModeRaw: Int = 0 {
        didSet { objectWillChange.send() }
    }
    
    var breakMode: BreakMode {
        get { BreakMode(rawValue: breakModeRaw) ?? .none }
        set { breakModeRaw = newValue.rawValue }
    }
    
    @AppStorage("workSpaceNumber") var workSpaceNumber: Int = 1 {
        didSet { objectWillChange.send() }
    }
    
    @AppStorage("breakSpaceNumber") var breakSpaceNumber: Int = 2 {
        didSet { objectWillChange.send() }
    }
    
    // MARK: - Computed Properties (in seconds for TimerModel)
    
    var workDurationSeconds: TimeInterval {
        TimeInterval(workDuration * 60)
    }
    
    var shortBreakDurationSeconds: TimeInterval {
        TimeInterval(shortBreakDuration * 60)
    }
    
    var longBreakDurationSeconds: TimeInterval {
        TimeInterval(longBreakDuration * 60)
    }
    
    // MARK: - Break Mode Helpers
    
    var shouldSwitchSpace: Bool {
        breakMode == .spaceSwitch || breakMode == .both
    }
    
    var shouldShowOverlay: Bool {
        breakMode == .overlay || breakMode == .both
    }
    
    // MARK: - Reset to Defaults
    
    func resetToDefaults() {
        workDuration = 25
        shortBreakDuration = 5
        longBreakDuration = 15
        sessionsBeforeLongBreak = 4
        soundEnabled = true
        notificationsEnabled = true
        autoStartBreak = false
        autoStartWork = false
        breakModeRaw = 0
        workSpaceNumber = 1
        breakSpaceNumber = 2
    }
    
    private init() {}
}
