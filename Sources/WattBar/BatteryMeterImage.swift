import AppKit

struct BatteryMeterImage: Equatable {
    let percent: Int
    let text: String?

    private static let sage = NSColor(srgbRed: 0.51, green: 0.63, blue: 0.53, alpha: 1)
    private static let amber = NSColor(srgbRed: 0.72, green: 0.61, blue: 0.42, alpha: 1)
    private static let dustyRed = NSColor(srgbRed: 0.73, green: 0.50, blue: 0.48, alpha: 1)

    /// Draw the digits twice, clipped to the filled and empty parts, so even
    /// a boundary through the middle of a digit keeps both halves legible.
    func makeImage() -> NSImage {
        let font = NSFont.monospacedDigitSystemFont(ofSize: 9, weight: .bold)
        let textSize = text.map { ($0 as NSString).size(withAttributes: [.font: font]) } ?? .zero
        // Normal readings fit the original icon. Give longer watt labels
        // (e.g. 123.4W) enough room without shrinking the type.
        let bodyWidth = max(28, ceil(textSize.width) + 4)
        return NSImage(size: NSSize(width: bodyWidth + 4, height: 16), flipped: false) { _ in
            let body = NSRect(x: 0.5, y: 1.5, width: bodyWidth, height: 13)
            let shell = NSBezierPath(roundedRect: body, xRadius: 3, yRadius: 3)
            let outline = NSColor(white: 0.80, alpha: 1)
            outline.setFill()
            NSBezierPath(roundedRect: NSRect(x: body.maxX + 1, y: 5.5, width: 2, height: 5),
                         xRadius: 1, yRadius: 1).fill()
            NSColor(white: 0.14, alpha: 1).setFill()
            shell.fill()

            func digits(_ color: NSColor) {
                guard let text else { return }
                let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color]
                (text as NSString).draw(at: NSPoint(x: body.midX - textSize.width / 2,
                                                    y: body.midY - textSize.height / 2),
                                        withAttributes: attrs)
            }
            digits(.white)
            NSGraphicsContext.saveGraphicsState()
            shell.addClip()
            NSBezierPath(rect: NSRect(x: body.minX, y: body.minY,
                                      width: body.width * CGFloat(percent) / 100, height: body.height)).addClip()
            let color = percent <= 10 ? Self.dustyRed : percent <= 20 ? Self.amber : Self.sage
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
