import SwiftUI

struct RideOption { let name: String; let tag: String; let price: Double; let eta: String; let seats: Int; let color: Color; let icon: String }

let rideOptions = [
    RideOption(name: "Eco", tag: "Affordable everyday rides", price: 4.90, eta: "4 min", seats: 4, color: Theme.mint, icon: "leaf.fill"),
    RideOption(name: "Comfort", tag: "Newer cars, extra legroom", price: 6.80, eta: "3 min", seats: 4, color: Theme.cyan, icon: "sparkles"),
    RideOption(name: "Black", tag: "Premium, top-rated drivers", price: 11.40, eta: "6 min", seats: 4, color: Theme.violet, icon: "crown.fill")]

struct RidesView: View {
    @EnvironmentObject var flow: Flow
    var body: some View {
        ZStack(alignment: .bottom) {
            VStack {
                HStack(spacing: 10) {
                    Image(systemName: "chevron.left").font(.system(size: 16, weight: .bold)).frame(width: 42, height: 42).background(Theme.surface, in: Circle())
                    HStack(spacing: 8) {
                        Circle().fill(Theme.mint).frame(width: 8, height: 8)
                        Text("La Carolina").font(.system(size: 14, weight: .semibold))
                        Image(systemName: "arrow.right").font(.system(size: 11, weight: .bold)).foregroundStyle(Theme.text2)
                        RoundedRectangle(cornerRadius: 2).fill(Theme.cyan).frame(width: 8, height: 8)
                        Text("Plaza Foch").font(.system(size: 14, weight: .semibold))
                    }
                    .padding(.horizontal, 14).frame(height: 42).background(Theme.surface, in: Capsule())
                    Spacer()
                }
                .padding(.horizontal, 16).padding(.top, 6)
                Spacer()
            }
            VStack(spacing: 10) {
                Capsule().fill(Color.white.opacity(0.25)).frame(width: 40, height: 5).padding(.top, 8)
                HStack {
                    Text("Choose a ride").font(.system(size: 20, weight: .heavy, design: .rounded))
                    Spacer()
                    HStack(spacing: 4) { Image(systemName: "lock.fill"); Text("Fixed price") }
                        .font(.system(size: 12, weight: .bold)).foregroundStyle(Theme.mint)
                        .padding(.horizontal, 10).padding(.vertical, 6).background(Theme.mint.opacity(0.12), in: Capsule())
                }
                ForEach(0..<3, id: \.self) { i in rideCard(i) }
                paymentRow
                PrimaryButton(title: flow.selected >= 0 ? "Confirm \(rideOptions[max(0, flow.selected)].name)" : "Select a ride", trigger: flow.confirmTap)
                    .padding(.top, 2)
            }
            .padding(.horizontal, 16).padding(.bottom, 10)
            .background(Theme.bg.opacity(0.96), in: UnevenRoundedRectangle(topLeadingRadius: 30, topTrailingRadius: 30))
            .offset(y: flow.sheetUp ? 0 : 700)
            if flow.showPayment { PaymentSheet().transition(.move(edge: .bottom).combined(with: .opacity)) }
        }
        .ignoresSafeArea(edges: .bottom)
    }

