import SwiftUI

struct HomeView: View {
    @EnvironmentObject var flow: Flow
    @State private var appear = false
    let saved: [(String, String, Color)] = [("house.fill", "Home", Theme.mint), ("briefcase.fill", "Work", Theme.cyan), ("dumbbell.fill", "Gym", Theme.violet), ("airplane", "Airport", Theme.amber)]
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Good evening").font(.system(size: 15)).foregroundStyle(Theme.text2)
                    Text("Alex 👋").font(.system(size: 26, weight: .heavy, design: .rounded))
                }
                Spacer()
                ZStack {
                    Circle().fill(Theme.surface2).frame(width: 46, height: 46)
                    Image(systemName: "bell.fill").foregroundStyle(.white)
                    Circle().fill(Theme.pink).frame(width: 10, height: 10).offset(x: 10, y: -10)
                }
            }
            .padding(.horizontal, 22).padding(.top, 8)
            .offset(y: appear ? 0 : -30).opacity(appear ? 1 : 0)
            Spacer()
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 12) {
                    Image(systemName: "magnifyingglass").font(.system(size: 18, weight: .bold)).foregroundStyle(Theme.mint)
                    Text("Where to?").font(.system(size: 20, weight: .bold, design: .rounded))
                    Spacer()
                    HStack(spacing: 5) { Image(systemName: "clock.fill"); Text("Now") }
                        .font(.system(size: 13, weight: .semibold)).padding(.horizontal, 12).padding(.vertical, 8)
                        .background(Theme.surface2, in: Capsule())
                }
                .padding(.horizontal, 18).frame(height: 64)
                .background(Theme.surface2, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .tapFlash(flow.searchTap, radius: 18)
                HStack(spacing: 10) {
                    ForEach(Array(saved.enumerated()), id: \.offset) { i, s in
                        VStack(spacing: 8) {
                            ZStack {
                                Circle().fill(s.2.opacity(0.15)).frame(width: 48, height: 48)
                                Image(systemName: s.0).font(.system(size: 18, weight: .semibold)).foregroundStyle(s.2)
                            }
                            Text(s.1).font(.system(size: 13, weight: .semibold)).foregroundStyle(Theme.text2)
                        }
                        .frame(maxWidth: .infinity)
                        .scaleEffect(i < flow.chips ? 1 : 0.4).opacity(i < flow.chips ? 1 : 0)
                    }
                }
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12).fill(Theme.amber.opacity(0.18)).frame(width: 44, height: 44)
                        Image(systemName: "bolt.fill").foregroundStyle(Theme.amber)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Fixed price, always").font(.system(size: 15, weight: .bold))
                        Text("No surge. The price you see is the price you pay.").font(.system(size: 12.5)).foregroundStyle(Theme.text2)
                    }
                    Spacer()
                }
                .padding(12).background(Theme.surface2.opacity(0.7), in: RoundedRectangle(cornerRadius: 16))
                .opacity(flow.chips >= 4 ? 1 : 0).offset(y: flow.chips >= 4 ? 0 : 16)
            }
            .padding(18).card(28)
            .padding(.horizontal, 12).padding(.bottom, 6)
            .offset(y: appear ? 0 : 300)
        }
        .onAppear { withAnimation(.spring(response: 0.6, dampingFraction: 0.82)) { appear = true } }
    }
}
