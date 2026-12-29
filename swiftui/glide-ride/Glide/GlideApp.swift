import MapKit
import SwiftUI

@main
struct GlideApp: App {
    @StateObject private var flow = Flow()
    var body: some Scene {
        WindowGroup {
            RootView().environmentObject(flow).preferredColorScheme(.dark)
                .task { await flow.run() }
        }
    }
}

struct RootView: View {
    @EnvironmentObject var flow: Flow
    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            if flow.screen.rawValue >= Screen.home.rawValue {
                GlideMap().ignoresSafeArea().transition(.opacity)
            }
            Group {
                switch flow.screen {
                case .splash: SplashView()
                case .login: LoginView()
                case .home: HomeView()
                case .search: SearchView()
                case .rides: RidesView()
                case .finding: FindingView()
                case .driver: DriverView()
                case .trip: TripView()
                case .arrived: ArrivedView()
                }
            }
            .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 24)), removal: .opacity))
        }
    }
}
