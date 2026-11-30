import AppKit

enum BatteryMeterImage {
    private static let sage = NSColor(srgbRed: 0.51, green: 0.63, blue: 0.53, alpha: 1)
    private static let amber = NSColor(srgbRed: 0.72, green: 0.61, blue: 0.42, alpha: 1)
    private static let dustyRed = NSColor(srgbRed: 0.73, green: 0.50, blue: 0.48, alpha: 1)

    /// Draw the digits twice, clipped to the filled and empty parts, so even
    /// a boundary through the middle of a digit keeps both halves legible.
    static func make(percent: Int, showsPercentage: Bool) -> NSImage {
        NSImage(size: NSSize(width: 32, height: 16), flipped: false) { _ in
            let body = NSRect(x: 0.5, y: 1.5, width: 28, height: 13)
            let shell = NSBezierPath(roundedRect: body, xRadius: 3, yRadius: 3)
            let outline = NSColor(white: 0.80, alpha: 1)
            outline.setFill()
            NSBezierPath(roundedRect: NSRect(x: 29.5, y: 5.5, width: 2, height: 5),
                         xRadius: 1, yRadius: 1).fill()
            NSColor(white: 0.14, alpha: 1).setFill()
            shell.fill()

            let text = "\(percent)%" as NSString
            let font = NSFont.monospacedDigitSystemFont(ofSize: 9, weight: .bold)
            func digits(_ color: NSColor) {
                guard showsPercentage else { return }
                let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color]
                let size = text.size(withAttributes: attrs)
                text.draw(at: NSPoint(x: body.midX - size.width / 2, y: body.midY - size.height / 2),
                          withAttributes: attrs)
            }
            digits(.white)
            NSGraphicsContext.saveGraphicsState()
            shell.addClip()
            NSBezierPath(rect: NSRect(x: body.minX, y: body.minY,
                                      width: body.width * CGFloat(percent) / 100, height: body.height)).addClip()
            let color = percent <= 10 ? dustyRed : percent <= 20 ? amber : sage
            color.setFill()
            shell.fill()
            digits(.black)
            NSGraphicsContext.restoreGraphicsState()
            outline.setStroke()
            shell.lineWidth = 1
            shell.stroke()
            return true
        }
    }
}
