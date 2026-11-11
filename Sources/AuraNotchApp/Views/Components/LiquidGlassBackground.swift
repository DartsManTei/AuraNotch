import SwiftUI
import AppKit
import AuraNotchCore

public extension Color {
    init(hex: String) {
        let hexSanitized = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hexSanitized.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 56, 189, 248)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

/// Custom macOS Notch Shape with smooth concave top ears (`topCornerRadius`) and rounded bottom corners (`bottomCornerRadius`).
public struct MacBookNotchShape: Shape {
    public var topEarRadius: CGFloat
    public var bottomCornerRadius: CGFloat

    public var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(topEarRadius, bottomCornerRadius) }
        set {
            topEarRadius = newValue.first
            bottomCornerRadius = newValue.second
        }
    }

    public init(topEarRadius: CGFloat = 10, bottomCornerRadius: CGFloat = 18) {
        self.topEarRadius = topEarRadius
        self.bottomCornerRadius = bottomCornerRadius
    }

    public func path(in rect: CGRect) -> Path {
        var path = Path()
        let ear = min(topEarRadius, rect.height * 0.35, rect.width * 0.1)
        let bot = min(bottomCornerRadius, rect.height * 0.48, rect.width * 0.25)

        // Start at top-left outer ear tip
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        // Concave curve down into left vertical wall
        path.addQuadCurve(
            to: CGPoint(x: rect.minX + ear, y: rect.minY + ear),
            control: CGPoint(x: rect.minX + ear, y: rect.minY)
        )
        // Left vertical wall down to bottom-left corner
        path.addLine(to: CGPoint(x: rect.minX + ear, y: rect.maxY - bot))
        // Bottom-left rounded corner
        path.addQuadCurve(
            to: CGPoint(x: rect.minX + ear + bot, y: rect.maxY),
            control: CGPoint(x: rect.minX + ear, y: rect.maxY)
        )
        // Bottom horizontal edge
        path.addLine(to: CGPoint(x: rect.maxX - ear - bot, y: rect.maxY))
        // Bottom-right rounded corner
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX - ear, y: rect.maxY - bot),
            control: CGPoint(x: rect.maxX - ear, y: rect.maxY)
        )
        // Right vertical wall up to top-right ear
        path.addLine(to: CGPoint(x: rect.maxX - ear, y: rect.minY + ear))
        // Concave curve out to top-right outer ear tip
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.maxX - ear, y: rect.minY)
        )
        path.closeSubpath()
        return path
    }
}

public struct VisualEffectBlurView: NSViewRepresentable {
    public var material: NSVisualEffectView.Material
    public var blendingMode: NSVisualEffectView.BlendingMode

    public init(
        material: NSVisualEffectView.Material = .hudWindow,
        blendingMode: NSVisualEffectView.BlendingMode = .behindWindow
    ) {
        self.material = material
        self.blendingMode = blendingMode
    }

    public func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        view.appearance = NSAppearance(named: .vibrantDark)
        return view
    }

    public func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
    }
}

public struct NotchSurfaceBackground: View {
    public let morphology: NotchMorphology
    public let materialStyle: NotchMaterialStyle
    public let isExpanded: Bool

    public init(morphology: NotchMorphology, materialStyle: NotchMaterialStyle, isExpanded: Bool) {
        self.morphology = morphology
        self.materialStyle = materialStyle
        self.isExpanded = isExpanded
    }

    public var body: some View {
        ZStack {
            if !isExpanded {
                // In compact mode, always use pure #000000 black so the wings merge invisibly with the physical MacBook camera housing
                Color.black
            } else {
                switch materialStyle {
                case .pureBlack:
                    Color.black
                case .liquidGlass:
                    ZStack {
                        VisualEffectBlurView(material: .hudWindow, blendingMode: .behindWindow)
                        LinearGradient(
                            stops: [
                                .init(color: Color.black, location: 0.0),
                                .init(color: Color.black.opacity(0.96), location: 0.14),
                                .init(color: Color(red: 0.05, green: 0.07, blue: 0.13).opacity(0.94), location: 0.55),
                                .init(color: Color(red: 0.08, green: 0.07, blue: 0.16).opacity(0.92), location: 1.0)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    }
                case .ultraThinBlur:
                    ZStack {
                        VisualEffectBlurView(material: .popover, blendingMode: .behindWindow)
                        LinearGradient(
                            stops: [
                                .init(color: Color.black, location: 0.0),
                                .init(color: Color.black.opacity(0.84), location: 0.18),
                                .init(color: Color.black.opacity(0.76), location: 1.0)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    }
                case .auroraGlow:
                    ZStack {
                        Color.black
                        LinearGradient(
                            stops: [
                                .init(color: Color.black, location: 0.0),
                                .init(color: Color.black.opacity(0.95), location: 0.14),
                                .init(color: Color(hex: "#0F172A").opacity(0.92), location: 0.55),
                                .init(color: Color(hex: "#1E1B4B").opacity(0.90), location: 1.0)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    }
                case .transparentHud:
                    ZStack {
                        VisualEffectBlurView(material: .fullScreenUI, blendingMode: .behindWindow)
                        Color.black.opacity(0.65)
                    }
                }
            }
        }
    }
}
