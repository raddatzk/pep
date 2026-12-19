import Foundation

/// What other apps can ask for: `pep://on`, `pep://off` and `pep://toggle`. Anything else is ignored.
enum Command: String {
    case on, off, toggle

    init?(_ url: URL) {
        guard url.scheme?.lowercased() == "pep", ["", "/"].contains(url.path()),
              let name = url.host()?.lowercased() else { return nil }
        self.init(rawValue: name)
    }
}
