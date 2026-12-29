import MapKit
import SwiftUI

enum Screen: Int { case splash, login, home, search, rides, finding, driver, trip, arrived }

/// All demo state lives here so one autopilot script can drive every screen.
@MainActor
final class Flow: ObservableObject {
    @Published var screen: Screen = .splash
    @Published var camera: MapCameraPosition = .camera(MapCamera(centerCoordinate: RouteModel.pickup, distance: 2600, heading: 0, pitch: 50))

    // login
    @Published var phone = ""
    @Published var continueTap = 0
    @Published var showOTP = false
    @Published var otp: [String] = Array(repeating: "", count: 6)
    @Published var verified = false
    // home
    @Published var chips = 0
    @Published var searchTap = 0
    // search
    @Published var query = ""
    @Published var results = 0
    @Published var resultTap = 0
    // rides
    @Published var routeT: Double = 0
    @Published var sheetUp = false
    @Published var rideCards = 0
    @Published var selected = -1
    @Published var rideTap = [0, 0, 0]
    @Published var price: Double = 0
    @Published var breakdown = 0
    @Published var paymentTap = 0
    @Published var showPayment = false
    @Published var payChoice = 0
    @Published var payTap = [0, 0, 0]
    @Published var confirmTap = 0
    // finding
    @Published var avatars = 0
    @Published var found = false
    // driver
    @Published var approachT: Double = 0
    @Published var shareTap = 0
    @Published var toast = false
    // trip
    @Published var tripT: Double = 0
    @Published var carPos = RouteModel.driverStart
    @Published var carAngle: Double = 0      // screen-relative: route heading minus camera heading
    var camHeading: Double = 30
    var camPitch: Double = 50
    private var carHeading: Double?
    // arrived
    @Published var stars = 0
    @Published var tip = -1
    @Published var tipTap = [0, 0, 0, 0]
    @Published var confetti = false
    @Published var doneTap = 0

    let routes = RouteModel()

    func go(_ s: Screen) { withAnimation(.spring(response: 0.55, dampingFraction: 0.86)) { screen = s } }
    func fly(_ c: CLLocationCoordinate2D, _ d: Double, pitch: Double = 50, heading: Double = 0, _ dur: Double = 1.6) {
        withAnimation(.easeInOut(duration: dur)) { camera = .camera(MapCamera(centerCoordinate: c, distance: d, heading: heading, pitch: pitch)) }
    }

    /// Time-based 60 fps loop: progress follows the clock, not the number of sleeps.
    func animate(_ dur: Double, _ step: (Double) -> Void) async {
        let start = Date()
        while true {
            let t = min(1, Date().timeIntervalSince(start) / dur)
            step(t)
            if t >= 1 { break }
            await wait(1.0 / 60)
        }
    }

    /// Camera follows the car, keeping it in the upper part of the screen (above the bottom card).
    func follow(_ distance: Double, pitch: Double) {
        camPitch = pitch
        let h = camHeading * .pi / 180, off = distance * 0.0000011
        let c = CLLocationCoordinate2D(latitude: carPos.latitude - cos(h) * off, longitude: carPos.longitude - sin(h) * off)
        camera = .camera(MapCamera(centerCoordinate: c, distance: distance, heading: camHeading, pitch: pitch))
    }

    /// Ease in/out so the car pulls away and brakes like a real one.
    static func ease(_ t: Double) -> Double { t * t * (3 - 2 * t) }

    /// Move the car along a route; heading turns smoothly through corners.
    func placeCar(_ pts: [CLLocationCoordinate2D], _ t: Double) {
        carPos = RouteModel.point(pts, t)
        let target = RouteModel.heading(pts, t)
        if var h = carHeading {
            var d = (target - h).truncatingRemainder(dividingBy: 360)
            if d > 180 { d -= 360 } else if d < -180 { d += 360 }
            h += d * 0.18
            carHeading = h
        } else { carHeading = target }
        // pitched camera squashes the ground vertically: project the direction onto the screen
        let r = (carHeading! - camHeading) * .pi / 180
        carAngle = atan2(sin(r), cos(r) * cos(camPitch * .pi / 180)) * 180 / .pi
    }

