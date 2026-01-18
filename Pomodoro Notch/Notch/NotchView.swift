//
//  NotchView.swift
//  Pomodoro Notch
//
//  Created by Dragomir Mindrescu on 17.01.2026.
//

import SwiftUI

struct NotchView: View {
    @ObservedObject var vm: NotchViewModel
    @ObservedObject private var timerModel = TimerModel.shared
    
    // Animation states
    @State private var wavePhase: CGFloat = 0
    @State private var pulsePhase: CGFloat = 0
    @State private var shimmerOffset: CGFloat = 0
    @State private var particlePhase: CGFloat = 0
    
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
                    .transition(.opacity.combined(with: .scale(scale: 0.8)))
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
            startAnimations()
        }
        .onChange(of: vm.status) { _, newStatus in
            if newStatus == .hovering {
                startAnimations()
            }
        }
    }
    
    private func startAnimations() {
        // Wave animation - continuous flowing
        withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
            wavePhase = 1
        }
        
        // Pulse animation - breathing effect
        withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
            pulsePhase = 1
        }
        
        // Shimmer animation - traveling highlight
        withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: false)) {
            shimmerOffset = 1
        }
        
        // Particle animation
        withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
            particlePhase = 1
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
    
    // MARK: - Epic Glow Effect
    
    var glowEffect: some View {
        let notchWidth = vm.deviceNotchRect.width
        let baseOpacity = 0.5 + pulsePhase * 0.5
        
        return ZStack {
            // Layer 1: Base ambient glow
            ambientGlow(width: notchWidth, opacity: baseOpacity)
            
            // Layer 2: Wavy aurora effect
            auroraWaves(width: notchWidth, opacity: baseOpacity)
            
            // Layer 3: Traveling shimmer
            shimmerEffect(width: notchWidth)
            
            // Layer 4: Floating particles
            floatingParticles(width: notchWidth)
            
            // Layer 5: Core bright line
            coreLine(width: notchWidth, opacity: baseOpacity)
        }
        .frame(height: 50)
        .offset(y: vm.deviceNotchRect.height - 25)
        .allowsHitTesting(false)
    }
    
    // Ambient base glow
    func ambientGlow(width: CGFloat, opacity: Double) -> some View {
        Ellipse()
            .fill(
                RadialGradient(
                    colors: [
                        Color(red: 0.2, green: 0.5, blue: 1.0).opacity(opacity * 0.6),
                        Color(red: 0.3, green: 0.7, blue: 1.0).opacity(opacity * 0.3),
                        Color.clear
                    ],
                    center: .center,
                    startRadius: 0,
                    endRadius: width * 0.5
                )
            )
            .frame(width: width * 1.2, height: 40)
            .blur(radius: 15)
    }
    
    // Aurora wave effect
    func auroraWaves(width: CGFloat, opacity: Double) -> some View {
        ZStack {
            // Wave 1 - slower, wider
            WaveShape(phase: wavePhase * .pi * 2, amplitude: 3, frequency: 2)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color(red: 0.2, green: 0.4, blue: 1.0).opacity(opacity * 0.8),
                            Color(red: 0.3, green: 0.7, blue: 1.0).opacity(opacity * 0.6),
                            Color(red: 0.4, green: 0.5, blue: 1.0).opacity(opacity * 0.8)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    lineWidth: 3
                )
                .frame(width: width * 0.7, height: 20)
                .blur(radius: 4)
            
            // Wave 2 - faster, narrower
            WaveShape(phase: wavePhase * .pi * 3 + .pi, amplitude: 2, frequency: 3)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color(red: 0.3, green: 0.6, blue: 1.0).opacity(opacity * 0.6),
                            Color(red: 0.4, green: 0.8, blue: 1.0).opacity(opacity * 0.4),
                            Color(red: 0.3, green: 0.6, blue: 1.0).opacity(opacity * 0.6)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    lineWidth: 2
                )
                .frame(width: width * 0.5, height: 15)
                .blur(radius: 3)
                .offset(y: 2)
        }
    }
    
    // Shimmer traveling effect
    func shimmerEffect(width: CGFloat) -> some View {
        // Clamp shimmer position to valid range and ensure ordered stops
        let clampedOffset = min(max(shimmerOffset, 0), 1)
        let leadEdge = max(0, clampedOffset - 0.2)
        let trailEdge = min(1, clampedOffset + 0.2)
        
        return Capsule()
            .fill(
                LinearGradient(
                    stops: [
                        .init(color: .clear, location: 0),
                        .init(color: .clear, location: leadEdge),
                        .init(color: .white.opacity(0.8), location: clampedOffset),
                        .init(color: .clear, location: trailEdge),
                        .init(color: .clear, location: 1)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(width: width * 0.6, height: 4)
            .blur(radius: 2)
    }
    
    // Floating particle dots
    func floatingParticles(width: CGFloat) -> some View {
        HStack(spacing: width * 0.08) {
            ForEach(0..<7, id: \.self) { i in
                particleDot(index: i)
            }
        }
        .offset(y: 5)
    }
    
    // Single particle dot
    func particleDot(index: Int) -> some View {
        let yOffset = sin(particlePhase * .pi * 2 + Double(index) * 0.9) * 5
        let particleOpacity = 0.4 + sin(particlePhase * .pi + Double(index) * 0.5) * 0.4
        
        let gradient = RadialGradient(
            colors: [
                Color(red: 0.4, green: 0.7, blue: 1.0).opacity(0.9),
                Color(red: 0.2, green: 0.5, blue: 1.0).opacity(0.5),
                Color.clear
            ],
            center: .center,
            startRadius: 0,
            endRadius: 4
        )
        
        return Circle()
            .fill(gradient)
            .frame(width: 6, height: 6)
            .offset(y: yOffset)
            .opacity(particleOpacity)
            .blur(radius: 1)
    }
    
    // Core bright line
    func coreLine(width: CGFloat, opacity: Double) -> some View {
        Capsule()
            .fill(
                LinearGradient(
                    colors: [
                        Color(red: 0.2, green: 0.5, blue: 1.0).opacity(0),
                        Color(red: 0.3, green: 0.6, blue: 1.0).opacity(opacity),
                        Color.white.opacity(opacity * 0.9),
                        Color(red: 0.3, green: 0.6, blue: 1.0).opacity(opacity),
                        Color(red: 0.2, green: 0.5, blue: 1.0).opacity(0)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(width: width * 0.5, height: 2)
            .shadow(color: Color(red: 0.2, green: 0.5, blue: 1.0), radius: 4)
            .shadow(color: Color(red: 0.3, green: 0.7, blue: 1.0), radius: 8)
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
                                    Color(red: 0.25, green: 0.5, blue: 1.0),
                                    Color(red: 0.4, green: 0.75, blue: 1.0)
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
                                    Color(red: 0.25, green: 0.5, blue: 1.0),
                                    Color(red: 0.4, green: 0.75, blue: 1.0)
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
                        .foregroundColor(.white)
                        .frame(width: 44, height: 44)
                        .background(
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.25, green: 0.5, blue: 1.0),
                                            Color(red: 0.4, green: 0.75, blue: 1.0)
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
                
                // Settings button
                Button(action: { AppDelegate.shared.openSettings() }) {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.5))
                        .frame(width: 28, height: 28)
                        .background(Circle().fill(.white.opacity(0.1)))
                }
                .buttonStyle(.plain)
                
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

// MARK: - Wave Shape

struct WaveShape: Shape {
    var phase: CGFloat
    var amplitude: CGFloat
    var frequency: CGFloat
    
    var animatableData: CGFloat {
        get { phase }
        set { phase = newValue }
    }
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let midY = rect.midY
        
        path.move(to: CGPoint(x: 0, y: midY))
        
        for x in stride(from: 0, through: rect.width, by: 1) {
            let relativeX = x / rect.width
            let sine = sin((relativeX * frequency * .pi * 2) + phase)
            let y = midY + sine * amplitude
            path.addLine(to: CGPoint(x: x, y: y))
        }
        
        return path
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
        .frame(width: 400, height: 120)
        .background(Color.black)
}

#Preview("Closed") {
    let vm = NotchViewModel.preview(status: .closed)
    return NotchView(vm: vm)
        .frame(width: 300, height: 80)
        .background(Color.gray.opacity(0.3))
}
