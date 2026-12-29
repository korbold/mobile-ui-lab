import MapKit
import SwiftUI

struct GlideMap: View {
    @EnvironmentObject var flow: Flow
    var body: some View {
        let s = flow.screen
        let trip = flow.routes.trip
        let approach = flow.routes.approach
        Map(position: $flow.camera, interactionModes: []) {
            if s == .rides || s == .finding || s == .driver {
                MapPolyline(coordinates: RouteModel.prefix(trip, s == .rides ? flow.routeT : 1))
                    .stroke(Theme.accent, style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round))
            }
            if s == .driver {
                MapPolyline(coordinates: RouteModel.remaining(approach, flow.approachT))
                    .stroke(Theme.violet.opacity(0.9), style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round, dash: [2, 8]))
            }
            if s == .trip {
                MapPolyline(coordinates: RouteModel.remaining(trip, flow.tripT))
                    .stroke(Theme.accent, style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round))
            }
            if s.rawValue <= Screen.driver.rawValue {
                Annotation("", coordinate: RouteModel.pickup) { PickupDot(radar: s == .finding) }
            }
            if s.rawValue >= Screen.rides.rawValue {
                Annotation("", coordinate: RouteModel.destination, anchor: .bottom) { DestinationPin() }
            }
            if s == .driver || s == .trip {
                Annotation("", coordinate: flow.carPos) {
                    CarMarker().rotationEffect(.degrees(flow.carAngle))
                }
            }
        }
        .mapStyle(.standard(elevation: .realistic, emphasis: .muted, pointsOfInterest: .excludingAll))
        .mapControlVisibility(.hidden)
        .overlay(LinearGradient(colors: [Theme.bg.opacity(0.55), .clear, .clear, Theme.bg.opacity(0.35)], startPoint: .top, endPoint: .bottom).allowsHitTesting(false))
    }
}

struct PickupDot: View {
    var radar: Bool
    var body: some View {
        TimelineView(.animation) { tl in
            let t = tl.date.timeIntervalSinceReferenceDate
            ZStack {
                ForEach(0..<(radar ? 3 : 1), id: \.self) { i in
                    let p = (t / (radar ? 1.8 : 1.6) + Double(i) / 3).truncatingRemainder(dividingBy: 1)
                    Circle().stroke(Theme.mint.opacity(1 - p), lineWidth: radar ? 2.5 : 2)
                        .frame(width: 18 + p * (radar ? 190 : 46), height: 18 + p * (radar ? 190 : 46))
                    if radar { Circle().fill(Theme.mint.opacity(0.10 * (1 - p))).frame(width: 18 + p * 190, height: 18 + p * 190) }
                }
                Circle().fill(.white).frame(width: 20, height: 20)
                Circle().fill(Theme.mint).frame(width: 12, height: 12)
            }
            .frame(width: 220, height: 220)
        }
    }
}

struct DestinationPin: View {
    @State private var drop = false
    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Circle().fill(Theme.accent).frame(width: 38, height: 38).shadow(color: Theme.mint.opacity(0.6), radius: 10)
                Image(systemName: "flag.checkered").font(.system(size: 16, weight: .bold)).foregroundStyle(.black)
            }
            Rectangle().fill(Theme.mint).frame(width: 3, height: 14)
        }
        .offset(y: drop ? 0 : -40).opacity(drop ? 1 : 0)
        .onAppear { withAnimation(.spring(response: 0.5, dampingFraction: 0.5).delay(0.3)) { drop = true } }
    }
}

/// Top-down car, nose up (north) so rotation = heading.
struct CarMarker: View {
    var body: some View {
        ZStack {
            Circle().fill(Theme.mint.opacity(0.22)).frame(width: 58, height: 58).blur(radius: 6)
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(LinearGradient(colors: [.white, Color(hex: 0xD9DEE8)], startPoint: .top, endPoint: .bottom))
                .frame(width: 22, height: 40)
                .overlay(alignment: .top) { RoundedRectangle(cornerRadius: 4).fill(Color(hex: 0x1C2230)).frame(width: 17, height: 11).padding(.top, 6) }
                .overlay(alignment: .top) {
                    HStack(spacing: 10) { Capsule().fill(Theme.amber).frame(width: 5, height: 3); Capsule().fill(Theme.amber).frame(width: 5, height: 3) }
                        .padding(.top, 1.5)
                }
                .overlay(alignment: .bottom) { RoundedRectangle(cornerRadius: 3).fill(Color(hex: 0x1C2230)).frame(width: 14, height: 5).padding(.bottom, 5) }
                .shadow(color: .black.opacity(0.5), radius: 4, y: 2)
        }
    }
}
