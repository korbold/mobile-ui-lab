import { useEffect } from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import Animated, {
  Easing, interpolate, useAnimatedStyle, useSharedValue, withDelay, withRepeat, withSequence, withSpring, withTiming,
} from 'react-native-reanimated';
import { C, H, W } from './theme';

const N = 36;
const R = 70;
const COLORS = [C.violet, C.pink, C.cyan, C.orange];

// deterministic pseudo-random so every take looks the same
const rnd = (i: number) => {
  const s = Math.sin(i * 12.9898 + 78.233) * 43758.5453;
  return s - Math.floor(s);
};

function Particle({ i }: { i: number }) {
  const p = useSharedValue(0);
  const a = (i / N) * Math.PI * 2;
  const sx = (rnd(i) - 0.5) * W * 1.4;
  const sy = (rnd(i + 99) - 0.5) * H * 1.1;
  const ex = Math.cos(a) * R;
  const ey = Math.sin(a) * R;
  useEffect(() => {
    p.value = withDelay(i * 18, withTiming(1, { duration: 1100, easing: Easing.out(Easing.cubic) }));
  }, [i, p]);
  const st = useAnimatedStyle(() => ({
    opacity: interpolate(p.value, [0, 0.2, 1], [0, 1, 1]),
    transform: [
      { translateX: interpolate(p.value, [0, 1], [sx, ex]) },
      { translateY: interpolate(p.value, [0, 1], [sy, ey]) },
      { scale: interpolate(p.value, [0, 0.8, 1], [0.4, 1.4, 1]) },
    ],
  }));
  return <Animated.View style={[styles.particle, { backgroundColor: COLORS[i % 4], shadowColor: COLORS[i % 4] }, st]} />;
}

function Letter({ ch, i }: { ch: string; i: number }) {
  const p = useSharedValue(0);
  useEffect(() => {
    p.value = withDelay(1500 + i * 90, withSpring(1, { damping: 9, stiffness: 160 }));
  }, [i, p]);
  const st = useAnimatedStyle(() => ({
    opacity: Math.min(1, p.value * 1.5),
    transform: [{ translateY: interpolate(p.value, [0, 1], [28, 0]) }, { scale: interpolate(p.value, [0, 1], [0.6, 1]) }],
  }));
  return <Animated.Text style={[styles.word, st]}>{ch}</Animated.Text>;
}

export default function Splash({ onDone }: { onDone: () => void }) {
  const ring = useSharedValue(0);
  const spin = useSharedValue(0);
  const glow = useSharedValue(0);
  const out = useSharedValue(0);

  useEffect(() => {
    ring.value = withDelay(1150, withSpring(1, { damping: 10, stiffness: 120 }));
    spin.value = withRepeat(withTiming(1, { duration: 2400, easing: Easing.linear }), -1);
    glow.value = withDelay(1200, withRepeat(withSequence(withTiming(1, { duration: 700 }), withTiming(0.4, { duration: 700 })), -1));
    out.value = withDelay(3100, withTiming(1, { duration: 520, easing: Easing.in(Easing.cubic) }));
    const t = setTimeout(onDone, 3550);
    return () => clearTimeout(t);
  }, [ring, spin, glow, out, onDone]);

  const logo = useAnimatedStyle(() => ({
    opacity: ring.value,
    transform: [{ scale: interpolate(ring.value, [0, 1], [0.3, 1]) }],
  }));
  const halo = useAnimatedStyle(() => ({
    opacity: ring.value * 0.9,
    transform: [{ rotate: `${spin.value * 360}deg` }, { scale: 1 + glow.value * 0.06 }],
  }));
  const bloom = useAnimatedStyle(() => ({ opacity: glow.value * 0.55 * ring.value }));
  const tag = useAnimatedStyle(() => ({ opacity: interpolate(ring.value, [0.6, 1], [0, 1], 'clamp') }));
  const exit = useAnimatedStyle(() => ({
    opacity: 1 - out.value,
    transform: [{ scale: interpolate(out.value, [0, 1], [1, 1.25]) }],
  }));

  return (
    <View style={styles.root}>
      <Animated.View style={[styles.center, exit]}>
        <Animated.View style={[styles.bloom, bloom]} />
        <View style={styles.particles}>
          {Array.from({ length: N }, (_, i) => <Particle key={i} i={i} />)}
        </View>
        <Animated.View style={[styles.halo, halo]}>
          <LinearGradient colors={[C.violet, C.pink, C.cyan, C.violet]} start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }} style={StyleSheet.absoluteFill} />
          <View style={styles.haloHole} />
        </Animated.View>
        <Animated.View style={[styles.logo, logo]}>
          <LinearGradient colors={[C.violet, C.pink]} start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }} style={styles.logoFill}>
            <Text style={styles.logoN}>N</Text>
          </LinearGradient>
        </Animated.View>
        <View style={styles.wordRow}>
          {'nova'.split('').map((ch, i) => <Letter key={i} ch={ch} i={i} />)}
        </View>
        <Animated.Text style={[styles.tag, tag]}>Money that moves at light speed</Animated.Text>
      </Animated.View>
    </View>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, backgroundColor: C.bg },
  center: { flex: 1, alignItems: 'center', justifyContent: 'center' },
  particles: { position: 'absolute', top: H / 2 - 60, left: W / 2, width: 0, height: 0 },
  particle: { position: 'absolute', width: 7, height: 7, borderRadius: 4, marginLeft: -3.5, marginTop: -3.5, shadowOpacity: 1, shadowRadius: 6 },
  bloom: { position: 'absolute', top: H / 2 - 60 - 130, width: 260, height: 260, borderRadius: 130, backgroundColor: C.violet, opacity: 0.4, shadowColor: C.pink, shadowRadius: 80, shadowOpacity: 1 },
  halo: { position: 'absolute', top: H / 2 - 60 - 58, width: 116, height: 116, borderRadius: 58, overflow: 'hidden', alignItems: 'center', justifyContent: 'center' },
  haloHole: { width: 106, height: 106, borderRadius: 53, backgroundColor: C.bg },
  logo: { position: 'absolute', top: H / 2 - 60 - 40, width: 80, height: 80, borderRadius: 26, overflow: 'hidden' },
  logoFill: { flex: 1, alignItems: 'center', justifyContent: 'center' },
  logoN: { color: '#fff', fontSize: 44, fontWeight: '900', letterSpacing: -2 },
  wordRow: { flexDirection: 'row', position: 'absolute', top: H / 2 + 40 },
  word: { color: C.text, fontSize: 52, fontWeight: '900', letterSpacing: -1.5 },
  tag: { position: 'absolute', top: H / 2 + 112, color: C.muted, fontSize: 16, fontWeight: '600' },
});
