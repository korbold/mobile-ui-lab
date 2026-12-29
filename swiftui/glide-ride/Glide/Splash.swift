import SwiftUI

struct GlideLogo: View {
    var draw: CGFloat
    var size: CGFloat = 96
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.3, style: .continuous)
                .fill(LinearGradient(colors: [Color(hex: 0x16301F), Color(hex: 0x0B1A22)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(RoundedRectangle(cornerRadius: size * 0.3, style: .continuous).stroke(Theme.accent, lineWidth: 2).opacity(0.6))
            Path { p in
                let s = size
                p.move(to: .init(x: s * 0.24, y: s * 0.70))
                p.addCurve(to: .init(x: s * 0.76, y: s * 0.30), control1: .init(x: s * 0.30, y: s * 0.20), control2: .init(x: s * 0.62, y: s * 0.86))
            }
            .trim(from: 0, to: draw)
            .stroke(Theme.accent, style: StrokeStyle(lineWidth: size * 0.09, lineCap: .round))
            .shadow(color: Theme.mint.opacity(0.7), radius: 8)
            Circle().fill(.white).frame(width: size * 0.15).position(x: size * 0.24, y: size * 0.70).opacity(draw > 0 ? 1 : 0)
            Circle().fill(Theme.mint).frame(width: size * 0.15).position(x: size * 0.76, y: size * 0.30).scaleEffect(draw >= 1 ? 1 : 0.01)
        }
        .frame(width: size, height: size)
    }
}

struct SplashView: View {
    @State private var draw: CGFloat = 0
    @State private var show = false
    @State private var letters = 0
    @State private var glow = false
    var body: some View {
        ZStack {
            RadialGradient(colors: [Theme.mint.opacity(glow ? 0.22 : 0.05), .clear], center: .center, startRadius: 0, endRadius: 320).ignoresSafeArea()
            VStack(spacing: 22) {
                GlideLogo(draw: draw, size: 110).scaleEffect(show ? 1 : 0.5).opacity(show ? 1 : 0)
                HStack(spacing: 2) {
                    ForEach(Array("glide".enumerated()), id: \.offset) { i, c in
                        Text(String(c)).font(.system(size: 46, weight: .heavy, design: .rounded)).foregroundStyle(.white)
                            .offset(y: i < letters ? 0 : 26).opacity(i < letters ? 1 : 0)
                    }
                }
                Text("Rides that feel effortless").font(.system(size: 15, weight: .medium)).foregroundStyle(Theme.text2).opacity(letters >= 5 ? 1 : 0)
            }
        }
        .task {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) { show = true }
            withAnimation(.easeInOut(duration: 1.0).delay(0.25)) { draw = 1 }
            withAnimation(.easeInOut(duration: 1.6)) { glow = true }
            await wait(1.1)
            for i in 1...5 { withAnimation(.spring(response: 0.4, dampingFraction: 0.55)) { letters = i }; await wait(0.08) }
        }
    }
}
