import AppKit
import HotKey
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var hotKey: HotKey?
    private let clipboardManager = ClipboardManager()
    private var panelController: PanelController!

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        requestAccessibilityIfNeeded()
        setupStatusItem()
        setupHotKey()

        panelController = PanelController(clipboardManager: clipboardManager)
        clipboardManager.startMonitoring()
    }

    func applicationWillTerminate(_ notification: Notification) {
        clipboardManager.stopMonitoring()
    }

    // MARK: - Status Item

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

        if let button = statusItem.button {
            button.image = NSImage(
                systemSymbolName: "doc.on.clipboard",
                accessibilityDescription: "ReBring"
            )
        }

        let menu = NSMenu()
        menu.addItem(
            NSMenuItem(
                title: "Show History (Shift+Cmd+V)",
                action: #selector(showHistory),
                keyEquivalent: ""
            )
        )
        menu.addItem(NSMenuItem.separator())
        menu.addItem(
            NSMenuItem(
                title: "Clear History",
                action: #selector(clearHistory),
                keyEquivalent: ""
            )
        )
        menu.addItem(NSMenuItem.separator())
        menu.addItem(
            NSMenuItem(
                title: "Quit ReBring",
                action: #selector(quitApp),
                keyEquivalent: "q"
            )
        )

        statusItem.menu = menu
    }

    // MARK: - Accessibility

    private func requestAccessibilityIfNeeded() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
        AXIsProcessTrustedWithOptions(options as CFDictionary)
    }

    // MARK: - Global Hotkey

    private func setupHotKey() {
        hotKey = HotKey(key: .v, modifiers: [.shift, .command])
        hotKey?.keyDownHandler = { [weak self] in
            self?.panelController.togglePanel()
        }
    }

    // MARK: - Actions

    @objc private func showHistory() {
        panelController.showPanel()
    }

    @objc private func clearHistory() {
        clipboardManager.items.removeAll()
    }

    @objc private func quitApp() {
        NSApplication.shared.terminate(nil)
    }
}