    func run() async {
        async let load: Void = routes.load()
        await wait(3.3)
        // LOGIN
        go(.login); await wait(0.9)
        for ch in "+593 99 482 1067" { phone.append(ch); await wait(0.055) }
        await wait(0.35); continueTap += 1; await wait(0.35)
        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { showOTP = true }
        await wait(0.6)
        for (i, d) in ["4", "8", "2", "1", "9", "6"].enumerated() {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { otp[i] = d }
            await wait(0.17)
        }
        await wait(0.2)
        withAnimation(.spring(response: 0.45, dampingFraction: 0.55)) { verified = true }
        await wait(1.0)
        _ = await load
        // HOME
        go(.home)
        fly(RouteModel.pickup, 1800, pitch: 55, heading: 20, 2.2)
        for i in 1...4 { await wait(0.12); withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) { chips = i } }
        await wait(1.6); searchTap += 1; await wait(0.45)
        // SEARCH
        go(.search); await wait(0.6)
        for ch in "Plaza Foch" { query.append(ch); await wait(0.07) }
        for i in 1...4 { await wait(0.12); withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) { results = i } }
        await wait(0.7); resultTap += 1; await wait(0.45)
        // RIDES
        go(.rides)
        let trip = routes.trip
        let lats = trip.map(\.latitude), lons = trip.map(\.longitude)
        let minLat = lats.min() ?? -0.21, maxLat = lats.max() ?? -0.18
        let minLon = lons.min() ?? -78.5, maxLon = lons.max() ?? -78.48
        let spanLat = (maxLat - minLat) * 1.25
        // route occupies the top ~45% of the screen; the sheet covers the rest
        let region = MKCoordinateRegion(center: .init(latitude: minLat - spanLat * 0.25, longitude: (minLon + maxLon) / 2),
                                        span: .init(latitudeDelta: spanLat * 2.5, longitudeDelta: (maxLon - minLon) * 1.3))
        withAnimation(.easeInOut(duration: 1.6)) { camera = .region(region) }
        withAnimation(.spring(response: 0.6, dampingFraction: 0.85)) { sheetUp = true }
        Task { await animate(1.8) { t in routeT = 1 - pow(1 - t, 3) } }
        for i in 1...3 { await wait(0.14); withAnimation(.spring(response: 0.45, dampingFraction: 0.72)) { rideCards = i } }
        await wait(0.9)
        rideTap[1] += 1
        withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) { selected = 1 }
        for k in 1...24 { withAnimation(.snappy) { price = 6.80 * Double(k) / 24 }; await wait(0.03) }
        for i in 1...3 { await wait(0.18); withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) { breakdown = i } }
        await wait(1.0)
        paymentTap += 1; await wait(0.3)
        withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) { showPayment = true }
        await wait(1.0); payTap[1] += 1
        withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) { payChoice = 1 }
        await wait(0.9)
        withAnimation(.spring(response: 0.5, dampingFraction: 0.9)) { showPayment = false }
        await wait(0.7); confirmTap += 1; await wait(0.45)
        // FINDING
        go(.finding)
        fly(RouteModel.pickup, 1500, pitch: 50, heading: 30, 1.4)
        for i in 1...5 { await wait(0.35); withAnimation(.spring(response: 0.45, dampingFraction: 0.6)) { avatars = i } }
        await wait(0.6)
        withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) { found = true }
        await wait(1.1)
        // DRIVER
        go(.driver)
        let app = routes.approach
        camHeading = 30; carHeading = nil; placeCar(app, 0)
        withAnimation(.easeInOut(duration: 1.0)) { follow(1900, pitch: 50) }
        await wait(1.0)
        Task { await wait(2.2); shareTap += 1; await wait(0.3); withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) { toast = true }; await wait(2.0); withAnimation(.easeOut) { toast = false } }
        await animate(5.5) { t in let e = Flow.ease(t); approachT = e; placeCar(app, e); follow(1900, pitch: 50) }
        await wait(0.4)
        // TRIP
        go(.trip)
        // camera keeps a fixed heading and follows the car every frame (no jumps)
        camHeading = 0; carHeading = nil; placeCar(trip, 0)
        withAnimation(.easeInOut(duration: 0.8)) { follow(2000, pitch: 55) }
        await wait(0.8)
        await animate(6.0) { t in
            let e = Flow.ease(t)
            tripT = e
            placeCar(trip, e)
            follow(2000, pitch: 55)
        }
        await wait(0.4)
        // ARRIVED
        go(.arrived)
        fly(RouteModel.destination, 1200, pitch: 55, heading: 10, 1.4)
        await wait(0.8)
        for i in 1...5 { withAnimation(.spring(response: 0.35, dampingFraction: 0.45)) { stars = i }; await wait(0.16) }
        await wait(0.5); tipTap[1] += 1
        withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) { tip = 1 }
        await wait(0.4); confetti = true
        await wait(1.8); doneTap += 1
    }
}
