//
//  TimerModel.swift
//  Pomodoro Notch
//
//  Created by Dragomir Mindrescu on 17.01.2026.
//

import Foundation
import Combine

final class TimerModel: ObservableObject {
    @Published var timeRemaining: TimeInterval = 25 * 60 // 25 minutes default
    @Published var isRunning: Bool = false
    
    private var timer: Timer?
    private let totalTime: TimeInterval = 25 * 60
    
    var progress: Double {
        return timeRemaining / totalTime
    }
    
    var timeString: String {
        let minutes = Int(timeRemaining) / 60
        let seconds = Int(timeRemaining) % 60
        return String(format: "%02d:%02d", minutes, seconds)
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
    
    private func timerCompleted() {
        pause()
        // TODO: Add notification when timer completes
        reset()
    }
    
    deinit {
        timer?.invalidate()
    }
}
