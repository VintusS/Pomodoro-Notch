//
//  NotchViewModel.swift
//  Pomodoro Notch
//
//  Created by Dragomir Mindrescu on 17.01.2026.
//

import Cocoa
import Combine
import SwiftUI

final class NotchViewModel: ObservableObject {
    // MARK: - Status
    
    enum Status: String, Equatable {
        case closed
        case opened
        case hovering  // Mouse is over the notch area (shows glow)
    }
    
    // MARK: - Animation
    
    let animation: Animation = .interactiveSpring(
        duration: 0.5,
        extraBounce: 0.25,
        blendDuration: 0.125
    )
    
    // MARK: - Sizing (Inline horizontal layout)
    
    let spacing: CGFloat = 16
    let notchOpenedSize: CGSize = .init(width: 600, height: 100)
    
    // MARK: - Published Properties
    
    @Published var status: Status = .closed
    @Published var deviceNotchRect: CGRect = .zero
    @Published var screenRect: CGRect = .zero
    
    // MARK: - Combine
    
    var cancellables = Set<AnyCancellable>()
    
    // MARK: - Init
    
    init() {
        setupEventMonitors()
    }
    
    deinit {
        destroy()
    }
    
    // MARK: - Computed Properties
    
    var notchOpenedRect: CGRect {
        .init(
            x: screenRect.origin.x + (screenRect.width - notchOpenedSize.width) / 2,
            y: screenRect.origin.y + screenRect.height - notchOpenedSize.height,
            width: notchOpenedSize.width,
            height: notchOpenedSize.height
        )
    }
    
    /// The hover/click detection area - covers the notch itself plus areas above and below
    /// This is narrower than full notch width to avoid intercepting menu bar clicks
    var hoverDetectionRect: CGRect {
        let width = deviceNotchRect.width * 0.8  // Slightly narrower than physical notch
        let extraBelow: CGFloat = 10  // Extension below notch
        let extraAbove: CGFloat = 10  // Extension above/into notch top
        return CGRect(
            x: deviceNotchRect.midX - width / 2,
            y: deviceNotchRect.minY - extraBelow,  // Start below the notch
            width: width,
            height: deviceNotchRect.height + extraBelow + extraAbove  // Full coverage
        )
    }
    
    // MARK: - Event Handling
    
    private func setupEventMonitors() {
        let events = EventMonitors.shared
        
        // Handle mouse clicks
        events.mouseDown
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self else { return }
                let mouseLocation = NSEvent.mouseLocation
                
                switch status {
                case .opened:
                    // Click outside closes the notch
                    if !notchOpenedRect.insetBy(dx: -10, dy: -10).contains(mouseLocation) {
                        notchClose()
                    }
                case .closed, .hovering:
                    // Click inside the hover detection area opens it
                    if hoverDetectionRect.contains(mouseLocation) {
                        notchOpen()
                    }
                }
            }
            .store(in: &cancellables)
        
        // Handle mouse movement for hover detection
        events.mouseLocation
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self else { return }
                let mouseLocation = NSEvent.mouseLocation
                let isOverDetectionArea = hoverDetectionRect.contains(mouseLocation)
                let isOverOpened = notchOpenedRect.insetBy(dx: -10, dy: -10).contains(mouseLocation)
                
                switch status {
                case .closed:
                    if isOverDetectionArea {
                        status = .hovering
                    }
                case .hovering:
                    if !isOverDetectionArea {
                        status = .closed
                    }
                case .opened:
                    // Close if mouse leaves the expanded area
                    if !isOverDetectionArea && !isOverOpened {
                        notchClose()
                    }
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Methods
    
    func notchOpen() {
        status = .opened
        NSApp.activate(ignoringOtherApps: true)
    }
    
    func notchClose() {
        status = .closed
    }
    
    func toggle() {
        if status == .opened {
            notchClose()
        } else {
            notchOpen()
        }
    }
    
    func destroy() {
        cancellables.forEach { $0.cancel() }
        cancellables.removeAll()
    }
    
    // MARK: - Preview Helper
    
    /// Creates a preview instance with mock data (no event monitors)
    static func preview(status: Status) -> NotchViewModel {
        let vm = NotchViewModel(forPreview: true)
        vm.status = status
        vm.deviceNotchRect = CGRect(x: 0, y: 0, width: 180, height: 32)
        vm.screenRect = CGRect(x: 0, y: 0, width: 1512, height: 982)
        return vm
    }
    
    /// Private initializer for previews that skips event monitor setup
    private init(forPreview: Bool) {
        // Don't setup event monitors for previews
    }
}
