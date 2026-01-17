//
//  SettingsModel.swift
//  Pomodoro Notch
//
//  Created by Dragomir Mindrescu on 17.01.2026.
//

import Foundation
import SwiftUI
import Combine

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
    
    // MARK: - Reset to Defaults
    
    func resetToDefaults() {
        workDuration = 25
        shortBreakDuration = 5
        longBreakDuration = 15
        sessionsBeforeLongBreak = 4
        soundEnabled = true
        notificationsEnabled = true
    }
    
    private init() {}
}
