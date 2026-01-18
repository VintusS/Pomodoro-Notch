//
//  SettingsView.swift
//  Pomodoro Notch
//
//  Created by Dragomir Mindrescu on 17.01.2026.
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject private var settings = SettingsModel.shared
    @State private var isAccessibilityEnabled = AccessibilityHelper.isAccessibilityEnabled
    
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
            
            // MARK: - Break Management Section
            Section {
                Toggle("Auto-start break when work ends", isOn: $settings.autoStartBreak)
                Toggle("Auto-start work when break ends", isOn: $settings.autoStartWork)
                
                Picker("Break Mode", selection: Binding(
                    get: { settings.breakMode },
                    set: { newValue in
                        settings.breakMode = newValue
                        // Request permission when enabling space switching
                        if newValue == .spaceSwitch || newValue == .both {
                            isAccessibilityEnabled = AccessibilityHelper.requestAccessibilityPermission()
                        }
                    }
                )) {
                    ForEach(BreakMode.allCases) { mode in
                        Text(mode.title).tag(mode)
                    }
                }
                
                // Show space selectors when space switching is enabled
                if settings.shouldSwitchSpace {
                    Stepper(value: $settings.workSpaceNumber, in: 1...9) {
                        HStack {
                            Text("Work Desktop")
                            Spacer()
                            Text("Desktop \(settings.workSpaceNumber)")
                                .foregroundColor(.secondary)
                                .monospacedDigit()
                        }
                    }
                    
                    Stepper(value: $settings.breakSpaceNumber, in: 1...9) {
                        HStack {
                            Text("Break Desktop")
                            Spacer()
                            Text("Desktop \(settings.breakSpaceNumber)")
                                .foregroundColor(.secondary)
                                .monospacedDigit()
                        }
                    }
                    
                    // Accessibility permission status
                    HStack {
                        if isAccessibilityEnabled {
                            Label("Accessibility Enabled", systemImage: "checkmark.circle.fill")
                                .foregroundColor(.green)
                        } else {
                            Label("Accessibility Required", systemImage: "exclamationmark.triangle.fill")
                                .foregroundColor(.secondary)
                            Spacer()
                            Button("Open Settings") {
                                AccessibilityHelper.openAccessibilitySettings()
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.small)
                        }
                    }
                    .font(.callout)
                    
                    if !isAccessibilityEnabled {
                        Button("Check Permission") {
                            isAccessibilityEnabled = AccessibilityHelper.isAccessibilityEnabled
                        }
                        .font(.caption)
                        .foregroundColor(.secondary)
                    }
                }
                // Buttons for keyboard shortcuts and testing
                if settings.shouldSwitchSpace && isAccessibilityEnabled {
                    HStack {
                        Button {
                            AccessibilityHelper.openKeyboardShortcutsSettings()
                        } label: {
                            HStack {
                                Image(systemName: "keyboard")
                                Text("Enable Shortcuts")
                            }
                        }
                        
                        Spacer()
                        
                        Button {
                            testSpaceSwitch()
                        } label: {
                            HStack {
                                Image(systemName: "play.circle")
                                Text("Test Switch")
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .font(.callout)
                }
            } header: {
                Label("Break Management", systemImage: "cup.and.saucer")
            } footer: {
                VStack(alignment: .leading, spacing: 4) {
                    Text(settings.breakMode.description)
                    if settings.shouldSwitchSpace {
                        Text("Enable shortcuts: System Settings → Keyboard → Keyboard Shortcuts → Mission Control → Switch to Desktop 1, 2, etc.")
                    }
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
            
            // MARK: - Reset & Quit Section
            Section {
                Button(action: {
                    settings.resetToDefaults()
                }) {
                    HStack {
                        Spacer()
                        Text("Reset to Defaults")
                            .foregroundColor(.orange)
                        Spacer()
                    }
                }
                .buttonStyle(.plain)
                
                Button(action: {
                    NSApplication.shared.terminate(nil)
                }) {
                    HStack {
                        Spacer()
                        Text("Quit Pomodoro Notch")
                            .foregroundColor(.red)
                        Spacer()
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .formStyle(.grouped)
        .frame(minWidth: 380, minHeight: 520)
        .onAppear {
            isAccessibilityEnabled = AccessibilityHelper.isAccessibilityEnabled
        }
    }
    
    // MARK: - Helper Functions
    
    private func testSpaceSwitch() {
        // Test by switching to break space, then back to work space after 2 seconds
        let breakSpace = settings.breakSpaceNumber
        let workSpace = settings.workSpaceNumber
        
        // Switch to break space
        BreakManager.shared.switchToSpace(breakSpace)
        
        // Switch back after 2 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            BreakManager.shared.switchToSpace(workSpace)
        }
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
        .frame(width: 400, height: 450)
}
