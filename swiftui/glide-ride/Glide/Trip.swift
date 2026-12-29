import SwiftUI

struct Avatar: View {
    var initials: String; var colors: [Color]; var size: CGFloat = 48
    var body: some View {
        Text(initials).font(.system(size: size * 0.36, weight: .heavy, design: .rounded)).foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing), in: Circle())
            .overlay(Circle().stroke(Theme.bg, lineWidth: 3))
    }
}

let drivers: [(String, [Color])] = [("MR", [Theme.violet, Theme.pink]), ("JT", [Theme.cyan, Theme.violet]), ("LC", [Theme.amber, Theme.pink]), ("DS", [Theme.mint, Theme.cyan]), ("AV", [Theme.pink, Theme.amber])]

struct FindingView: View {
    @EnvironmentObject var flow: Flow
    var body: some View {
        VStack {
            Spacer()
            VStack(spacing: 14) {
                Text(flow.found ? "Driver found!" : "Finding your driver…").font(.system(size: 22, weight: .heavy, design: .rounded))
                    .contentTransition(.opacity)
                Text(flow.found ? "Marco accepted your ride" : "Matching you with the best-rated driver nearby")
                    .font(.system(size: 14)).foregroundStyle(Theme.text2)
                HStack(spacing: -12) {
                    ForEach(0..<5, id: \.self) { i in
                        Avatar(initials: drivers[i].0, colors: drivers[i].1, size: 52)
                            .scaleEffect(i < flow.avatars ? (flow.found && i != 0 ? 0.7 : 1) : 0.2)
                            .opacity(i < flow.avatars ? (flow.found && i != 0 ? 0.25 : 1) : 0)
                            .zIndex(i == 0 ? 2 : 0)
                            .overlay { if i == 0 && flow.found { Circle().stroke(Theme.mint, lineWidth: 3).frame(width: 60, height: 60) } }
                    }
                }
                .padding(.vertical, 6)
                TimelineView(.animation) { tl in
                    let t = tl.date.timeIntervalSinceReferenceDate
                    GeometryReader { g in
                        Capsule().fill(Theme.surface2)
                        Capsule().fill(Theme.accent).frame(width: flow.found ? g.size.width : g.size.width * 0.35)
                            .offset(x: flow.found ? 0 : (g.size.width * 0.65) * CGFloat((sin(t * 2.4) + 1) / 2))
                    }
                    .frame(height: 6)
                }
                .padding(.horizontal, 20)
            }
            .padding(24).frame(maxWidth: .infinity).card(28).padding(.horizontal, 12).padding(.bottom, 10)
        }
    }
}

