import AppKit
import ServiceManagement

/// The whole interface: a click toggles, a right click opens the menu (docs/VISION.md).
@MainActor
final class StatusItemController: NSObject {
    private let keepAwake = KeepAwake()
    private let updater = Updater()
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

    override init() {
        super.init()
        item.button?.target = self
        item.button?.action = #selector(clicked)
        item.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])
        showState()
    }

    @objc private func clicked() {
        let event = NSApp.currentEvent
        if event?.type == .rightMouseUp || event?.modifierFlags.contains(.control) == true {
            // With a menu set, every click would open it: attach it for this one click only.
            item.menu = makeMenu()
            item.button?.performClick(nil)
            item.menu = nil
        } else {
            let wasOn = keepAwake.isOn
            keepAwake.toggle()
            if keepAwake.isOn == wasOn { NSSound.beep() }
            showState()
        }
    }

    private func showState() {
        let isOn = keepAwake.isOn
        let text = isOn ? String(localized: "Keeping your Mac awake") : String(localized: "Your Mac can sleep")
        item.button?.image = NSImage(
            systemSymbolName: isOn ? "gauge.with.dots.needle.100percent" : "gauge.with.dots.needle.0percent",
            accessibilityDescription: text
        )
        item.button?.appearsDisabled = !isOn
        item.button?.toolTip = text
    }

    // MARK: - Menu

    private func makeMenu() -> NSMenu {
        let menu = NSMenu()
        let login = NSMenuItem(title: String(localized: "Open at Login"), action: #selector(toggleLogin), keyEquivalent: "")
        login.target = self
        login.state = SMAppService.mainApp.status == .enabled ? .on : .off
        menu.addItem(login)
        let update = NSMenuItem(title: String(localized: "Check for Updates…"), action: #selector(checkForUpdates), keyEquivalent: "")
        update.target = self
        // The menu enables items by their action: no action while there is nothing to check with.
        if !updater.canCheck { update.action = nil }
        menu.addItem(update)
        menu.addItem(.separator())
        let quit = NSMenuItem(title: String(localized: "Quit speed"), action: #selector(NSApplication.terminate), keyEquivalent: "q")
        quit.target = NSApp
        menu.addItem(quit)
        return menu
    }

    @objc private func checkForUpdates() { updater.checkForUpdates() }

    @objc private func toggleLogin() {
        let service = SMAppService.mainApp
        do {
            if service.status == .enabled { try service.unregister() } else { try service.register() }
        } catch where service.status != .requiresApproval {
            NSApp.activate()
            NSAlert(error: error).runModal()
        } catch {}
        // Blocked in System Settings: only the user can allow it again, there.
        if service.status == .requiresApproval { SMAppService.openSystemSettingsLoginItems() }
    }
}
