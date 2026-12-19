import Foundation
import IOKit.pwr_mgt
import Testing

@MainActor
struct KeepAwakeTests {
    /// The display assertions macOS lists for this process, as `pmset -g assertions` would.
    private func heldAssertions() -> Int {
        var byProcess: Unmanaged<CFDictionary>?
        IOPMCopyAssertionsByProcess(&byProcess)
        let all = byProcess?.takeRetainedValue() as? [NSNumber: [[String: Any]]] ?? [:]
        let own = all[NSNumber(value: ProcessInfo.processInfo.processIdentifier)] ?? []
        return own.filter {
            $0[kIOPMAssertionTypeKey] as? String == kIOPMAssertPreventUserIdleDisplaySleep
                && $0[kIOPMAssertionNameKey] as? String == "speed keeps the Mac awake"
        }.count
    }

    @Test func startsOffAndHoldsTheAssertionOnlyWhileOn() {
        let keepAwake = KeepAwake()
        #expect(!keepAwake.isOn)
        #expect(heldAssertions() == 0)

        for _ in 1...2 {
            keepAwake.toggle()
            #expect(keepAwake.isOn)
            #expect(heldAssertions() == 1)

            keepAwake.toggle()
            #expect(!keepAwake.isOn)
            #expect(heldAssertions() == 0)
        }
    }
}