struct DriverView: View {
    @EnvironmentObject var flow: Flow
    @State private var up = false
    var mins: Int { max(1, Int(ceil(3 * (1 - flow.approachT)))) }
    var body: some View {
        ZStack(alignment: .top) {
            VStack {
                Spacer()
                VStack(spacing: 14) {
                    HStack(spacing: 14) {
                        ZStack {
                            Circle().stroke(Theme.surface2, lineWidth: 6)
                            Circle().trim(from: 0, to: flow.approachT).stroke(Theme.accent, style: StrokeStyle(lineWidth: 6, lineCap: .round)).rotationEffect(.degrees(-90))
                            VStack(spacing: -2) {
                                Text("\(mins)").font(.system(size: 22, weight: .heavy, design: .rounded)).contentTransition(.numericText(countsDown: true))
                                Text("min").font(.system(size: 11, weight: .semibold)).foregroundStyle(Theme.text2)
                            }
                        }
                        .frame(width: 66, height: 66)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(flow.approachT > 0.97 ? "Your driver is here" : "Driver on the way").font(.system(size: 19, weight: .heavy, design: .rounded))
                            Text("Meet at Parque La Carolina, Gate 3").font(.system(size: 13)).foregroundStyle(Theme.text2)
                        }
                        Spacer()
                    }
                    HStack(spacing: 12) {
                        Avatar(initials: "MR", colors: drivers[0].1, size: 54)
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Marco R.").font(.system(size: 17, weight: .bold))
                            HStack(spacing: 4) {
                                Image(systemName: "star.fill").foregroundStyle(Theme.amber)
                                Text("4.97 · 2,341 trips").foregroundStyle(Theme.text2)
                            }.font(.system(size: 13))
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 3) {
                            Text("PCD-4821").font(.system(size: 15, weight: .heavy, design: .monospaced))
                                .padding(.horizontal, 8).padding(.vertical, 4).background(Color.white, in: RoundedRectangle(cornerRadius: 6)).foregroundStyle(.black)
                            Text("Kia EV6 · White").font(.system(size: 12)).foregroundStyle(Theme.text2)
                        }
                    }
                    .padding(12).background(Theme.surface2, in: RoundedRectangle(cornerRadius: 18))
                    HStack(spacing: 10) {
                        action("phone.fill", "Call", 0)
                        action("message.fill", "Chat", 0)
                        action("shield.lefthalf.filled", "Share trip", flow.shareTap, Theme.mint)
                    }
                }
                .padding(18).card(28).padding(.horizontal, 12).padding(.bottom, 10)
                .offset(y: up ? 0 : 400)
            }
            if flow.toast {
                HStack(spacing: 10) {
                    Image(systemName: "dot.radiowaves.left.and.right").foregroundStyle(Theme.mint).symbolEffect(.variableColor.iterative)
                    Text("Live trip shared with Maya").font(.system(size: 15, weight: .semibold))
                }
                .padding(.horizontal, 18).padding(.vertical, 14).card(20).padding(.top, 10)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .onAppear { withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) { up = true } }
    }
    func action(_ icon: String, _ label: String, _ trig: Int, _ tint: Color = .white) -> some View {
        HStack(spacing: 7) { Image(systemName: icon); Text(label) }
            .font(.system(size: 14, weight: .semibold)).foregroundStyle(tint)
            .frame(maxWidth: .infinity).frame(height: 46)
            .background(tint == .white ? Theme.surface2 : tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
            .tapFlash(trig, radius: 14)
    }
}

struct TripView: View {
    @EnvironmentObject var flow: Flow
    @State private var up = false
    var body: some View {
        VStack {
            HStack(spacing: 8) {
                Image(systemName: "music.note").foregroundStyle(Theme.mint)
                Text("Your playlist is on in the car").font(.system(size: 13, weight: .semibold))
            }
            .padding(.horizontal, 14).padding(.vertical, 10).background(Theme.surface.opacity(0.9), in: Capsule()).padding(.top, 8)
            .opacity(up ? 1 : 0)
            Spacer()
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Heading to Plaza Foch").font(.system(size: 19, weight: .heavy, design: .rounded))
                        Text("Arriving at 7:42 PM").font(.system(size: 14)).foregroundStyle(Theme.text2)
                    }
                    Spacer()
                    Text("\(max(1, Int(ceil(9 * (1 - flow.tripT))))) min")
                        .font(.system(size: 20, weight: .heavy, design: .rounded)).foregroundStyle(Theme.mint)
                        .contentTransition(.numericText(countsDown: true)).monospacedDigit()
                }
                GeometryReader { g in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Theme.surface2).frame(height: 8)
                        Capsule().fill(Theme.accent).frame(width: g.size.width * flow.tripT, height: 8)
                        Image(systemName: "car.side.fill").font(.system(size: 18)).foregroundStyle(.white)
                            .offset(x: (g.size.width - 24) * flow.tripT, y: -14)
                    }
                }
                .frame(height: 20).padding(.top, 8)
                HStack {
                    Label("La Carolina", systemImage: "circle.fill").foregroundStyle(Theme.text2)
                    Spacer()
                    Label("Plaza Foch", systemImage: "flag.checkered").foregroundStyle(Theme.text2)
                }
                .font(.system(size: 12.5, weight: .medium))
            }
            .padding(18).card(28).padding(.horizontal, 12).padding(.bottom, 10)
            .offset(y: up ? 0 : 300)
        }
        .onAppear { withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) { up = true } }
    }
}

