import AppKit
import SwiftUI

/// Colored rounded-square icon tile matching macOS System Settings (TruongCleaner).
/// Scales corner radius (22.5%) and centered symbol box (58%) proportionally from 24 pt up to 64 pt headers.
public struct IconTile: View {
    public static let standardSize: CGFloat = 24
    public static let headerSize: CGFloat = 64

    private static let cornerRatio: CGFloat = 0.225
    private static let glyphRatio: CGFloat = 0.58

    public let symbol: String
    public let color: Color
    public var size: CGFloat = IconTile.standardSize

    public init(symbol: String, color: Color, size: CGFloat = IconTile.standardSize) {
        self.symbol = symbol
        self.color = color
        self.size = size
    }

    public var body: some View {
        let glyph = (size * Self.glyphRatio).rounded()
        RoundedRectangle(cornerRadius: size * Self.cornerRatio, style: .continuous)
            .fill(color.gradient)
            .overlay {
                RoundedRectangle(cornerRadius: size * Self.cornerRatio, style: .continuous)
                    .strokeBorder(.white.opacity(0.12), lineWidth: 0.5)
            }
            .overlay {
                Image(systemName: symbol)
                    .resizable()
                    .symbolRenderingMode(.monochrome)
                    .fontWeight(.semibold)
                    .aspectRatio(contentMode: .fit)
                    .foregroundStyle(.white)
                    .frame(width: glyph, height: glyph)
            }
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

/// Top-of-page header matching macOS System Settings: 64 pt icon tile, bold title, secondary subtitle.
public struct PageHeader: View {
    public let symbol: String
    public let color: Color
    public let title: String
    public let subtitle: String
    public var spokenSubtitle: String?

    public init(symbol: String, color: Color, title: String, subtitle: String, spokenSubtitle: String? = nil) {
        self.symbol = symbol
        self.color = color
        self.title = title
        self.subtitle = subtitle
        self.spokenSubtitle = spokenSubtitle
    }

    public var body: some View {
        HStack(spacing: 16) {
            IconTile(symbol: symbol, color: color, size: IconTile.headerSize)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.title2.bold())
                Text(subtitle).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title). \(spokenSubtitle ?? subtitle)")
        .accessibilityAddTraits(.isHeader)
    }
}

/// Liquid Glass capsule for floating macOS action bars with automatic Reduce Transparency fallback.
public struct FloatingGlass: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    public init() {}

    public func body(content: Content) -> some View {
        if reduceTransparency {
            content
                .background(.regularMaterial, in: Capsule())
                .overlay(Capsule().strokeBorder(.separator))
        } else {
            content.glassEffect(.regular, in: .capsule)
        }
    }
}

/// Color and type tokens for pro color-managed macOS workspaces (TruongRoom).
/// Keeps canvas surround strictly neutral sRGB 0.12 while panels track system semantic colors.
public enum ProCanvasTheme {
    public static let canvasSurround = Color(.sRGB, red: 0.12, green: 0.12, blue: 0.12, opacity: 1)
    public static let panelBackground = Color(nsColor: .windowBackgroundColor)
    public static let contentBackground = Color(nsColor: .controlBackgroundColor)
    public static let underPageBackground = Color(nsColor: .underPageBackgroundColor)
    public static let separator = Color(nsColor: .separatorColor)

    public static let bodyFont = Font.system(size: 13)
    public static let secondaryFont = Font.system(size: 12)
    public static let sectionHeaderFont = Font.system(size: 12, weight: .semibold)
}
