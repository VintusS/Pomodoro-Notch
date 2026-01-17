//
//  NotchWindowController.swift
//  Pomodoro Notch
//
//  Created by Dragomir Mindrescu on 17.01.2026.
//

import AppKit
import SwiftUI
import Combine

private let notchHeight: CGFloat = 250

class NotchWindowController: NSWindowController {
    var vm: NotchViewModel?
    weak var screen: NSScreen?
    private var cancellables = Set<AnyCancellable>()
    
    init(window: NSWindow, screen: NSScreen) {
        self.screen = screen
        super.init(window: window)
        
        var notchSize = screen.notchSize
        
        let vm = NotchViewModel()
        self.vm = vm
        contentViewController = NotchViewController(vm)
        
        // Fallback for non-notch Macs
        if notchSize == .zero {
            notchSize = .init(width: 180, height: 32)
        }
        
        vm.deviceNotchRect = CGRect(
            x: screen.frame.origin.x + (screen.frame.width - notchSize.width) / 2,
            y: screen.frame.origin.y + screen.frame.height - notchSize.height,
            width: notchSize.width,
            height: notchSize.height
        )
        
        vm.screenRect = screen.frame
        
        window.makeKeyAndOrderFront(nil)
        
        // Observe status changes to enable/disable mouse events
        vm.$status
            .receive(on: DispatchQueue.main)
            .sink { [weak self] status in
                self?.handleStatusChange(status)
            }
            .store(in: &cancellables)
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }
    
    convenience init(screen: NSScreen) {
        let window = NotchWindow(
            contentRect: screen.frame,
            styleMask: [.borderless, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        self.init(window: window, screen: screen)
        
        let topRect = CGRect(
            x: screen.frame.origin.x,
            y: screen.frame.origin.y + screen.frame.height - notchHeight,
            width: screen.frame.width,
            height: notchHeight
        )
        window.setFrameOrigin(topRect.origin)
        window.setContentSize(topRect.size)
    }
    
    convenience init() {
        let screen = NSScreen.builtIn ?? NSScreen.main ?? NSScreen.screens[0]
        self.init(screen: screen)
    }
    
    deinit {
        vm?.destroy()
        cancellables.removeAll()
    }
    
    func toggleExpanded() {
        vm?.toggle()
    }
    
    private func handleStatusChange(_ status: NotchViewModel.Status) {
        guard let notchWindow = window as? NotchWindow else { return }
        
        switch status {
        case .opened:
            // Enable mouse events so buttons can be clicked
            notchWindow.setMouseEventsEnabled(true)
        case .closed, .hovering:
            // Disable mouse events so clicks pass through to other apps
            notchWindow.setMouseEventsEnabled(false)
        }
    }
}

// MARK: - NotchViewController

class NotchViewController: NSHostingController<NotchView> {
    init(_ vm: NotchViewModel) {
        super.init(rootView: NotchView(vm: vm))
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }
}
