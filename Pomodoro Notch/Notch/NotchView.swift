//
//  NotchView.swift
//  Pomodoro Notch
//
//  Created by Dragomir Mindrescu on 17.01.2026.
//

import SwiftUI

struct NotchView: View {
    @ObservedObject var vm: NotchViewModel
    @StateObject private var timerModel = TimerModel()
    @State private var glowPhase: CGFloat = 0
    
    // MARK: - Computed Sizes
    
    var notchSize: CGSize {
        switch vm.status {
        case .closed, .hovering:
            return CGSize(
                width: vm.deviceNotchRect.width,
                height: vm.deviceNotchRect.height
            )
        case .opened:
            return vm.notchOpenedSize
        }
    }
    
    var notchCornerRadius: CGFloat {
        switch vm.status {
        case .closed, .hovering: 10
        case .opened: 24
        }
    }
    
    // MARK: - Body
    
    var body: some View {
        ZStack(alignment: .top) {
            // Glow effect (visible during hover)
            if vm.status == .hovering {
                glowEffect
                    .transition(.opacity)
            }
            
            // Notch background shape (only visible when opened)
            if vm.status == .opened {
                notchBackground
                    .zIndex(0)
                
                expandedContent
                    .zIndex(1)
            }
        }
        .animation(vm.animation, value: vm.status)
        .preferredColorScheme(.dark)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .onAppear {
            // Start glow animation loop
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                glowPhase = 1
            }
        }
    }
    
    // MARK: - Notch Background (only for opened state)
    
    var notchBackground: some View {
        Rectangle()
            .foregroundStyle(.black)
            .mask(notchMask)
            .frame(
                width: notchSize.width + notchCornerRadius * 2,
                height: notchSize.height
            )
            .shadow(color: .black.opacity(0.5), radius: 20)
    }
    
    // MARK: - Notch Mask with Ears
    
    var notchMask: some View {
        Rectangle()
            .foregroundStyle(.black)
            .frame(width: notchSize.width, height: notchSize.height)
            .clipShape(.rect(
                bottomLeadingRadius: notchCornerRadius,
                bottomTrailingRadius: notchCornerRadius
            ))
            // Left ear
            .overlay(alignment: .topLeading) {
                notchEar(isLeft: true)
                    .offset(x: -notchCornerRadius, y: 0)
            }
            // Right ear
            .overlay(alignment: .topTrailing) {
                notchEar(isLeft: false)
                    .offset(x: notchCornerRadius, y: 0)
            }
    }
    
    func notchEar(isLeft: Bool) -> some View {
        ZStack(alignment: isLeft ? .topTrailing : .topLeading) {
            Rectangle()
                .frame(width: notchCornerRadius, height: notchCornerRadius)
                .foregroundStyle(.black)
            
            Rectangle()
                .clipShape(
                    .rect(cornerRadii: .init(
                        topLeading: isLeft ? 0 : notchCornerRadius,
                        bottomLeading: 0,
                        bottomTrailing: 0,
                        topTrailing: isLeft ? notchCornerRadius : 0
                    ))
                )
                .foregroundStyle(.white)
                .frame(width: notchCornerRadius, height: notchCornerRadius)
                .blendMode(.destinationOut)
        }
        .compositingGroup()
    }
    
    // MARK: - Glow Effect (shown on hover)
    
    var glowEffect: some View {
        VStack(spacing: 0) {
            // Position glow just below the notch
            Spacer()
                .frame(height: vm.deviceNotchRect.height - 2)
            
            // Primary glow bar
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 1.0, green: 0.4, blue: 0.3).opacity(0.7 * (0.4 + glowPhase * 0.6)),
                            Color(red: 1.0, green: 0.55, blue: 0.4).opacity(0.8 * (0.4 + glowPhase * 0.6)),
                            Color(red: 1.0, green: 0.4, blue: 0.3).opacity(0.7 * (0.4 + glowPhase * 0.6))
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: vm.deviceNotchRect.width * 0.6, height: 3)
                .blur(radius: 4)
            
            // Secondary wider glow
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 1.0, green: 0.5, blue: 0.4).opacity(0.3 * (0.3 + glowPhase * 0.7)),
                            Color(red: 1.0, green: 0.6, blue: 0.5).opacity(0.4 * (0.3 + glowPhase * 0.7)),
                            Color(red: 1.0, green: 0.5, blue: 0.4).opacity(0.3 * (0.3 + glowPhase * 0.7))
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: vm.deviceNotchRect.width * 0.8, height: 6)
                .blur(radius: 10)
                .offset(y: 4)
        }
        .allowsHitTesting(false)
    }
    
    // MARK: - Expanded Content (Inline Horizontal Layout)
    
    var expandedContent: some View {
        HStack(spacing: 20) {
            // Left side: Timer ring + time
            HStack(spacing: 12) {
                // Small circular progress
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.15), lineWidth: 4)
                    
                    Circle()
                        .trim(from: 0, to: timerModel.progress)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color(red: 1.0, green: 0.35, blue: 0.35),
                                    Color(red: 1.0, green: 0.55, blue: 0.35)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 4, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                }
                .frame(width: 40, height: 40)
                
                // Time display
                Text(timerModel.timeString)
                    .font(.system(size: 28, weight: .semibold, design: .monospaced))
                    .foregroundColor(.white)
            }
            
            // Middle: Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background track
                    Capsule()
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 6)
                    
                    // Progress fill
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 1.0, green: 0.35, blue: 0.35),
                                    Color(red: 1.0, green: 0.55, blue: 0.35)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(0, geometry.size.width * timerModel.progress), height: 6)
                }
                .frame(maxHeight: .infinity, alignment: .center)
            }
            .frame(maxWidth: .infinity)
            
            // Right side: Control buttons
            HStack(spacing: 12) {
                // Reset button
                Button(action: { timerModel.reset() }) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(.white.opacity(0.1)))
                }
                .buttonStyle(.plain)
                
                // Play/Pause button
                Button(action: { timerModel.isRunning ? timerModel.pause() : timerModel.start() }) {
                    Image(systemName: timerModel.isRunning ? "pause.fill" : "play.fill")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.black)
                        .frame(width: 44, height: 44)
                        .background(
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 1.0, green: 0.35, blue: 0.35),
                                            Color(red: 1.0, green: 0.5, blue: 0.35)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        )
                }
                .buttonStyle(.plain)
                
                // Skip button
                Button(action: { timerModel.reset() }) {
                    Image(systemName: "forward.fill")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(.white.opacity(0.1)))
                }
                .buttonStyle(.plain)
                
                // Divider
                Rectangle()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 1, height: 30)
                
                // Close button
                Button(action: { vm.notchClose() }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white.opacity(0.5))
                        .frame(width: 28, height: 28)
                        .background(Circle().fill(.white.opacity(0.1)))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .frame(width: vm.notchOpenedSize.width, height: vm.notchOpenedSize.height)
        .transition(
            .scale(scale: 0.8, anchor: .top)
            .combined(with: .opacity)
            .combined(with: .offset(y: -20))
        )
    }
}

// MARK: - Previews

#Preview("Expanded") {
    let vm = NotchViewModel.preview(status: .opened)
    return NotchView(vm: vm)
        .frame(width: 600, height: 150)
        .background(Color.gray.opacity(0.3))
}

#Preview("Hovering (Glow)") {
    let vm = NotchViewModel.preview(status: .hovering)
    return NotchView(vm: vm)
        .frame(width: 300, height: 80)
        .background(Color.gray.opacity(0.3))
}

#Preview("Closed") {
    let vm = NotchViewModel.preview(status: .closed)
    return NotchView(vm: vm)
        .frame(width: 300, height: 80)
        .background(Color.gray.opacity(0.3))
}
