import SwiftUI

struct CozyButton: View {
    let title: String
    let icon: String
    var style: ButtonStyle = .primary
    let action: () -> Void

    enum ButtonStyle {
        case primary, secondary, subtle
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                Text(title)
                    .font(CozyTheme.serifFont(size: 17, weight: .semibold))
            }
            .foregroundColor(foregroundColor)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 17)
            .background(background)
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .shadow(color: shadowColor, radius: 12, x: 0, y: 6)
        }
        .buttonStyle(ScaleButtonStyle())
    }

    @ViewBuilder
    private var background: some View {
        switch style {
        case .primary:
            ZStack {
                CozyTheme.amberGradient
                // Subtle inner glow
                LinearGradient(
                    colors: [Color.white.opacity(0.2), Color.clear],
                    startPoint: .top,
                    endPoint: .center
                )
            }
        case .secondary:
            ZStack {
                Color.white.opacity(0.7)
                RoundedRectangle(cornerRadius: 18)
                    .stroke(CozyTheme.amberHearth.opacity(0.25), lineWidth: 1.5)
            }
        case .subtle:
            Color.clear
        }
    }

    private var foregroundColor: Color {
        switch style {
        case .primary: return .white
        case .secondary: return CozyTheme.espresso
        case .subtle: return CozyTheme.amberHearth
        }
    }

    private var shadowColor: Color {
        switch style {
        case .primary: return CozyTheme.amberHearth.opacity(0.35)
        case .secondary: return CozyTheme.walnutBrown.opacity(0.06)
        case .subtle: return .clear
        }
    }
}

struct ScaleButtonStyle: SwiftUI.ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}
