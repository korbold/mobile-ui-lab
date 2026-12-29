# Nova — Fintech Wallet UI in React Native

A neon fintech wallet UI built to showcase **micro-animations in React Native** with Expo and Reanimated.

<p align="center"><img src="demo.gif" width="320" alt="Nova demo" /></p>

## What's animated

- **Splash** — particles fly in and form a spinning ring, the logo springs in and the wordmark drops letter by letter.
- **3D card** — the card enters with a spring, a shine sweeps across it, and it flips in 3D to show the back (CVV).
- **Balance chart** — the SVG line draws itself with a pulsing dot; switching tabs slides the pill and redraws the curve.
- **Send money** — contacts pop in, the selected one gets a gradient ring, keypad keys flash, each digit springs in, and a slide-to-send thumb fills the track.
- **Success** — a check mark draws itself, ripples expand and 64 pieces of confetti burst out while the receipt slides up.

The app runs on autopilot (it taps by itself) so it can be screen-recorded without touching anything.

## Built with

- [Expo](https://expo.dev) SDK 58 · React Native 0.88 · TypeScript
- `react-native-reanimated` 4 (shared values, `useAnimatedStyle`, `useAnimatedProps`, layout animations)
- `react-native-svg` (chart, check mark, icons) · `expo-linear-gradient`

## Run it

Requires Node.js 22.13+.

```bash
npm install
npx expo run:ios   # generates the native ios/ folder
```

## Author

**Danny Barahona** — Flutter & React Native developer.
Open to freelance projects: **korboldev@gmail.com** · TikTok [@korbold.dev](https://www.tiktok.com/@korbold.dev)

Part of [Mobile UI Lab](../..). Licensed under the MIT License.