    func rideCard(_ i: Int) -> some View {
        let o = rideOptions[i]
        let sel = flow.selected == i
        return VStack(spacing: 0) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14).fill(o.color.opacity(0.16)).frame(width: 56, height: 46)
                    Image(systemName: "car.side.fill").font(.system(size: 24)).foregroundStyle(o.color)
                        .offset(x: sel ? 3 : 0)
                }
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(o.name).font(.system(size: 17, weight: .bold))
                        Image(systemName: o.icon).font(.system(size: 11)).foregroundStyle(o.color)
                        Label("\(o.seats)", systemImage: "person.fill").font(.system(size: 12)).foregroundStyle(Theme.text2)
                    }
                    Text("\(o.eta) away · \(o.tag)").font(.system(size: 12.5)).foregroundStyle(Theme.text2).lineLimit(1)
                }
                Spacer()
                Text(sel ? String(format: "$%.2f", flow.price) : String(format: "$%.2f", o.price))
                    .font(.system(size: 18, weight: .heavy, design: .rounded)).monospacedDigit()
                    .contentTransition(.numericText(value: flow.price))
            }
            if sel {
                VStack(spacing: 7) {
                    Divider().overlay(Color.white.opacity(0.08)).padding(.vertical, 4)
                    ForEach(Array([("Base fare", "$2.10"), ("Distance · 3.4 km", "$3.90"), ("Service fee", "$0.80")].enumerated()), id: \.offset) { k, row in
                        HStack { Text(row.0).foregroundStyle(Theme.text2); Spacer(); Text(row.1).fontWeight(.semibold) }
                            .font(.system(size: 13.5))
                            .opacity(k < flow.breakdown ? 1 : 0).offset(y: k < flow.breakdown ? 0 : 8)
                    }
                    HStack(spacing: 5) {
                        Image(systemName: "checkmark.seal.fill").foregroundStyle(Theme.mint)
                        Text("No surge · price locked for 10 min").foregroundStyle(Theme.mint)
                        Spacer()
                    }
                    .font(.system(size: 12.5, weight: .semibold)).opacity(flow.breakdown >= 3 ? 1 : 0)
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(14)
        .background(sel ? o.color.opacity(0.08) : Theme.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(sel ? o.color : Color.white.opacity(0.07), lineWidth: sel ? 2 : 1))
        .scaleEffect(sel ? 1.0 : (flow.selected >= 0 ? 0.97 : 1))
        .tapFlash(flow.rideTap[i], radius: 20)
        .offset(y: i < flow.rideCards ? 0 : 60).opacity(i < flow.rideCards ? 1 : 0)
    }

    var paymentRow: some View {
        let p = payments[flow.payChoice]
        return HStack(spacing: 12) {
            Image(systemName: p.icon).font(.system(size: 18)).foregroundStyle(p.color).frame(width: 36)
            Text(p.name).font(.system(size: 15, weight: .semibold)).contentTransition(.opacity)
            Spacer()
            Text("Change").font(.system(size: 14, weight: .semibold)).foregroundStyle(Theme.mint)
            Image(systemName: "chevron.right").font(.system(size: 12, weight: .bold)).foregroundStyle(Theme.text2)
        }
        .padding(.horizontal, 14).frame(height: 52).card(16)
        .tapFlash(flow.paymentTap)
        .opacity(flow.rideCards >= 3 ? 1 : 0)
    }
}

struct PayMethod { let name: String; let icon: String; let color: Color }
let payments = [PayMethod(name: "Visa •••• 4821", icon: "creditcard.fill", color: Theme.cyan),
                PayMethod(name: "Apple Pay", icon: "applelogo", color: .white),
                PayMethod(name: "Cash", icon: "banknote.fill", color: Theme.mint)]

struct PaymentSheet: View {
    @EnvironmentObject var flow: Flow
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.black.opacity(0.5).ignoresSafeArea()
            VStack(alignment: .leading, spacing: 12) {
                Capsule().fill(Color.white.opacity(0.25)).frame(width: 40, height: 5).frame(maxWidth: .infinity).padding(.top, 8)
                Text("Payment method").font(.system(size: 20, weight: .heavy, design: .rounded))
                ForEach(0..<3, id: \.self) { i in
                    let p = payments[i], on = flow.payChoice == i
                    HStack(spacing: 14) {
                        Image(systemName: p.icon).font(.system(size: 19)).foregroundStyle(p.color).frame(width: 40, height: 40).background(Theme.surface2, in: RoundedRectangle(cornerRadius: 12))
                        Text(p.name).font(.system(size: 16, weight: .semibold))
                        Spacer()
                        ZStack {
                            Circle().stroke(on ? Theme.mint : Color.white.opacity(0.25), lineWidth: 2).frame(width: 24, height: 24)
                            Circle().fill(Theme.mint).frame(width: 14, height: 14).scaleEffect(on ? 1 : 0.01)
                        }
                    }
                    .padding(12).background(on ? Theme.mint.opacity(0.08) : Theme.surface, in: RoundedRectangle(cornerRadius: 16))
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(on ? Theme.mint.opacity(0.7) : Color.white.opacity(0.06)))
                    .tapFlash(flow.payTap[i])
                }
            }
            .padding(.horizontal, 16).padding(.bottom, 40)
            .background(Theme.bg, in: UnevenRoundedRectangle(topLeadingRadius: 30, topTrailingRadius: 30))
        }
    }
}
