# Glide — Ride-Hailing UI in SwiftUI

A dark, neon ride-hailing app built to showcase **micro-animations in SwiftUI** on top of **real MapKit routes** (Quito, Ecuador).

<p align="center"><img src="demo.gif" width="320" alt="Glide demo" /></p>

## What's animated

- **Splash & login** — the logo path draws itself, letters drop one by one, the phone number types in and the 6-digit code springs into place.
- **Search** — the caret blinks, suggestions slide in one after another and the tapped row ripples.
- **Choose a ride** — the route draws itself along the real streets, ride cards stagger in, the selected one expands with a transparent fare breakdown and the price counts up (`numericText`).
- **Payment sheet** — slides up, the radio dot springs from card to Apple Pay.
- **Finding a driver** — radar rings pulse on the pickup point while driver avatars pop in.
- **Driver & trip** — the car drives along the MapKit route at constant speed with ease-in/out, turns smoothly through corners and the camera follows it every frame; ETA ring and countdown update live.
- **Arrival** — stars spring in, the tip chip scales up and confetti bursts from a `Canvas`.

The app runs on autopilot (it taps and types by itself) so it can be screen-recorded without touching anything.

## Built with

- SwiftUI · MapKit for SwiftUI (`Map`, `MapPolyline`, `Annotation`, `MapCamera`) · `MKDirections`
- `TimelineView` + `Canvas` (radar, confetti), `symbolEffect`, `contentTransition(.numericText)`
- Zero third-party packages · iOS 18+

## Run it

Open `Glide.xcodeproj` in Xcode 26+, pick an iPhone simulator and press Run.

## Author

**Danny Barahona** — Flutter, React Native & SwiftUI developer.
Open to freelance projects: **korboldev@gmail.com** · TikTok [@korbold.dev](https://www.tiktok.com/@korbold.dev)

Part of [Mobile UI Lab](../..). Licensed under the MIT License.
