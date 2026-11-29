import SwiftUI

/// "Night Drive" palette — matches the app icon's indigo→violet gradient.
enum Night {
    static let backgroundTop = Color(red: 0x0B / 255, green: 0x0A / 255, blue: 0x1F / 255)   // #0B0A1F
    static let backgroundBottom = Color(red: 0x17 / 255, green: 0x15 / 255, blue: 0x3B / 255) // #17153B
    static let indigo = Color(red: 0x31 / 255, green: 0x2E / 255, blue: 0x81 / 255)          // #312E81
    static let violet = Color(red: 0x8B / 255, green: 0x5C / 255, blue: 0xF6 / 255)          // #8B5CF6
    static let softViolet = Color(red: 0xA7 / 255, green: 0x8B / 255, blue: 0xFA / 255)      // #A78BFA
}

/// Full-screen backdrop: deep indigo falloff with a soft violet glow bleeding
/// in from the top trailing corner.
struct NightBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Night.backgroundTop, Night.backgroundBottom],
                startPoint: .top, endPoint: .bottom
            )
            RadialGradient(
                colors: [Night.softViolet.opacity(0.28), Night.softViolet.opacity(0)],
                center: .topTrailing,
                startRadius: 20,
                endRadius: 380
            )
        }
        .ignoresSafeArea()
    }
}

/// The frosted card used for every Home section.
private struct NightCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(16)
            .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
            }
    }
}

extension View {
    func nightCard() -> some View {
        modifier(NightCardModifier())
    }
}