struct ArrivedView: View {
    @EnvironmentObject var flow: Flow
    @State private var up = false
    let tips = ["$1", "$2", "$3", "Custom"]
    var body: some View {
        ZStack {
            Color.black.opacity(up ? 0.35 : 0).ignoresSafeArea()
            VStack {
                Spacer()
                VStack(spacing: 16) {
                    ZStack {
                        Circle().fill(Theme.mint.opacity(0.15)).frame(width: 84, height: 84).scaleEffect(up ? 1 : 0.3)
                        Image(systemName: "checkmark").font(.system(size: 34, weight: .heavy)).foregroundStyle(Theme.mint)
                            .scaleEffect(up ? 1 : 0.1)
                    }
                    Text("You've arrived!").font(.system(size: 26, weight: .heavy, design: .rounded))
                    Text("$6.80 · 3.4 km · 9 min").font(.system(size: 15)).foregroundStyle(Theme.text2)
                    HStack(spacing: 10) {
                        ForEach(0..<5, id: \.self) { i in
                            Image(systemName: i < flow.stars ? "star.fill" : "star").font(.system(size: 32))
                                .foregroundStyle(i < flow.stars ? Theme.amber : Color.white.opacity(0.25))
                                .scaleEffect(i < flow.stars ? 1 : 0.8)
                                .rotationEffect(.degrees(i < flow.stars ? 0 : -30))
                        }
                    }
                    .padding(.top, 2)
                    Text("Add a tip for Marco").font(.system(size: 14, weight: .semibold)).foregroundStyle(Theme.text2).padding(.top, 4)
                    HStack(spacing: 10) {
                        ForEach(0..<4, id: \.self) { i in
                            let on = flow.tip == i
                            Text(tips[i]).font(.system(size: 15, weight: .bold))
                                .foregroundStyle(on ? .black : .white)
                                .frame(maxWidth: .infinity).frame(height: 44)
                                .background(on ? AnyShapeStyle(Theme.accent) : AnyShapeStyle(Theme.surface2), in: RoundedRectangle(cornerRadius: 14))
                                .scaleEffect(on ? 1.06 : 1)
                                .tapFlash(flow.tipTap[i], radius: 14)
                        }
                    }
                    PrimaryButton(title: "Done", trigger: flow.doneTap).padding(.top, 4)
                }
                .padding(20).card(30).padding(.horizontal, 12).padding(.bottom, 10)
                .offset(y: up ? 0 : 500)
            }
            if flow.confetti { Confetti().allowsHitTesting(false).ignoresSafeArea() }
        }
        .onAppear { withAnimation(.spring(response: 0.6, dampingFraction: 0.72)) { up = true } }
    }
}

struct Confetti: View {
    @State private var start = Date()
    let bits: [(x: Double, vx: Double, vy: Double, spin: Double, c: Color, w: Double)] = (0..<90).map { _ in
        (Double.random(in: 0.3...0.7), Double.random(in: -260...260), Double.random(in: -900 ... -500), Double.random(in: -8...8),
         [Theme.mint, Theme.cyan, Theme.violet, Theme.amber, Theme.pink].randomElement()!, Double.random(in: 6...11))
    }
    var body: some View {
        TimelineView(.animation) { tl in
            let t = tl.date.timeIntervalSince(start)
            Canvas { ctx, size in
                for b in bits {
                    let x = b.x * size.width + b.vx * t
                    let y = size.height * 0.62 + b.vy * t + 900 * t * t
                    guard y < size.height + 20 else { continue }
                    var c = ctx
                    c.translateBy(x: x, y: y); c.rotate(by: .radians(b.spin * t))
                    c.opacity = max(0, 1 - t / 3.2)
                    c.fill(Path(CGRect(x: -b.w / 2, y: -b.w / 4, width: b.w, height: b.w / 2)), with: .color(b.c))
                }
            }
        }
    }
}
