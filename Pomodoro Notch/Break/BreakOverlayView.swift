//
//  BreakOverlayView.swift
//  Pomodoro Notch
//
//  Created by Dragomir Mindrescu on 17.01.2026.
//

import SwiftUI

struct BreakOverlayView: View {
    @ObservedObject var timerModel: TimerModel
    var onSkip: () -> Void
    
    @State private var animationPhase: CGFloat = 0
    
    var body: some View {
        ZStack {
            // Animated gradient background
            animatedBackground
            
            // Content
            VStack(spacing: 40) {
                Spacer()
                
                // Break icon
                Image(systemName: "cup.and.saucer.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, .white.opacity(0.7)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .shadow(color: .white.opacity(0.3), radius: 20)
                
                // Title
                Text(isLongBreak ? "Long Break" : "Short Break")
                    .font(.system(size: 42, weight: .light, design: .rounded))
                    .foregroundColor(.white)
                
                // Subtitle
                Text("Take a moment to rest and recharge")
                    .font(.system(size: 18, weight: .regular))
                    .foregroundColor(.white.opacity(0.7))
                
                // Timer display
                timerDisplay
                
                // Session info
                Text("Session \(timerModel.currentSession) of \(SettingsModel.shared.sessionsBeforeLongBreak)")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.5))
                    .padding(.top, 10)
                
                Spacer()
                
                // Skip button
                Button(action: onSkip) {
                    HStack(spacing: 8) {
                        Image(systemName: "forward.fill")
                            .font(.system(size: 14))
                        Text("Skip Break")
                            .font(.system(size: 16, weight: .medium))
                    }
                    .foregroundColor(.white.opacity(0.7))
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(
                        Capsule()
                            .fill(.white.opacity(0.1))
                            .overlay(
                                Capsule()
                                    .strokeBorder(.white.opacity(0.2), lineWidth: 1)
                            )
                    )
                }
                .buttonStyle(.plain)
                .padding(.bottom, 60)
            }
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.linear(duration: 10).repeatForever(autoreverses: false)) {
                animationPhase = 1
            }
        }
    }
    
    // MARK: - Computed Properties
    
    private var isLongBreak: Bool {
        timerModel.currentSession >= SettingsModel.shared.sessionsBeforeLongBreak
    }
    
    // MARK: - Animated Background
    
    private var animatedBackground: some View {
        ZStack {
            // Base gradient
            LinearGradient(
                colors: [
                    Color(red: 0.1, green: 0.15, blue: 0.35),
                    Color(red: 0.15, green: 0.1, blue: 0.3),
                    Color(red: 0.1, green: 0.12, blue: 0.25)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            // Animated aurora effect
            GeometryReader { geometry in
                ZStack {
                    // Aurora blob 1
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color(red: 0.3, green: 0.5, blue: 0.9).opacity(0.4),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: geometry.size.width * 0.4
                            )
                        )
                        .frame(width: geometry.size.width * 0.8)
                        .offset(
                            x: sin(animationPhase * .pi * 2) * geometry.size.width * 0.2,
                            y: cos(animationPhase * .pi * 2) * geometry.size.height * 0.1 - geometry.size.height * 0.2
                        )
                    
                    // Aurora blob 2
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color(red: 0.5, green: 0.3, blue: 0.8).opacity(0.3),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: geometry.size.width * 0.5
                            )
                        )
                        .frame(width: geometry.size.width * 0.9)
                        .offset(
                            x: cos(animationPhase * .pi * 2 + 1) * geometry.size.width * 0.15,
                            y: sin(animationPhase * .pi * 2 + 1) * geometry.size.height * 0.15 + geometry.size.height * 0.2
                        )
                    
                    // Aurora blob 3
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color(red: 0.2, green: 0.6, blue: 0.8).opacity(0.25),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: geometry.size.width * 0.35
                            )
                        )
                        .frame(width: geometry.size.width * 0.6)
                        .offset(
                            x: sin(animationPhase * .pi * 2 + 2) * geometry.size.width * 0.25 + geometry.size.width * 0.2,
                            y: cos(animationPhase * .pi * 2 + 2) * geometry.size.height * 0.1
                        )
                }
                .blur(radius: 60)
            }
        }
    }
    
    // MARK: - Timer Display
    
    private var timerDisplay: some View {
        ZStack {
            // Progress ring background
            Circle()
                .stroke(Color.white.opacity(0.1), lineWidth: 8)
                .frame(width: 200, height: 200)
            
            // Progress ring
            Circle()
                .trim(from: 0, to: timerModel.progress)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color(red: 0.4, green: 0.6, blue: 1.0),
                            Color(red: 0.6, green: 0.4, blue: 0.9)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: 8, lineCap: .round)
                )
                .frame(width: 200, height: 200)
                .rotationEffect(.degrees(-90))
                .shadow(color: Color(red: 0.4, green: 0.6, blue: 1.0).opacity(0.5), radius: 10)
            
            // Time text
            Text(timerModel.timeString)
                .font(.system(size: 56, weight: .light, design: .monospaced))
                .foregroundColor(.white)
        }
    }
}

// MARK: - Preview

#Preview {
    BreakOverlayView(
        timerModel: TimerModel.shared,
        onSkip: {}
    )
}
