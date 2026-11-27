import SwiftUI

/// Standard 44x44 pt circular Liquid Glass viewer/HUD icon button
/// shared by TruongCam, TruongNoiser, and TruongScaler.
public struct ViewerGlassIcon: View {
    public let symbol: String

    public init(symbol: String) {
        self.symbol = symbol
    }

    public var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 17, weight: .medium))
            .foregroundStyle(.white)
            .frame(width: 44, height: 44)
            .glassEffect(.regular.interactive(), in: Circle())
    }
}

/// Top gradient scrim for media viewers so Liquid Glass controls and captions
/// remain legible over bright highlights without boxing in the image.
public struct ViewerTopScrim<Content: View>: View {
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        content
            .padding(.horizontal, 8)
            .background(
                LinearGradient(
                    colors: [.black.opacity(0.7), .clear],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
    }
}

/// Bottom gradient scrim mirroring `ViewerTopScrim` for action bars.
public struct ViewerBottomScrim<Content: View>: View {
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        content
            .padding(.horizontal, 8)
            .padding(.bottom, 4)
            .background(
                LinearGradient(
                    colors: [.clear, .black.opacity(0.7)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
    }
}

/// Single-line rounded technical readout placed beneath an image
/// (e.g. `1/20s   ·   ISO 1000   ·   f/1.6   ·   26 mm`).
public struct PhotoSettingsStrip: View {
    public let items: [String]
    public var fallbackText: String = "Camera settings unavailable"

    public init(items: [String], fallbackText: String = "Camera settings unavailable") {
        self.items = items
        self.fallbackText = fallbackText
    }

    public var body: some View {
        Text(items.isEmpty ? fallbackText : items.joined(separator: "   ·   "))
            .font(.system(.caption, design: .rounded).weight(.medium))
            .foregroundStyle(.white.opacity(0.85))
            .lineLimit(2)
            .minimumScaleFactor(0.8)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
    }
}

/// Subtle tactile press response for dark HUD controls respecting Reduce Motion.
public struct CameraPressStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.94 : 1.0)
            .opacity(configuration.isPressed ? 0.72 : 1.0)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// Root chrome modifier for dark iOS media apps:
/// forces dark appearance, keeps contextual controls white, and sits on OLED black.
public struct DarkMediaRootChrome: ViewModifier {
    public init() {}

    public func body(content: Content) -> some View {
        content
            .background(Color.black.ignoresSafeArea())
            .preferredColorScheme(.dark)
            .tint(.white)
    }
}

public extension View {
    func darkMediaRootChrome() -> some View {
        modifier(DarkMediaRootChrome())
    }
}
