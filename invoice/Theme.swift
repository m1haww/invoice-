import SwiftUI

enum Theme {
    static let background = Color(red: 0.96, green: 0.97, blue: 0.96)
    static let card = Color.white
    static let primary = Color.black
    static let primaryText = Color(red: 0.07, green: 0.10, blue: 0.08)
    static let secondaryText = Color(white: 0.50)
    static let mutedText = Color(white: 0.62)
    static let separator = Color(white: 0.92)

    static let green = Color(red: 0.13, green: 0.45, blue: 0.92)
    static let greenDark = Color(red: 0.08, green: 0.28, blue: 0.68)
    static let greenSoft = Color(red: 0.88, green: 0.93, blue: 0.99)
    static let greenTint = Color(red: 0.93, green: 0.96, blue: 1.00)

    static let accent = Color(red: 0.15, green: 0.45, blue: 1.0)
    static let warning = Color(red: 1.0, green: 0.62, blue: 0.18)
    static let warningSoft = Color(red: 1.0, green: 0.93, blue: 0.82)
    static let success = Color(red: 0.15, green: 0.50, blue: 0.95)
    static let danger = Color(red: 0.95, green: 0.25, blue: 0.30)
    static let dangerSoft = Color(red: 1.0, green: 0.92, blue: 0.92)

    static let primaryGradient = LinearGradient(
        colors: [Color(red: 0.10, green: 0.12, blue: 0.16), Color(red: 0.02, green: 0.04, blue: 0.08)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let greenGradient = LinearGradient(
        colors: [Color(red: 0.20, green: 0.55, blue: 0.98), Color(red: 0.08, green: 0.28, blue: 0.68)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let unlockGradient = LinearGradient(
        colors: [Color(red: 0.08, green: 0.14, blue: 0.26), Color(red: 0.02, green: 0.05, blue: 0.12)],
        startPoint: .leading,
        endPoint: .trailing
    )

    static let avatarGradient = LinearGradient(
        colors: [Color(red: 0.18, green: 0.50, blue: 0.92), Color(red: 0.06, green: 0.22, blue: 0.55)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

struct PrimaryPillButtonStyle: ButtonStyle {
    var enabled: Bool = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                Group {
                    if enabled {
                        Theme.primaryGradient
                    } else {
                        Color(white: 0.78)
                    }
                }
            )
            .clipShape(Capsule())
            .shadow(color: enabled ? Color.black.opacity(0.18) : .clear, radius: 12, x: 0, y: 6)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct GreenPillButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(Theme.greenGradient)
            .clipShape(Capsule())
            .shadow(color: Theme.green.opacity(0.35), radius: 14, x: 0, y: 8)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct CapsulePillButtonStyle: ButtonStyle {
    var color: AnyShapeStyle = AnyShapeStyle(Theme.primaryGradient)
    var shadowColor: Color = .black.opacity(0.18)

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 24)
            .padding(.vertical, 14)
            .background(color)
            .clipShape(Capsule())
            .shadow(color: shadowColor, radius: 12, x: 0, y: 6)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct CardModifier: ViewModifier {
    var padding: CGFloat = 16
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.black.opacity(0.04), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
    }
}

extension View {
    func card(padding: CGFloat = 16) -> some View {
        modifier(CardModifier(padding: padding))
    }
}

struct SectionHeader: View {
    let title: String
    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(Theme.green)
                .frame(width: 5, height: 5)
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(Theme.secondaryText)
                .tracking(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 4)
    }
}

struct SearchField: View {
    @Binding var text: String
    var placeholder: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(Theme.mutedText)
                .font(.system(size: 14, weight: .medium))
            TextField(placeholder, text: $text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .font(.system(size: 15))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Color.black.opacity(0.05), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.03), radius: 6, x: 0, y: 2)
    }
}

struct StatusBadge: View {
    let status: InvoiceStatus

    private var colors: (fg: Color, bg: Color) {
        switch status {
        case .paid: return (Theme.success, Theme.greenSoft)
        case .unpaid: return (Theme.warning, Theme.warningSoft)
        case .overdue: return (Theme.danger, Theme.dangerSoft)
        }
    }

    var body: some View {
        Text(status.label)
            .font(.system(size: 10, weight: .heavy))
            .tracking(0.6)
            .foregroundColor(colors.fg)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(colors.bg)
            .clipShape(Capsule())
    }
}

extension Double {
    func formattedCurrency(_ symbol: String) -> String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.minimumFractionDigits = 2
        f.maximumFractionDigits = 2
        f.usesGroupingSeparator = true
        f.groupingSeparator = ","
        f.decimalSeparator = "."
        let number = f.string(from: NSNumber(value: self)) ?? "0.00"
        return "\(symbol)\(number)"
    }

    var trimmedString: String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.maximumFractionDigits = 2
        f.minimumFractionDigits = 0
        f.decimalSeparator = "."
        f.groupingSeparator = ","
        return f.string(from: NSNumber(value: self)) ?? "0"
    }
}

extension Date {
    var shortDay: String {
        let f = DateFormatter()
        f.dateFormat = "d MMMM yyyy"
        return f.string(from: self)
    }

    var slashDate: String {
        let f = DateFormatter()
        f.dateFormat = "dd/MM/yyyy"
        return f.string(from: self)
    }
}
