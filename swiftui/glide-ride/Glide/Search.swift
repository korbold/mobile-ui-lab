import SwiftUI

struct SearchView: View {
    @EnvironmentObject var flow: Flow
    @State private var caret = true
    let places: [(String, String, String)] = [
        ("Plaza Foch", "Mariscal Sucre · 3.4 km", "mappin.circle.fill"),
        ("Plaza Grande", "Centro Histórico · 6.1 km", "building.columns.fill"),
        ("Parque El Ejido", "Av. 6 de Diciembre · 3.9 km", "leaf.fill"),
        ("Quicentro Shopping", "Av. Naciones Unidas · 1.2 km", "bag.fill")]
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                VStack(spacing: 4) {
                    Circle().fill(Theme.mint).frame(width: 10, height: 10)
                    Rectangle().fill(Theme.text2.opacity(0.5)).frame(width: 2, height: 30)
                    RoundedRectangle(cornerRadius: 2).fill(Theme.cyan).frame(width: 10, height: 10)
                }
                VStack(spacing: 10) {
                    Text("Parque La Carolina").font(.system(size: 16, weight: .semibold)).frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 14).frame(height: 46).background(Theme.surface2, in: RoundedRectangle(cornerRadius: 12))
                    HStack(spacing: 2) {
                        Text(flow.query.isEmpty ? "Where to?" : flow.query).font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(flow.query.isEmpty ? Theme.text2 : .white)
                        Rectangle().fill(Theme.mint).frame(width: 2, height: 20).opacity(caret ? 1 : 0)
                        Spacer()
                    }
                    .padding(.horizontal, 14).frame(height: 46)
                    .background(Theme.surface2, in: RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.mint.opacity(0.8), lineWidth: 1.5))
                }
            }
            .padding(16).card(22)
            Text("SUGGESTIONS").font(.system(size: 12, weight: .bold)).tracking(1.2).foregroundStyle(Theme.text2).padding(.top, 6).padding(.leading, 6)
            VStack(spacing: 0) {
                ForEach(Array(places.enumerated()), id: \.offset) { i, p in
                    HStack(spacing: 14) {
                        ZStack {
                            Circle().fill(i == 0 ? Theme.mint.opacity(0.18) : Theme.surface2).frame(width: 44, height: 44)
                            Image(systemName: p.2).foregroundStyle(i == 0 ? Theme.mint : .white.opacity(0.8))
                        }
                        VStack(alignment: .leading, spacing: 3) {
                            Text(p.0).font(.system(size: 16, weight: .bold))
                            Text(p.1).font(.system(size: 13)).foregroundStyle(Theme.text2)
                        }
                        Spacer()
                        Image(systemName: "arrow.up.left").foregroundStyle(Theme.text2)
                    }
                    .padding(.horizontal, 14).padding(.vertical, 12)
                    .background(i == 0 ? Theme.mint.opacity(flow.resultTap > 0 ? 0.12 : 0.04) : .clear, in: RoundedRectangle(cornerRadius: 16))
                    .tapFlash(i == 0 ? flow.resultTap : 0)
                    .offset(x: i < flow.results ? 0 : 40).opacity(i < flow.results ? 1 : 0)
                }
            }
            .padding(6).card(22)
            Spacer()
        }
        .padding(.horizontal, 14).padding(.top, 8)
        .background(Theme.bg.opacity(0.92).ignoresSafeArea())
        .task { while !Task.isCancelled { await wait(0.5); caret.toggle() } }
    }
}
