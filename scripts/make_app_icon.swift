#!/usr/bin/env swift
// Draws the TouchPro app icon (a blue portable touchscreen) with Core Graphics and writes every size
// the macOS AppIcon set needs. Run from the repo root:
//   swift scripts/make_app_icon.swift TouchMyMac/Assets.xcassets/AppIcon.appiconset
import AppKit
import CoreGraphics

let design: CGFloat = 1024
/// Core Graphics shadows ignore the CTM, so shadow sizes are scaled by hand.
var shadowScale: CGFloat = 1
let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!

func rgb(_ hex: UInt32, _ a: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: CGFloat((hex >> 16) & 0xff) / 255, green: CGFloat((hex >> 8) & 0xff) / 255,
            blue: CGFloat(hex & 0xff) / 255, alpha: a)
}

func linear(_ ctx: CGContext, _ colors: [CGColor], from: CGPoint, to: CGPoint) {
    let gradient = CGGradient(colorsSpace: colorSpace, colors: colors as CFArray, locations: nil)!
    ctx.drawLinearGradient(gradient, start: from, end: to, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
}

/// Apple-style continuous-corner rounded rectangle (the macOS icon tile shape).
func squircle(_ rect: CGRect, radius: CGFloat = 185.4) -> CGPath {
    let r = min(radius, min(rect.width, rect.height) / 2 / 1.52866483)
    let p = CGMutablePath()
    // Each corner: its point, the direction back along the incoming edge, and along the outgoing edge.
    let corners: [(CGPoint, CGVector, CGVector)] = [
        (CGPoint(x: rect.maxX, y: rect.minY), CGVector(dx: -1, dy: 0), CGVector(dx: 0, dy: 1)),
        (CGPoint(x: rect.maxX, y: rect.maxY), CGVector(dx: 0, dy: -1), CGVector(dx: -1, dy: 0)),
        (CGPoint(x: rect.minX, y: rect.maxY), CGVector(dx: 1, dy: 0), CGVector(dx: 0, dy: -1)),
        (CGPoint(x: rect.minX, y: rect.minY), CGVector(dx: 0, dy: 1), CGVector(dx: 1, dy: 0)),
    ]
    for (i, (c, u, v)) in corners.enumerated() {
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: c.x + (u.dx * x + v.dx * y) * r, y: c.y + (u.dy * x + v.dy * y) * r)
        }
        i == 0 ? p.move(to: pt(1.52866483, 0)) : p.addLine(to: pt(1.52866483, 0))
        p.addCurve(to: pt(0.66993427, 0.06549600), control1: pt(1.08849323, 0), control2: pt(0.86840689, 0))
        p.addLine(to: pt(0.63149399, 0.07491100))
        p.addCurve(to: pt(0.07491176, 0.63149399), control1: pt(0.37282392, 0.16905899), control2: pt(0.16906013, 0.37282401))
        p.addCurve(to: pt(0, 1.52866483), control1: pt(0, 0.86840701), control2: pt(0, 1.08849299))
    }
    p.closeSubpath()
    return p
}

func drawIcon(_ ctx: CGContext) {
    let tile = CGRect(x: 100, y: 100, width: 824, height: 824)

    // The tile and its drop shadow.
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -14 * shadowScale), blur: 28 * shadowScale, color: rgb(0x000000, 0.35))
    ctx.addPath(squircle(tile)); ctx.setFillColor(rgb(0x000000)); ctx.fillPath()
    ctx.restoreGState()

    ctx.saveGState()
    ctx.addPath(squircle(tile)); ctx.clip()
    linear(ctx, [rgb(0x3E8BFF), rgb(0x0A2E9E)], from: CGPoint(x: 150, y: 924), to: CGPoint(x: 850, y: 100))

    // The portable display: white bezel and a blue screen.
    let panel = CGRect(x: 512 - 345, y: 512 - 230, width: 690, height: 460)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -16 * shadowScale), blur: 34 * shadowScale, color: rgb(0x031450, 0.5))
    ctx.setFillColor(rgb(0xF4F7FF))
    ctx.addPath(CGPath(roundedRect: panel, cornerWidth: 60, cornerHeight: 60, transform: nil)); ctx.fillPath()
    ctx.restoreGState()
    let screen = panel.insetBy(dx: 24, dy: 24)
    ctx.saveGState()
    ctx.addPath(CGPath(roundedRect: screen, cornerWidth: 38, cornerHeight: 38, transform: nil)); ctx.clip()
    linear(ctx, [rgb(0x5CC8FF), rgb(0x1E5BFF), rgb(0x0B2FA8)],
           from: CGPoint(x: screen.minX, y: screen.maxY), to: CGPoint(x: screen.maxX, y: screen.minY))
    ctx.restoreGState()

    // Soft sheen on the top of the tile.
    linear(ctx, [rgb(0xFFFFFF, 0.18), rgb(0xFFFFFF, 0)], from: CGPoint(x: 512, y: 924), to: CGPoint(x: 512, y: 560))
    ctx.restoreGState()

    // Thin highlight along the tile edge.
    ctx.addPath(squircle(tile.insetBy(dx: 1.5, dy: 1.5))); ctx.setStrokeColor(rgb(0xFFFFFF, 0.22)); ctx.setLineWidth(3); ctx.strokePath()
}

func render(pixels: Int) -> Data {
    let ctx = CGContext(data: nil, width: pixels, height: pixels, bitsPerComponent: 8, bytesPerRow: 0,
                        space: colorSpace, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    ctx.interpolationQuality = .high
    ctx.setShouldAntialias(true)
    let s = CGFloat(pixels) / design
    ctx.scaleBy(x: s, y: s)
    shadowScale = s
    drawIcon(ctx)
    let rep = NSBitmapImageRep(cgImage: ctx.makeImage()!)
    return rep.representation(using: .png, properties: [:])!
}

let out = URL(fileURLWithPath: CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : ".")
try FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
for base in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let name = scale == 1 ? "icon_\(base)x\(base).png" : "icon_\(base)x\(base)@2x.png"
        try render(pixels: base * scale).write(to: out.appendingPathComponent(name))
    }
}
print("Wrote icons to \(out.path)")
