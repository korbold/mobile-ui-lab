import SwiftUI

enum Theme {
    static let bg = Color(hex: 0x07080C)
    static let surface = Color(hex: 0x12141B)
    static let surface2 = Color(hex: 0x1B1E27)
    static let mint = Color(hex: 0x3DFFB0)
    static let cyan = Color(hex: 0x38D6FF)
    static let violet = Color(hex: 0x8B6CFF)
    static let amber = Color(hex: 0xFFC53D)
    static let pink = Color(hex: 0xFF5C8A)
    static let text2 = Color.white.opacity(0.6)
    static let accent = LinearGradient(colors: [mint, cyan], startPoint: .leading, endPoint: .trailing)
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(.sRGB, red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255, opacity: alpha)
    }
}

func wait(_ s: Double) async { try? await Task.sleep(nanoseconds: UInt64(s * 1_000_000_000)) }

/// Visual tap feedback: a ripple + press scale, fired by bumping `trigger`.
struct TapFlash: ViewModifier {
    var trigger: Int
    var radius: CGFloat = 16
    @State private var ripple = false
    @State private var pressed = false
    func body(content: Content) -> some View {
        content
            .scaleEffect(pressed ? 0.94 : 1)
            .overlay {
                GeometryReader { g in
                    Circle()
                        .fill(Color.white.opacity(ripple ? 0 : 0.35))
                        .frame(width: 30, height: 30)
                        .scaleEffect(ripple ? max(g.size.width, g.size.height) / 12 : 0.2)
                        .position(x: g.size.width / 2, y: g.size.height / 2)
                }
                .clipShape(RoundedRectangle(cornerRadius: radius))
                .allowsHitTesting(false)
                .opacity(trigger == 0 ? 0 : 1)
            }
            .onChange(of: trigger) {
                ripple = false
                withAnimation(.spring(response: 0.18, dampingFraction: 0.6)) { pressed = true }
                withAnimation(.easeOut(duration: 0.55)) { ripple = true }
                Task { await wait(0.16); withAnimation(.spring(response: 0.35, dampingFraction: 0.55)) { pressed = false } }
            }
    }
}

extension View {
    func tapFlash(_ trigger: Int, radius: CGFloat = 16) -> some View { modifier(TapFlash(trigger: trigger, radius: radius)) }
    func card(_ r: CGFloat = 22) -> some View {
        self.background(Theme.surface, in: RoundedRectangle(cornerRadius: r, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: r, style: .continuous).stroke(Color.white.opacity(0.07)))
    }
}

/// Gradient primary button.
struct PrimaryButton: View {
    var title: String
    var trigger: Int
    var icon: String? = nil
    var body: some View {
        HStack(spacing: 8) {
            Text(title).font(.system(size: 17, weight: .bold, design: .rounded))
            if let icon { Image(systemName: icon).font(.system(size: 15, weight: .bold)) }
        }
        .foregroundStyle(.black)
        .frame(maxWidth: .infinity).frame(height: 56)
        .background(Theme.accent, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: Theme.mint.opacity(0.35), radius: 16, y: 6)
        .tapFlash(trigger, radius: 18)
    }
}
