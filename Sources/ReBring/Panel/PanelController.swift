import AppKit
import SwiftUI

final class PanelController {
    private var panel: FloatingPanel?
    private let clipboardManager: ClipboardManager
    private var clickMonitor: Any?
    private var keyMonitor: Any?
    private var previousApp: NSRunningApplication?
    private let currentBundleID = Bundle.main.bundleIdentifier

    init(clipboardManager: ClipboardManager) {
        self.clipboardManager = clipboardManager
    }

    var isVisible: Bool {
        panel?.isVisible ?? false
    }

    func togglePanel() {
        if isVisible {
            hidePanel()
        } else {
            showPanel()
        }
    }

    func showPanel() {
        if panel == nil {
            createPanel()
        }

        guard let panel else { return }

        let mouseLocation = NSEvent.mouseLocation
        let panelSize = panel.frame.size

        let screen = NSScreen.screens.first(where: {
            $0.frame.contains(mouseLocation)
        }) ?? NSScreen.main ?? NSScreen.screens[0]

        var origin = NSPoint(
            x: mouseLocation.x - panelSize.width / 2,
            y: mouseLocation.y - panelSize.height - 10
        )

        let visibleFrame = screen.visibleFrame
        origin.x = max(visibleFrame.minX + 8,
                       min(origin.x, visibleFrame.maxX - panelSize.width - 8))
        origin.y = max(visibleFrame.minY + 8,
                       min(origin.y, visibleFrame.maxY - panelSize.height - 8))

        panel.setFrameOrigin(origin)
        if let frontmost = NSWorkspace.shared.frontmostApplication,
           frontmost.bundleIdentifier != currentBundleID {
            previousApp = frontmost
        }
        panel.orderFrontRegardless()

        addEventMonitors()
    }

    func hidePanel() {
        panel?.orderOut(nil)
        removeEventMonitors()
    }

    // MARK: - Selection

    private func selectItem(_ item: ClipboardItem) {
        hidePanel()
        clipboardManager.copyToClipboard(item)

        restoreFocusAndPaste()
    }

    private func restoreFocusAndPaste() {
        let frontmostPID = NSWorkspace.shared.frontmostApplication?.processIdentifier
        if let previousApp,
           frontmostPID != previousApp.processIdentifier {
            previousApp.activate(options: [])
            waitForPreviousAppAndPaste(retriesRemaining: 8)
            return
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.03) {
            self.simulatePaste()
        }
    }

    private func waitForPreviousAppAndPaste(retriesRemaining: Int) {
        guard let previousApp else {
            simulatePaste()
            return
        }

        let frontmostPID = NSWorkspace.shared.frontmostApplication?.processIdentifier
        if frontmostPID == previousApp.processIdentifier || retriesRemaining == 0 {
            simulatePaste()
            return
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
            self.waitForPreviousAppAndPaste(retriesRemaining: retriesRemaining - 1)
        }
    }

    private func simulatePaste() {
        guard AXIsProcessTrusted() else { return }

        let source = CGEventSource(stateID: .hidSystemState)
        guard let keyDown = CGEvent(keyboardEventSource: source, virtualKey: 0x09, keyDown: true),
              let keyUp = CGEvent(keyboardEventSource: source, virtualKey: 0x09, keyDown: false)
        else { return }

        keyDown.flags = .maskCommand
        keyDown.post(tap: .cghidEventTap)

        usleep(10_000) // 10ms delay between key down and up

        keyUp.flags = .maskCommand
        keyUp.post(tap: .cghidEventTap)
    }

    // MARK: - Private

    private func createPanel() {
        let panelWidth: CGFloat = 320
        let panelHeight: CGFloat = 400

        let contentRect = NSRect(x: 0, y: 0, width: panelWidth, height: panelHeight)
        let panel = FloatingPanel(contentRect: contentRect)

        panel.onDismiss = { [weak self] in
            self?.hidePanel()
        }

        let hostingView = NSHostingView(
            rootView: ClipboardHistoryView(
                manager: clipboardManager,
                onDismiss: { [weak self] in
                    self?.hidePanel()
                },
                onSelect: { [weak self] item in
                    self?.selectItem(item)
                }
            )
            .frame(width: panelWidth, height: panelHeight)
        )

        panel.contentView = hostingView
        self.panel = panel
    }

    private func addEventMonitors() {
        clickMonitor = NSEvent.addGlobalMonitorForEvents(
            matching: [.leftMouseDown, .rightMouseDown]
        ) { [weak self] _ in
            self?.hidePanel()
        }

        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            if event.keyCode == 53 { // Escape
                self?.hidePanel()
                return nil
            }
            return event
        }
    }

    private func removeEventMonitors() {
        if let monitor = clickMonitor {
            NSEvent.removeMonitor(monitor)
            clickMonitor = nil
        }
        if let monitor = keyMonitor {
            NSEvent.removeMonitor(monitor)
            keyMonitor = nil
        }
    }
}
