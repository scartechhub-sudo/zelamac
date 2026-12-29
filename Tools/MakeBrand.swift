// SPDX-License-Identifier: GPL-3.0-or-later

// Draws ZelaMac's pinwheel into the masters MakeIcon.swift reads. Run it only
// when the mark changes: swift Tools/MakeBrand.swift
import AppKit

let brand = URL(fileURLWithPath: CommandLine.arguments[0]).deletingLastPathComponent()
    .deletingLastPathComponent().appendingPathComponent("Resources/Brand")
let site = brand.deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("site")

func color(_ hex: Int) -> NSColor {
    NSColor(srgbRed: CGFloat(hex >> 16 & 255) / 255, green: CGFloat(hex >> 8 & 255) / 255,
            blue: CGFloat(hex & 255) / 255, alpha: 1)
}
func path(_ points: [(CGFloat, CGFloat)]) -> NSBezierPath {
    let path = NSBezierPath()
    path.move(to: NSPoint(x: points[0].0, y: points[0].1))
    for point in points.dropFirst() { path.line(to: NSPoint(x: point.0, y: point.1)) }
    path.close()
    return path
}
func render(_ size: Int, _ draw: () -> Void) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size, bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                               bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    draw()
    NSGraphicsContext.current = nil
    return rep.representation(using: .png, properties: [:])!
}
func turning(_ blade: () -> Void) {
    for _ in 0..<4 {
        blade()
        let turn = NSAffineTransform()
        turn.rotate(byDegrees: 90)
        turn.concat()
    }
}
func move(to x: CGFloat, _ y: CGFloat, scale: CGFloat = 1) {
    let transform = NSAffineTransform()
    transform.translateX(by: x, yBy: y)
    transform.scale(by: scale)
    transform.concat()
}

let icon = render(1024) {
    color(0x0B6E5F).setFill()
    NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 185, yRadius: 185).fill()
    move(to: 512, 512)
    turning {
        color(0xF7F4EC).setFill(); path([(0, 0), (0, 288), (144, 144)]).fill()
        color(0xA9DCCF).setFill(); path([(0, 144), (0, 288), (144, 144)]).fill()
    }
    color(0x0B6E5F).setFill(); NSBezierPath(ovalIn: NSRect(x: -62, y: -62, width: 124, height: 124)).fill()
    color(0xF2B63D).setFill(); NSBezierPath(ovalIn: NSRect(x: -44, y: -44, width: 88, height: 88)).fill()
}
let mark = render(1024) {
    move(to: 512, 512, scale: 1.7)
    color(0xF7F4EC).setFill()
    turning { path([(14, 22), (14, 288), (147, 155)]).fill() }
}
try icon.write(to: brand.appendingPathComponent("AppIcon-Default.png"))
try mark.write(to: brand.appendingPathComponent("logo.png"))
