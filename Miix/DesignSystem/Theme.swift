import SwiftUI

/// Names and sRGB values match the Figma “Miix · Color Chart / Xcode Assets”.
enum Theme {
    static let cream = Color("MiixCream")
    static let paper = Color("MiixPaper")
    static let ink = Color("MiixInk")
    static let muted = Color("MiixMuted")
    static let butter = Color("MiixButter")
    static let sage = Color("MiixSage")
    static let sageSoft = Color("MiixSageSoft")
    static let line = Color("MiixLine")
    static let board = Color("MiixBoard")

    static func font(_ size: CGFloat, weight: Font.Weight = .regular,
                     relativeTo style: Font.TextStyle = .body) -> Font {
        let name: String
        switch weight {
        case .bold, .heavy, .black: name = "NotoSansKR-Thin_Bold"
        case .semibold: name = "NotoSansKR-Thin_SemiBold"
        case .medium: name = "NotoSansKR-Thin_Medium"
        default: name = "NotoSansKR-Thin_Regular"
        }
        return .custom(name, size: size, relativeTo: style)
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Theme.font(17, weight: .bold))
            .foregroundStyle(Theme.ink)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(Theme.butter, in: RoundedRectangle(cornerRadius: 20))
            .opacity(isEnabled ? (configuration.isPressed ? 0.75 : 1) : 0.45)
            .contentShape(RoundedRectangle(cornerRadius: 20))
    }
}

extension View {
    func miixCard(fill: Color = Theme.paper) -> some View {
        background(fill, in: RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(Theme.line, lineWidth: 1))
    }
    func measurementPage(title: String) -> some View {
        background(Theme.cream.ignoresSafeArea())
            .foregroundStyle(Theme.ink)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.cream, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar(.hidden, for: .tabBar)
            .tint(Theme.ink)
    }
}
