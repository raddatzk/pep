import IOKit.pwr_mgt

/// Keeps the display and the Mac from sleeping while on, with the power assertion `caffeinate -d`
/// uses. macOS drops the assertion by itself when the process ends.
@MainActor
final class KeepAwake {
    private var assertion: IOPMAssertionID?

    var isOn: Bool { assertion != nil }

    func perform(_ command: Command) {
        switch command {
        case .on: set(true)
        case .off: set(false)
        case .toggle: set(!isOn)
        }
    }

    /// Stays off if macOS refuses the assertion.
    private func set(_ on: Bool) {
        guard on != isOn else { return }
        if let assertion {
            IOPMAssertionRelease(assertion)
            self.assertion = nil
        } else {
            var id = IOPMAssertionID(0)
            let result = IOPMAssertionCreateWithName(
                kIOPMAssertPreventUserIdleDisplaySleep as CFString,
                IOPMAssertionLevel(kIOPMAssertionLevelOn),
                "pep keeps the Mac awake" as CFString,
                &id
            )
            if result == kIOReturnSuccess { assertion = id }
        }
    }
}
