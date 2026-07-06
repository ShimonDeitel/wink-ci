import SwiftUI

/// Wink's identity: deep midnight-teal backdrop with a punchy coral accent
/// and a warm sand highlight, evoking a private shared joke you unlock
/// between friends. Distinct from every sibling app's palette.
enum WKTheme {
    static let backdrop = Color(red: 0.055, green: 0.129, blue: 0.129)   // midnight-teal
    static let surface = Color(red: 0.086, green: 0.180, blue: 0.180)
    static let surfaceRaised = Color(red: 0.122, green: 0.239, blue: 0.239)
    static let ink = Color(red: 0.973, green: 0.949, blue: 0.902)
    static let inkFaded = Color(red: 0.973, green: 0.949, blue: 0.902).opacity(0.58)
    static let rule = Color.white.opacity(0.09)

    static let coral = Color(red: 0.937, green: 0.404, blue: 0.325)
    static let coralBright = Color(red: 0.976, green: 0.494, blue: 0.400)
    static let sand = Color(red: 0.937, green: 0.804, blue: 0.573)
    static let danger = Color(red: 0.882, green: 0.365, blue: 0.427)

    static let titleFont = Font.system(.title2, design: .rounded).weight(.bold)
    static let headlineFont = Font.system(.headline, design: .rounded).weight(.semibold)
    static let displayFont = Font.system(size: 44, weight: .bold, design: .rounded).monospacedDigit()
}

struct DismissKeyboardOnTap: ViewModifier {
    func body(content: Content) -> some View {
        content.simultaneousGesture(
            TapGesture().onEnded {
                UIApplication.shared.sendAction(
                    #selector(UIResponder.resignFirstResponder),
                    to: nil, from: nil, for: nil
                )
            }
        )
    }
}

extension View {
    func dismissKeyboardOnTap() -> some View {
        modifier(DismissKeyboardOnTap())
    }
}

enum Haptics {
    static var enabled: Bool = true

    static func light() {
        guard enabled else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func medium() {
        guard enabled else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    static func success() {
        guard enabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func warning() {
        guard enabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }
}
