import Foundation
import Sparkle

/// "Check for Updates…" through Sparkle 2. Only the menu starts a check: the background check is off
/// in Info.plist (project.yml), so nothing appears and nothing is sent without a click.
@MainActor
final class Updater {
    /// Nil in builds that must not update: Debug builds, which Sparkle would replace with the latest
    /// release, and builds without a public EdDSA key.
    private let controller: SPUStandardUpdaterController?

    init() {
        #if DEBUG
        controller = nil
        #else
        let key = Bundle.main.object(forInfoDictionaryKey: "SUPublicEDKey") as? String ?? ""
        controller = key.isEmpty ? nil : SPUStandardUpdaterController(updaterDelegate: nil, userDriverDelegate: nil)
        #endif
    }

    /// False in builds without updates, and while a check or an update is under way.
    var canCheck: Bool { controller?.updater.canCheckForUpdates ?? false }

    func checkForUpdates() { controller?.checkForUpdates(nil) }
}
