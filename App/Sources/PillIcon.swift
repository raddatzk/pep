import AppKit

/// The menu bar icon: a capsule that sleeps while speed is off and stares while it is on.
enum PillIcon {
    static func image(awake: Bool, description: String) -> NSImage {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { _ in
            NSColor.black.set()
            awake ? drawAwake() : drawAsleep()
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = description
        return image
    }

    /// A filled capsule, the eyes cut out of it, the pupils filled again.
    private static func drawAwake() {
        let pill = NSBezierPath(roundedRect: NSRect(x: 0, y: 3.2, width: 18, height: 11.6), xRadius: 5.8, yRadius: 5.8)
        pill.windingRule = .evenOdd
        for x in [5.7, 12.3] {
            for radius in [3.1, 1.5] {
                pill.appendOval(in: NSRect(x: x - radius, y: 9 - radius, width: radius * 2, height: radius * 2))
            }
        }
        pill.fill()
    }

    /// An outlined capsule with closed eyes.
    private static func drawAsleep() {
        let pill = NSBezierPath(roundedRect: NSRect(x: 0.75, y: 4, width: 16.5, height: 10), xRadius: 5, yRadius: 5)
        pill.lineWidth = 1.5
        pill.stroke()
        let eyes = NSBezierPath()
        for x in [4.2, 11.0] {
            eyes.move(to: NSPoint(x: x, y: 8.8))
            eyes.line(to: NSPoint(x: x + 2.8, y: 8.8))
        }
        eyes.lineWidth = 1.5
        eyes.lineCapStyle = .round
        eyes.stroke()
    }
}
