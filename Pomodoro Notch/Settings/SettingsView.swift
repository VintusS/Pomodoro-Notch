//
//  SettingsView.swift
//  Pomodoro Notch
//
//  Created by Dragomir Mindrescu on 17.01.2026.
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject private var settings = SettingsModel.shared
    
    var body: some View {
        Form {
            // MARK: - Timer Durations Section
            Section {
                durationStepper(
                    title: "Work Duration",
                    value: $settings.workDuration,
                    range: 1...60,
                    unit: "minutes"
                )
                
                durationStepper(
                    title: "Short Break",
                    value: $settings.shortBreakDuration,
                    range: 1...30,
                    unit: "minutes"
                )
                
                durationStepper(
                    title: "Long Break",
                    value: $settings.longBreakDuration,
                    range: 5...60,
                    unit: "minutes"
                )
            } header: {
                Label("Timer Durations", systemImage: "timer")
            }
            
            // MARK: - Sessions Section
            Section {
                Stepper(
                    value: $settings.sessionsBeforeLongBreak,
                    in: 2...10
                ) {
                    HStack {
                        Text("Sessions before long break")
                        Spacer()
                        Text("\(settings.sessionsBeforeLongBreak)")
                            .foregroundColor(.secondary)
                            .monospacedDigit()
                    }
                }
            } header: {
                Label("Sessions", systemImage: "repeat")
            }
            
            // MARK: - Notifications Section
            Section {
                Toggle("Sound Effects", isOn: $settings.soundEnabled)
                Toggle("Notifications", isOn: $settings.notificationsEnabled)
            } header: {
                Label("Notifications", systemImage: "bell")
            }
            
            // MARK: - Reset Section
            Section {
                Button(action: {
                    settings.resetToDefaults()
                }) {
                    HStack {
                        Spacer()
                        Text("Reset to Defaults")
                            .foregroundColor(.red)
                        Spacer()
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .formStyle(.grouped)
        .frame(minWidth: 380, minHeight: 320)
    }
    
    // MARK: - Helper Views
    
    private func durationStepper(
        title: String,
        value: Binding<Int>,
        range: ClosedRange<Int>,
        unit: String
    ) -> some View {
        Stepper(value: value, in: range) {
            HStack {
                Text(title)
                Spacer()
                Text("\(value.wrappedValue) \(unit)")
                    .foregroundColor(.secondary)
                    .monospacedDigit()
            }
        }
    }
}

// MARK: - Previews

#Preview {
    SettingsView()
        .frame(width: 400, height: 350)
}
