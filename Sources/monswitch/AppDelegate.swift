import AppKit
import CoreGraphics

// MARK: - AppDelegate

/// Menu-bar only: one action to cycle identical monitors through the next layout permutation.
final class AppDelegate: NSObject, NSApplicationDelegate {

    private var statusItem: NSStatusItem!
    private var menu: NSMenu!

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        buildMenu()

        DisplayManager.shared.onStatusChange = { [weak self] message in
            self?.statusItem.button?.toolTip = message
        }
    }

    private func buildMenu() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem.button {
            let image =
                NSImage(systemSymbolName: "display.2", accessibilityDescription: "Monswitch")
                ?? NSImage(systemSymbolName: "display", accessibilityDescription: "Monswitch")
            image?.isTemplate = true
            button.image = image
            if image == nil {
                button.title = "⊞"
            }
        }

        menu = NSMenu(title: "Monswitch")
        let switchItem = NSMenuItem(
            title: "Switch Positions",
            action: #selector(switchPositions),
            keyEquivalent: ""
        )
        switchItem.target = self
        menu.addItem(switchItem)

        statusItem.menu = menu
    }

    @objc private func switchPositions() {
        DisplayManager.shared.rotateArrangementByCyclicPermutation()
    }
}
