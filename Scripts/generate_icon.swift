import AppKit
import CoreGraphics

func createIconImage(size: CGFloat) -> NSImage {
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: Int(size),
        pixelsHigh: Int(size),
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 32
    )!

    NSGraphicsContext.saveGraphicsState()
    let context = NSGraphicsContext(bitmapImageRep: rep)!
    NSGraphicsContext.current = context
    let cg = context.cgContext

    // Scale canvas to 1024x1024 coordinate space
    let scale = size / 1024.0
    cg.scaleBy(x: scale, y: scale)

    let squircleInset: CGFloat = 100.0
    let squircleSize: CGFloat = 824.0
    let cornerRadius: CGFloat = 185.0
    let squircleRect = CGRect(x: squircleInset, y: squircleInset, width: squircleSize, height: squircleSize)

    // 1. Soft Drop Shadow under the squircle tile
    cg.saveGState()
    let shadowColor = NSColor(red: 0, green: 0, blue: 0, alpha: 0.65).cgColor
    cg.setShadow(offset: CGSize(width: 0, height: -24), blur: 40, color: shadowColor)
    let shadowPath = CGPath(roundedRect: squircleRect, cornerWidth: cornerRadius, cornerHeight: cornerRadius, transform: nil)
    cg.addPath(shadowPath)
    cg.setFillColor(NSColor.black.cgColor)
    cg.fillPath()
    cg.restoreGState()

    // 2. Base Squircle Shape (Clip)
    cg.saveGState()
    let clipPath = CGPath(roundedRect: squircleRect, cornerWidth: cornerRadius, cornerHeight: cornerRadius, transform: nil)
    cg.addPath(clipPath)
    cg.clip()

    let rgbColorSpace = CGColorSpaceCreateDeviceRGB()

    // 2a. Background Deep Cosmic Night Gradient
    let bgColors = [
        NSColor(red: 0.08, green: 0.10, blue: 0.18, alpha: 1.0).cgColor, // Top cosmic navy
        NSColor(red: 0.04, green: 0.05, blue: 0.10, alpha: 1.0).cgColor, // Center deep navy
        NSColor(red: 0.02, green: 0.02, blue: 0.05, alpha: 1.0).cgColor  // Bottom obsidian
    ] as CFArray
    let bgLocations: [CGFloat] = [0.0, 0.50, 1.0]
    if let bgGradient = CGGradient(colorsSpace: rgbColorSpace, colors: bgColors, locations: bgLocations) {
        cg.drawLinearGradient(
            bgGradient,
            start: CGPoint(x: 512, y: 1024 - squircleInset),
            end: CGPoint(x: 512, y: squircleInset),
            options: []
        )
    }

    // 2b. Multi-Layer Aurora Glow (Liquid Neon Waves)
    // Cyan / Emerald upper glow
    let cyanGlowColors = [
        NSColor(red: 0.06, green: 0.75, blue: 0.95, alpha: 0.50).cgColor,
        NSColor(red: 0.06, green: 0.75, blue: 0.95, alpha: 0.0).cgColor
    ] as CFArray
    if let cyanGrad = CGGradient(colorsSpace: rgbColorSpace, colors: cyanGlowColors, locations: [0.0, 1.0]) {
        cg.saveGState()
        cg.drawRadialGradient(
            cyanGrad,
            startCenter: CGPoint(x: 360, y: 620),
            startRadius: 0,
            endCenter: CGPoint(x: 360, y: 620),
            endRadius: 360,
            options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
        )
        cg.restoreGState()
    }

    // Violet / Magenta right glow
    let violetGlowColors = [
        NSColor(red: 0.65, green: 0.28, blue: 0.98, alpha: 0.45).cgColor,
        NSColor(red: 0.65, green: 0.28, blue: 0.98, alpha: 0.0).cgColor
    ] as CFArray
    if let violetGrad = CGGradient(colorsSpace: rgbColorSpace, colors: violetGlowColors, locations: [0.0, 1.0]) {
        cg.saveGState()
        cg.drawRadialGradient(
            violetGrad,
            startCenter: CGPoint(x: 660, y: 580),
            startRadius: 0,
            endCenter: CGPoint(x: 660, y: 580),
            endRadius: 380,
            options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
        )
        cg.restoreGState()
    }

    // Warm Sunset / Flame lower-center glow
    let flameGlowColors = [
        NSColor(red: 0.98, green: 0.45, blue: 0.09, alpha: 0.40).cgColor,
        NSColor(red: 0.98, green: 0.45, blue: 0.09, alpha: 0.0).cgColor
    ] as CFArray
    if let flameGrad = CGGradient(colorsSpace: rgbColorSpace, colors: flameGlowColors, locations: [0.0, 1.0]) {
        cg.saveGState()
        cg.drawRadialGradient(
            flameGrad,
            startCenter: CGPoint(x: 512, y: 380),
            startRadius: 0,
            endCenter: CGPoint(x: 512, y: 380),
            endRadius: 340,
            options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
        )
        cg.restoreGState()
    }

    // 2c. Concentric Sound Wave & Focus Ripple Rings
    let centerPt = CGPoint(x: 512, y: 450)
    let ripples: [(CGFloat, CGFloat, CGFloat, NSColor)] = [
        (80, 0.45, 2.8, NSColor(red: 0.98, green: 0.55, blue: 0.15, alpha: 1.0)),
        (140, 0.35, 2.2, NSColor(red: 0.65, green: 0.35, blue: 0.98, alpha: 1.0)),
        (205, 0.25, 1.8, NSColor(red: 0.22, green: 0.74, blue: 0.97, alpha: 1.0)),
        (275, 0.15, 1.4, NSColor(red: 0.22, green: 0.74, blue: 0.97, alpha: 1.0)),
        (350, 0.08, 1.0, NSColor(white: 1.0, alpha: 1.0))
    ]
    for (radius, opacity, lw, color) in ripples {
        cg.saveGState()
        cg.setLineWidth(lw)
        cg.setStrokeColor(color.withAlphaComponent(opacity).cgColor)
        cg.strokeEllipse(in: CGRect(x: centerPt.x - radius, y: centerPt.y - radius, width: radius * 2, height: radius * 2))
        cg.restoreGState()
    }

    // 2d. Centerpiece: The Floating Dynamic Island Capsule (刘海灵动岛)
    let islandWidth: CGFloat = 520.0
    let islandHeight: CGFloat = 138.0
    let islandRect = CGRect(x: (1024 - islandWidth) / 2.0, y: 620, width: islandWidth, height: islandHeight)
    let islandCorner: CGFloat = 69.0 // Perfectly rounded capsule
    let islandPath = CGPath(roundedRect: islandRect, cornerWidth: islandCorner, cornerHeight: islandCorner, transform: nil)

    // Multi-color Electric Aurora Halo around the Island
    cg.saveGState()
    cg.addPath(islandPath)
    cg.setLineWidth(6.0)
    cg.setStrokeColor(NSColor(red: 0.22, green: 0.74, blue: 0.97, alpha: 0.85).cgColor)
    cg.setShadow(offset: .zero, blur: 28, color: NSColor(red: 0.22, green: 0.74, blue: 0.97, alpha: 0.95).cgColor)
    cg.strokePath()
    cg.restoreGState()

    // Second Halo Layer (Warm Orange/Magenta)
    cg.saveGState()
    cg.addPath(islandPath)
    cg.setLineWidth(3.0)
    cg.setStrokeColor(NSColor(red: 0.98, green: 0.45, blue: 0.09, alpha: 0.8).cgColor)
    cg.setShadow(offset: CGSize(width: 0, height: -6), blur: 20, color: NSColor(red: 0.98, green: 0.45, blue: 0.09, alpha: 0.75).cgColor)
    cg.strokePath()
    cg.restoreGState()

    // Island Solid Core (Deep Pitch Black with Liquid Glass Reflect)
    cg.saveGState()
    cg.addPath(islandPath)
    cg.setFillColor(NSColor(red: 0.02, green: 0.02, blue: 0.04, alpha: 0.96).cgColor)
    cg.fillPath()

    // Island Top Rim Specular Stroke
    cg.addPath(islandPath)
    cg.setLineWidth(1.8)
    cg.setStrokeColor(NSColor(white: 1.0, alpha: 0.35).cgColor)
    cg.strokePath()
    cg.restoreGState()

    // Content INSIDE the Dynamic Island:
    // 1) Left Side: Sound Spectrum Visualizer (Cyan & Emerald)
    let barHeights: [CGFloat] = [20, 42, 64, 48, 28]
    let barWidth: CGFloat = 7.0
    let barSpacing: CGFloat = 14.0
    let startBarX: CGFloat = islandRect.minX + 55.0
    let barCenterY = islandRect.midY

    for (i, h) in barHeights.enumerated() {
        let bx = startBarX + CGFloat(i) * barSpacing
        let by = barCenterY - h / 2.0
        let bRect = CGRect(x: bx, y: by, width: barWidth, height: h)
        let bPath = CGPath(roundedRect: bRect, cornerWidth: 3.5, cornerHeight: 3.5, transform: nil)
        cg.saveGState()
        cg.addPath(bPath)
        cg.setFillColor(NSColor(red: 0.22, green: 0.74, blue: 0.97, alpha: 0.95).cgColor)
        cg.setShadow(offset: .zero, blur: 8, color: NSColor(red: 0.22, green: 0.74, blue: 0.97, alpha: 0.8).cgColor)
        cg.fillPath()
        cg.restoreGState()
    }

    // 2) Center: Hardware Camera Aperture Lens
    let camCenter = CGPoint(x: islandRect.midX, y: islandRect.midY)
    cg.saveGState()
    // Outer lens ring
    cg.setFillColor(NSColor(red: 0.08, green: 0.14, blue: 0.22, alpha: 1.0).cgColor)
    cg.fillEllipse(in: CGRect(x: camCenter.x - 18, y: camCenter.y - 18, width: 36, height: 36))
    // Inner deep aperture
    cg.setFillColor(NSColor(red: 0.02, green: 0.05, blue: 0.10, alpha: 1.0).cgColor)
    cg.fillEllipse(in: CGRect(x: camCenter.x - 12, y: camCenter.y - 12, width: 24, height: 24))
    // Lens blue/cyan specular reflection
    cg.setFillColor(NSColor(red: 0.22, green: 0.74, blue: 0.97, alpha: 0.9).cgColor)
    cg.fillEllipse(in: CGRect(x: camCenter.x - 5, y: camCenter.y + 2, width: 8, height: 8))
    // Tiny white highlight dot
    cg.setFillColor(NSColor.white.cgColor)
    cg.fillEllipse(in: CGRect(x: camCenter.x - 3, y: camCenter.y + 4, width: 3, height: 3))
    cg.restoreGState()

    // 3) Right Side: Glowing Pomodoro Focus Flame / Tomato Emblem
    let flameCenter = CGPoint(x: islandRect.maxX - 80.0, y: islandRect.midY)
    cg.saveGState()
    // Tomato body / flame orb
    let flameOrb = CGRect(x: flameCenter.x - 22, y: flameCenter.y - 22, width: 44, height: 44)
    cg.setShadow(offset: .zero, blur: 14, color: NSColor(red: 0.98, green: 0.45, blue: 0.09, alpha: 0.9).cgColor)
    cg.setFillColor(NSColor(red: 0.98, green: 0.45, blue: 0.09, alpha: 1.0).cgColor)
    cg.fillEllipse(in: flameOrb)
    // Inner heart glow
    cg.setFillColor(NSColor(red: 1.0, green: 0.85, blue: 0.35, alpha: 0.95).cgColor)
    cg.fillEllipse(in: flameOrb.insetBy(dx: 9, dy: 9))
    // Green tomato leaf / sprout on top
    cg.setFillColor(NSColor(red: 0.13, green: 0.77, blue: 0.37, alpha: 1.0).cgColor)
    cg.fillEllipse(in: CGRect(x: flameCenter.x - 5, y: flameCenter.y + 14, width: 10, height: 6))
    cg.restoreGState()

    // 2e. Center Dynamic Sound Flow Ring (Below the Island)
    cg.saveGState()
    let ringRect = CGRect(x: centerPt.x - 68, y: centerPt.y - 68, width: 136, height: 136)
    cg.setLineWidth(5.0)
    cg.setStrokeColor(NSColor(red: 0.98, green: 0.55, blue: 0.15, alpha: 0.9).cgColor)
    cg.setShadow(offset: .zero, blur: 20, color: NSColor(red: 0.98, green: 0.45, blue: 0.09, alpha: 0.85).cgColor)
    cg.strokeEllipse(in: ringRect)

    // Center Core Light
    let coreRect = CGRect(x: centerPt.x - 24, y: centerPt.y - 24, width: 48, height: 48)
    cg.setFillColor(NSColor(white: 1.0, alpha: 0.95).cgColor)
    cg.setShadow(offset: .zero, blur: 24, color: NSColor(red: 0.22, green: 0.74, blue: 0.97, alpha: 1.0).cgColor)
    cg.fillEllipse(in: coreRect)
    cg.restoreGState()

    // 2f. Top Liquid Glass Specular Arc (High-end Apple Glass Sheen)
    let glossPath = CGMutablePath()
    glossPath.move(to: CGPoint(x: squircleInset, y: 1024 - squircleInset - 30))
    glossPath.addCurve(
        to: CGPoint(x: 1024 - squircleInset, y: 1024 - squircleInset - 220),
        control1: CGPoint(x: squircleInset + 220, y: 1024 - squircleInset - 20),
        control2: CGPoint(x: 1024 - squircleInset - 180, y: 1024 - squircleInset - 120)
    )
    glossPath.addLine(to: CGPoint(x: 1024 - squircleInset, y: 1024 - squircleInset))
    glossPath.addLine(to: CGPoint(x: squircleInset, y: 1024 - squircleInset))
    glossPath.closeSubpath()

    let glossColors = [
        NSColor(white: 1.0, alpha: 0.22).cgColor,
        NSColor(white: 1.0, alpha: 0.0).cgColor
    ] as CFArray
    if let glossGradient = CGGradient(colorsSpace: rgbColorSpace, colors: glossColors, locations: [0.0, 1.0]) {
        cg.saveGState()
        cg.addPath(glossPath)
        cg.clip()
        cg.drawLinearGradient(
            glossGradient,
            start: CGPoint(x: 512, y: 1024 - squircleInset),
            end: CGPoint(x: 512, y: 1024 - squircleInset - 240),
            options: []
        )
        cg.restoreGState()
    }

    // 2g. Apple Specular Rim Stroke (1.5pt crisp continuous border)
    cg.saveGState()
    cg.addPath(clipPath)
    cg.setLineWidth(2.5)
    let rimColors = [
        NSColor(white: 1.0, alpha: 0.45).cgColor,
        NSColor(white: 1.0, alpha: 0.08).cgColor
    ] as CFArray
    if let rimGradient = CGGradient(colorsSpace: rgbColorSpace, colors: rimColors, locations: [0.0, 1.0]) {
        cg.replacePathWithStrokedPath()
        cg.clip()
        cg.drawLinearGradient(
            rimGradient,
            start: CGPoint(x: 512, y: 1024 - squircleInset),
            end: CGPoint(x: 512, y: squircleInset),
            options: []
        )
    }
    cg.restoreGState()

    cg.restoreGState() // End squircle clip

    NSGraphicsContext.restoreGraphicsState()

    let img = NSImage(size: NSSize(width: size, height: size))
    img.addRepresentation(rep)
    return img
}

