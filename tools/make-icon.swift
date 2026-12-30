import AppKit
import SwiftUI

func color(_ hex: Int, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: CGFloat(hex >> 16 & 255) / 255, green: CGFloat(hex >> 8 & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: alpha)
}

func circle(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat) -> CGPath {
    CGPath(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2), transform: nil)
}

func fill(_ context: CGContext, _ path: CGPath, _ top: Int, _ bottom: Int) {
    let box = path.boundingBox
    let gradient = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: [color(top), color(bottom)] as CFArray, locations: [0, 1])!
    context.saveGState()
    context.addPath(path)
    context.clip()
    context.drawLinearGradient(gradient, start: CGPoint(x: box.midX, y: box.maxY), end: CGPoint(x: box.midX, y: box.minY), options: [])
    context.restoreGState()
}

func shadow(_ context: CGContext, _ offset: CGSize, _ blur: CGFloat, _ color: CGColor) {
    let scale = context.ctm.a
    context.setShadow(offset: CGSize(width: offset.width * scale, height: offset.height * scale), blur: blur * scale, color: color)
}

func star(_ x: CGFloat, _ y: CGFloat, _ size: CGFloat) -> CGPath {
    let path = CGMutablePath()
    let center = CGPoint(x: x, y: y)
    path.move(to: CGPoint(x: x, y: y + size))
    for point in [CGPoint(x: x + size, y: y), CGPoint(x: x, y: y - size), CGPoint(x: x - size, y: y), CGPoint(x: x, y: y + size)] {
        path.addQuadCurve(to: point, control: center)
    }
    return path
}

func draw(_ context: CGContext) {
    let tile = RoundedRectangle(cornerRadius: 185, style: .continuous).path(in: CGRect(x: 100, y: 100, width: 824, height: 824)).cgPath
    context.saveGState()
    shadow(context, CGSize(width: 0, height: -10), 24, color(0x000000, 0.35))
    context.addPath(tile)
    context.setFillColor(color(0x1B1464))
    context.fillPath()
    context.restoreGState()
    fill(context, tile, 0x5B4BDB, 0x17104F)

    let moon = circle(485, 700, 142).subtracting(circle(553, 742, 118))
    context.saveGState()
    shadow(context, .zero, 60, color(0xFFD66B, 0.55))
    context.addPath(moon)
    context.setFillColor(color(0xFFD66B))
    context.fillPath()
    context.restoreGState()
    fill(context, moon, 0xFFE9A3, 0xFFC247)

    context.setFillColor(color(0xFFFFFF, 0.95))
    for path in [star(690, 755, 44), star(275, 660, 30), star(760, 610, 24)] {
        context.addPath(path)
        context.fillPath()
    }

    context.setStrokeColor(color(0xE3DEFA))
    context.setLineWidth(46)
    context.addPath(CGPath(roundedRect: CGRect(x: 610, y: 318, width: 168, height: 150), cornerWidth: 74, cornerHeight: 74, transform: nil))
    context.strokePath()

    let cup = CGMutablePath()
    cup.move(to: CGPoint(x: 272, y: 510))
    cup.addArc(tangent1End: CGPoint(x: 272, y: 532), tangent2End: CGPoint(x: 294, y: 532), radius: 22)
    cup.addLine(to: CGPoint(x: 676, y: 532))
    cup.addArc(tangent1End: CGPoint(x: 698, y: 532), tangent2End: CGPoint(x: 698, y: 510), radius: 22)
    cup.addArc(tangent1End: CGPoint(x: 698, y: 222), tangent2End: CGPoint(x: 485, y: 222), radius: 170)
    cup.addArc(tangent1End: CGPoint(x: 272, y: 222), tangent2End: CGPoint(x: 272, y: 510), radius: 170)
    cup.closeSubpath()
    context.saveGState()
    shadow(context, CGSize(width: 0, height: -12), 30, color(0x0A0633, 0.45))
    context.addPath(cup)
    context.setFillColor(color(0xFFFFFF))
    context.fillPath()
    context.restoreGState()
    fill(context, cup, 0xFFFFFF, 0xDAD4F7)

    for x in [CGFloat(402), 568] {
        context.addPath(circle(x, 398, 50))
        context.setFillColor(color(0x1E1657))
        context.fillPath()
        context.addPath(circle(x + 16, 416, 17))
        context.setFillColor(color(0xFFFFFF))
        context.fillPath()
    }

    context.setStrokeColor(color(0x1E1657))
    context.setLineWidth(15)
    context.setLineCap(.round)
    context.move(to: CGPoint(x: 455, y: 322))
    context.addQuadCurve(to: CGPoint(x: 515, y: 322), control: CGPoint(x: 485, y: 286))
    context.strokePath()
}

let output = URL(fileURLWithPath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
for size in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let pixels = size * scale
        let context = CGContext(data: nil, width: pixels, height: pixels, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.scaleBy(x: CGFloat(pixels) / 1024, y: CGFloat(pixels) / 1024)
        draw(context)
        let png = NSBitmapImageRep(cgImage: context.makeImage()!).representation(using: .png, properties: [:])!
        try png.write(to: output.appendingPathComponent("icon_\(size)x\(size)\(scale == 2 ? "@2x" : "").png"))
    }
}
