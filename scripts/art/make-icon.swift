// Draws a placeholder app icon as a 1024×1024 PNG: the app's initial on a
// gradient tile. Replace the drawing in `drawSymbol` with the app's own artwork
// (or swap in a designed 1024×1024 PNG and skip this script).
// Usage: swift scripts/art/make-icon.swift <AppName> out.png
import AppKit

// Tile colors, top-left to bottom-right.
let tileColors: [UInt32] = [0x4C7DFF, 0x2B3FC4, 0x1B1F7A]

let appName = CommandLine.arguments[1]
let out = CommandLine.arguments[2]
let size: CGFloat = 1024

func color(_ hex: UInt32, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(
        srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
        green: CGFloat((hex >> 8) & 0xFF) / 255,
        blue: CGFloat(hex & 0xFF) / 255,
        alpha: alpha)
}

let sRGB = CGColorSpace(name: CGColorSpace.sRGB)!
let ctx = CGContext(
    data: nil, width: Int(size), height: Int(size), bitsPerComponent: 8, bytesPerRow: 0,
    space: sRGB, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!

// macOS icon grid: an 824pt rounded square centered on the 1024 canvas.
let tile = CGRect(x: 100, y: 100, width: 824, height: 824)
let tilePath = CGPath(roundedRect: tile, cornerWidth: 185, cornerHeight: 185, transform: nil)

ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -10), blur: 24, color: color(0x000000, 0.30))
ctx.addPath(tilePath)
ctx.setFillColor(color(tileColors[1]))
ctx.fillPath()
ctx.restoreGState()

ctx.saveGState()
ctx.addPath(tilePath)
ctx.clip()
let gradient = CGGradient(colorsSpace: sRGB, colors: tileColors.map { color($0) } as CFArray, locations: nil)!
ctx.drawLinearGradient(gradient, start: CGPoint(x: tile.minX, y: tile.maxY),
                       end: CGPoint(x: tile.maxX, y: tile.minY), options: [])
let glow = CGGradient(colorsSpace: sRGB, colors: [color(0xFFFFFF, 0.22), color(0xFFFFFF, 0)] as CFArray, locations: nil)!
ctx.drawRadialGradient(glow, startCenter: CGPoint(x: 260, y: 860), startRadius: 0,
                       endCenter: CGPoint(x: 260, y: 860), endRadius: 620, options: [])
drawSymbol(in: tile)
ctx.restoreGState()

/// The icon's subject. Placeholder: the app name's first letter.
func drawSymbol(in tile: CGRect) {
    let letter = String(appName.prefix(1)).uppercased()
    let text = NSAttributedString(string: letter, attributes: [
        .font: NSFont.systemFont(ofSize: 520, weight: .heavy),
        .foregroundColor: NSColor.white,
    ])
    let line = CTLineCreateWithAttributedString(text)
    let bounds = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -14), blur: 30, color: color(0x0A1440, 0.45))
    ctx.textPosition = CGPoint(x: tile.midX - bounds.midX, y: tile.midY - bounds.midY)
    CTLineDraw(line, ctx)
    ctx.restoreGState()
}

let rep = NSBitmapImageRep(cgImage: ctx.makeImage()!)
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
