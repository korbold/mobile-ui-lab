import MapKit
import SwiftUI

/// Real road routes from MapKit, fetched once at launch.
@MainActor
final class RouteModel: ObservableObject {
    static let pickup = CLLocationCoordinate2D(latitude: -0.18055, longitude: -78.48280)   // Parque La Carolina
    static let destination = CLLocationCoordinate2D(latitude: -0.20345, longitude: -78.49120) // Plaza Foch
    static let driverStart = CLLocationCoordinate2D(latitude: -0.17260, longitude: -78.47860)

    @Published var trip: [CLLocationCoordinate2D] = []
    @Published var approach: [CLLocationCoordinate2D] = []

    func load() async {
        trip = await Self.route(Self.pickup, Self.destination)
        approach = await Self.route(Self.driverStart, Self.pickup)
    }

    static func route(_ a: CLLocationCoordinate2D, _ b: CLLocationCoordinate2D) async -> [CLLocationCoordinate2D] {
        let req = MKDirections.Request()
        req.source = MKMapItem(placemark: MKPlacemark(coordinate: a))
        req.destination = MKMapItem(placemark: MKPlacemark(coordinate: b))
        req.transportType = .automobile
        if let r = try? await MKDirections(request: req).calculate().routes.first {
            let p = r.polyline
            var pts = [CLLocationCoordinate2D](repeating: .init(), count: p.pointCount)
            p.getCoordinates(&pts, range: NSRange(location: 0, length: p.pointCount))
            return densify(pts)
        }
        return densify([a, b])
    }

    /// Evenly spaced points so prefix-drawing and car motion look smooth.
    static func densify(_ pts: [CLLocationCoordinate2D], step: Double = 0.00012) -> [CLLocationCoordinate2D] {
        guard pts.count > 1 else { return pts }
        var out: [CLLocationCoordinate2D] = [pts[0]]
        for i in 1..<pts.count {
            let a = pts[i - 1], b = pts[i]
            let d = hypot(b.latitude - a.latitude, b.longitude - a.longitude)
            let n = max(1, Int(d / step))
            for k in 1...n {
                let t = Double(k) / Double(n)
                out.append(.init(latitude: a.latitude + (b.latitude - a.latitude) * t, longitude: a.longitude + (b.longitude - a.longitude) * t))
            }
        }
        return out
    }

    /// Cumulative distance along the route, so t maps to equal distance (constant speed).
    static func lengths(_ pts: [CLLocationCoordinate2D]) -> [Double] {
        var acc = [0.0]
        for i in 1..<max(1, pts.count) {
            acc.append(acc[i - 1] + hypot(pts[i].latitude - pts[i - 1].latitude, pts[i].longitude - pts[i - 1].longitude))
        }
        return acc
    }

    /// Interpolated position at fraction t of the route's length.
    static func point(_ pts: [CLLocationCoordinate2D], _ t: Double) -> CLLocationCoordinate2D {
        guard pts.count > 1 else { return pts.first ?? pickup }
        let acc = lengths(pts)
        let target = acc.last! * min(1, max(0, t))
        var lo = 0, hi = acc.count - 1
        while hi - lo > 1 { let m = (lo + hi) / 2; if acc[m] <= target { lo = m } else { hi = m } }
        let seg = acc[hi] - acc[lo]
        let f = seg > 0 ? (target - acc[lo]) / seg : 0
        let a = pts[lo], b = pts[hi]
        return .init(latitude: a.latitude + (b.latitude - a.latitude) * f, longitude: a.longitude + (b.longitude - a.longitude) * f)
    }

    /// Direction of travel (degrees, 0 = north, clockwise), looking a short distance behind and ahead.
    static func heading(_ pts: [CLLocationCoordinate2D], _ t: Double) -> Double {
        guard pts.count > 1 else { return 0 }
        let total = lengths(pts).last!
        let w = total > 0 ? min(0.03, 0.00022 / total) : 0.01   // ~25 m window
        let a = point(pts, max(0, t - w)), b = point(pts, min(1, t + w))
        return atan2(b.longitude - a.longitude, b.latitude - a.latitude) * 180 / .pi
    }

    /// Index of the last vertex at or before fraction t of the length.
    static func index(_ pts: [CLLocationCoordinate2D], _ t: Double) -> Int {
        let acc = lengths(pts), target = acc.last! * min(1, max(0, t))
        var lo = 0, hi = acc.count - 1
        while hi - lo > 1 { let m = (lo + hi) / 2; if acc[m] <= target { lo = m } else { hi = m } }
        return lo
    }

    /// Route from the start up to fraction t (ends exactly at the car / drawing head).
    static func prefix(_ pts: [CLLocationCoordinate2D], _ t: Double) -> [CLLocationCoordinate2D] {
        guard pts.count > 1 else { return pts }
        return Array(pts.prefix(index(pts, t) + 1)) + [point(pts, t)]
    }

    /// Route still ahead of fraction t (starts exactly at the car).
    static func remaining(_ pts: [CLLocationCoordinate2D], _ t: Double) -> [CLLocationCoordinate2D] {
        guard pts.count > 1 else { return pts }
        return [point(pts, t)] + Array(pts.suffix(from: min(pts.count - 1, index(pts, t) + 1)))
    }
}
