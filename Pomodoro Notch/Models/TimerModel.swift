//
//  TimerModel.swift
//  Pomodoro Notch
//
//  Created by Dragomir Mindrescu on 17.01.2026.
//

import Foundation
import Combine
import AppKit

final class TimerModel: ObservableObject {
    static let shared = TimerModel()
    
    @Published var timeRemaining: TimeInterval
    @Published var isRunning: Bool = false
    @Published var currentSession: Int = 1
    @Published var isBreak: Bool = false
    
    private var timer: Timer?
    private var cancellables = Set<AnyCancellable>()
    private let settings = SettingsModel.shared
    
    var totalTime: TimeInterval {
        if isBreak {
            let isLongBreak = currentSession > settings.sessionsBeforeLongBreak
            return isLongBreak ? settings.longBreakDurationSeconds : settings.shortBreakDurationSeconds
        }
        return settings.workDurationSeconds
    }
    
    var progress: Double {
        return timeRemaining / totalTime
    }
    
    var timeString: String {
        let minutes = Int(timeRemaining) / 60
        let seconds = Int(timeRemaining) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    private init() {
        timeRemaining = SettingsModel.shared.workDurationSeconds
        
        // Subscribe to settings changes to update timer when not running
        settings.objectWillChange
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self = self, !self.isRunning else { return }
                self.timeRemaining = self.totalTime
            }
            .store(in: &cancellables)
    }
    
    func start() {
        guard !isRunning else { return }
        isRunning = true
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                if self.timeRemaining > 0 {
                    self.timeRemaining -= 1
                } else {
                    self.timerCompleted()
                }
            }
        }
    }
    
    func pause() {
        isRunning = false
        timer?.invalidate()
        timer = nil
    }
    
    func reset() {
        pause()
        timeRemaining = totalTime
    }
    
    func skip() {
        timerCompleted()
    }
    
    private func timerCompleted() {
        pause()
        
        // Play sound if enabled
        if settings.soundEnabled {
            NSSound.beep()
        }
        
        // Send notification if enabled
        if settings.notificationsEnabled {
            sendNotification()
        }
        
        // Determine if we're transitioning to break or work
        let wasBreak = isBreak
        
        // Switch between work and break
        if isBreak {
            isBreak = false
            currentSession += 1
            if currentSession > settings.sessionsBeforeLongBreak {
                currentSession = 1
            }
        } else {
            isBreak = true
        }
        
        timeRemaining = totalTime
        
        // Auto-start next session if enabled
        if wasBreak && settings.autoStartWork {
            // Was break, now work - auto-start work
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                self?.start()
            }
        } else if !wasBreak && settings.autoStartBreak {
            // Was work, now break - auto-start break
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                self?.start()
            }
        }
    }
    
    private func sendNotification() {
        let notification = NSUserNotification()
        notification.title = "Pomodoro Notch"
        notification.informativeText = isBreak ? "Break time is over! Back to work." : "Great job! Time for a break."
        notification.soundName = NSUserNotificationDefaultSoundName
        NSUserNotificationCenter.default.deliver(notification)
    }
    
    deinit {
        timer?.invalidate()
    }
}
