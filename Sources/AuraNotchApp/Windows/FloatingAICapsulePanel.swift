import AppKit
import SwiftUI
import Combine
import AuraNotchCore

@MainActor
public final class FloatingAICapsulePanel: NSPanel {
    public override var canBecomeKey: Bool { true }
    public override var canBecomeMain: Bool { false }
}

@MainActor
public final class FloatingAICapsuleController {
    private let store: AuraNotchStore
    private var panel: FloatingAICapsulePanel?
    private var cancellables = Set<AnyCancellable>()
    private var globalKeyMonitor: Any?
    private var localKeyMonitor: Any?

    public init(store: AuraNotchStore) {
        self.store = store
        setupCapsulePanel()
        setupHotkeyMonitors()
        bindVisibility()
    }

    private func setupCapsulePanel() {
        let screenFrame = (NSScreen.main ?? NSScreen.screens.first)?.frame ?? NSRect(x: 0, y: 0, width: 1512, height: 982)
        let width: CGFloat = 580
        let height: CGFloat = 155
        let rect = NSRect(
            x: screenFrame.midX - width / 2,
            y: screenFrame.maxY - 260,
            width: width,
            height: height
        )

        let p = FloatingAICapsulePanel(
            contentRect: rect,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        p.isFloatingPanel = true
        p.level = .floating
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        p.isOpaque = false
        p.backgroundColor = .clear
        p.hasShadow = false
        p.isMovableByWindowBackground = true
        p.appearance = NSAppearance(named: .darkAqua)

        let host = NSHostingView(rootView: FloatingAICapsuleView(store: store))
        p.contentView = host
        self.panel = p
    }

    private func bindVisibility() {
        store.$isFloatingAICapsuleVisible
            .receive(on: RunLoop.main)
            .sink { [weak self] visible in
                guard let self, let panel = self.panel else { return }
                if visible {
                    panel.makeKeyAndOrderFront(nil)
                } else {
                    panel.orderOut(nil)
                }
            }
            .store(in: &cancellables)
    }

    /// Registers Option + 1 (Floating AI Capsule) and Option + `/~ (Notch Island Expand/Collapse) hotkeys.
    private func setupHotkeyMonitors() {
        localKeyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self else { return event }
            if self.handleKeyEvent(event) {
                return nil
            }
            return event
        }

        globalKeyMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
            Task { @MainActor in
                _ = self?.handleKeyEvent(event)
            }
        }
    }

    @discardableResult
    private func handleKeyEvent(_ event: NSEvent) -> Bool {
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        let hasOption = flags.contains(.option)
        let hasCommand = flags.contains(.command)
        let hasControl = flags.contains(.control)

        if store.settings.enableOption1FloatingCapsule,
           HotkeyMatcher.matchesOption1(
               keyCode: event.keyCode,
               hasOption: hasOption,
               hasCommand: hasCommand,
               hasControl: hasControl,
               charactersIgnoringModifiers: event.charactersIgnoringModifiers
           ) {
            store.isFloatingAICapsuleVisible.toggle()
            return true
        }

        if store.settings.enableOptionTildeNotchToggle,
           HotkeyMatcher.matchesOptionTilde(
               keyCode: event.keyCode,
               hasOption: hasOption,
               hasCommand: hasCommand,
               hasControl: hasControl,
               charactersIgnoringModifiers: event.charactersIgnoringModifiers
           ) {
            if store.isExpanded {
                store.isPinnedExpanded = false
                store.collapseIslandIfNotPinned()
            } else {
                store.expandIsland()
            }
            return true
        }

        return false
    }
}
