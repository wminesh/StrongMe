import SwiftUI

// MARK: - Iron & Signal Design System

enum IronSignalTheme {
    // Primary Palette
    static let signalOrange = Color(red: 1.0, green: 0.35, blue: 0.12)
    static let coolCyan = Color(red: 0.0, green: 0.88, blue: 0.95)
    static let signalGreen = Color(red: 0.05, green: 0.85, blue: 0.40)
    static let recordGold = Color(red: 1.0, green: 0.80, blue: 0.10)
    
    // Charcoal & Surfaces
    static let darkBackground = Color(red: 0.07, green: 0.08, blue: 0.09)
    static let darkCard = Color(red: 0.13, green: 0.14, blue: 0.16)
    static let darkCardBorder = Color(white: 0.22)
    static let darkSecondary = Color(white: 0.60)
    
    // Warm Light Surfaces
    static let lightBackground = Color(red: 0.96, green: 0.96, blue: 0.94)
    static let lightCard = Color.white
    static let lightCardBorder = Color(red: 0.88, green: 0.88, blue: 0.86)
    static let lightSecondary = Color(white: 0.45)
    
    // Dynamic helpers based on color scheme
    static func background(for scheme: ColorScheme) -> Color {
        scheme == .dark ? darkBackground : lightBackground
    }
    
    static func cardSurface(for scheme: ColorScheme) -> Color {
        scheme == .dark ? darkCard : lightCard
    }
    
    static func cardBorder(for scheme: ColorScheme) -> Color {
        scheme == .dark ? darkCardBorder : lightCardBorder
    }
    
    static func secondaryText(for scheme: ColorScheme) -> Color {
        scheme == .dark ? darkSecondary : lightSecondary
    }

    static func inputSurface(for scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(white: 0.18) : Color(white: 0.94)
    }

    static func pillSurface(for scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(white: 0.22) : Color(white: 0.88)
    }

    static func subtleSurface(for scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(white: 0.16) : Color(white: 0.92)
    }
}

// MARK: - Typography (Barlow / Barlow Condensed aesthetic)
extension Font {
    static func ironCondensed(size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .default).monospacedDigit()
    }
    
    static func ironLabel(size: CGFloat, weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: .default)
    }
    
    static func ironTimer(size: CGFloat = 36) -> Font {
        .system(size: size, weight: .heavy, design: .monospaced)
    }
}

// MARK: - Dashed Reference Box Modifier
struct DashedReferenceBoxModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    
    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(
                        IronSignalTheme.secondaryText(for: colorScheme).opacity(0.4),
                        style: StrokeStyle(lineWidth: 1.5, dash: [5, 4])
                    )
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(IronSignalTheme.cardSurface(for: colorScheme).opacity(0.6))
                    )
            )
    }
}

extension View {
    func dashedReferenceBox() -> some View {
        modifier(DashedReferenceBoxModifier())
    }
}
