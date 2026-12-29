# Zippy — Delivery App UI in Flutter

A delivery app UI built to showcase **micro-animations in Flutter** — no animation packages, only the Flutter SDK.

<p align="center"><img src="demo.gif" width="320" alt="Zippy demo" /></p>

## What's animated

- **Splash** — city roads draw themselves, a courier rides the route, a circular reveal opens the logo and the letters drop in one by one.
- **Login** — floating parcels, an animated dashed route, staggered fields with focus glow, auto-typing, and a button that morphs into a loader and then a check.
- **Signing in** — blurred overlay with a bouncing delivery truck.
- **Dashboard** — balance count-up, a shine sweeping across the card, elastic action tiles and a live mini-map.
- **Tracking** — `Hero` transition into a full map, a route that follows the streets, an ETA bubble and a timeline that checks off as the courier moves.

The app runs on autopilot (it taps and types by itself) so it can be screen-recorded without touching anything.

## Built with

- `AnimationController`, staggered intervals with curves, `AnimatedBuilder`
- `CustomPainter` for the map, roads and route (`PathMetric` to move the courier along the path)
- `Hero`, `BackdropFilter`, implicit animations
- Zero third-party dependencies

## Run it

```bash
flutter pub get
flutter run
```

## Author

**Danny Barahona** — Flutter & React Native developer.
Open to freelance projects: **korboldev@gmail.com** · TikTok [@korbold.dev](https://www.tiktok.com/@korbold.dev)

Part of [Mobile UI Lab](../..). Licensed under the MIT License.
