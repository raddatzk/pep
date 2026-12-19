import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: StatusItemController?

    /// Before the launch finishes: a URL that starts pep arrives ahead of `applicationDidFinishLaunching`.
    func applicationWillFinishLaunching(_ notification: Notification) {
        statusItem = StatusItemController()
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        for command in urls.compactMap(Command.init) { statusItem?.perform(command) }
    }
}