func savePNG(image: NSImage, to path: String) {
    guard let tiff = image.tiffRepresentation,
          let rep = NSBitmapImageRep(data: tiff),
          let png = rep.representation(using: .png, properties: [:]) else {
        print("Failed to encode PNG for \(path)")
        return
    }
    try? png.write(to: URL(fileURLWithPath: path))
}

let fm = FileManager.default
let scriptDir = URL(fileURLWithPath: CommandLine.arguments[0]).deletingLastPathComponent().path
let projectDir = URL(fileURLWithPath: scriptDir).deletingLastPathComponent().path
let iconsetDir = "\(projectDir)/build/AppIcon.iconset"
let icnsPath = "\(projectDir)/build/AppIcon.icns"
let resourcesIcnsPath = "\(projectDir)/Resources/AppIcon.icns"

try? fm.createDirectory(atPath: iconsetDir, withIntermediateDirectories: true)
try? fm.createDirectory(atPath: "\(projectDir)/Resources", withIntermediateDirectories: true)

let sizes: [(String, CGFloat)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024)
]

print("🎨 Generating AuraNotch Retina AppIcon sizes...")
for (name, size) in sizes {
    let img = createIconImage(size: size)
    savePNG(image: img, to: "\(iconsetDir)/\(name)")
}

print("📦 Packaging AppIcon.icns using iconutil...")
let task = Process()
task.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
task.arguments = ["-c", "icns", iconsetDir, "-o", icnsPath]
try? task.run()
task.waitUntilExit()

if fm.fileExists(atPath: icnsPath) {
    try? fm.removeItem(atPath: resourcesIcnsPath)
    try? fm.copyItem(atPath: icnsPath, toPath: resourcesIcnsPath)
    print("✅ AppIcon.icns successfully generated and copied to Resources!")
} else {
    print("❌ Failed to generate AppIcon.icns")
}
