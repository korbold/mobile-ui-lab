import { useEffect } from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import Animated, {
  Easing, FadeInDown, interpolate, useAnimatedProps, useAnimatedStyle, useSharedValue, withDelay, withRepeat, withSequence, withSpring, withTiming,
} from 'react-native-reanimated';
import Svg, { Path } from 'react-native-svg';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { C, money, W } from './theme';
import { useCountUp } from './useCountUp';

const AnimatedPath = Animated.createAnimatedComponent(Path);
const COLORS = [C.violet, C.pink, C.cyan, C.lime, C.orange, '#FFD84D'];
const rnd = (i: number) => {
  const s = Math.sin(i * 91.7 + 13.1) * 43758.5453;
  return s - Math.floor(s);
};

function Confetti({ i }: { i: number }) {
  const p = useSharedValue(0);
  const a = -Math.PI / 2 + (rnd(i) - 0.5) * Math.PI * 1.7;
  const v = 220 + rnd(i + 7) * 260;
  const spin = (rnd(i + 3) - 0.5) * 1440;
  const w = 7 + rnd(i + 5) * 7;
  useEffect(() => {
    p.value = withDelay(350, withTiming(1, { duration: 2200, easing: Easing.out(Easing.quad) }));
  }, [p]);
  const st = useAnimatedStyle(() => {
    const t = p.value;
    return {
      opacity: interpolate(t, [0, 0.05, 0.75, 1], [0, 1, 1, 0]),
      transform: [
        { translateX: Math.cos(a) * v * t },
        { translateY: Math.sin(a) * v * t + 520 * t * t },
        { rotate: `${spin * t}deg` },
        { scaleY: 0.5 + 0.5 * Math.abs(Math.cos(t * 12 + i)) },
      ],
    };
  });
  return <Animated.View style={[styles.conf, { width: w, height: w * 0.55 + 4, backgroundColor: COLORS[i % COLORS.length] }, st]} />;
}

function Ripple({ d }: { d: number }) {
  const p = useSharedValue(0);
  useEffect(() => {
    p.value = withDelay(300 + d, withRepeat(withTiming(1, { duration: 1800, easing: Easing.out(Easing.quad) }), -1));
  }, [p, d]);
  const st = useAnimatedStyle(() => ({ opacity: (1 - p.value) * 0.6, transform: [{ scale: 1 + p.value * 1.4 }] }));
  return <Animated.View style={[styles.ripple, st]} />;
}

export default function Success({ amount }: { amount: string }) {
  const insets = useSafeAreaInsets();
  const circle = useSharedValue(0);
  const check = useSharedValue(0);
  const glow = useSharedValue(0);
  const value = useCountUp(Number(amount), 1100, 450);
  const { int, dec } = money(value);

  useEffect(() => {
    circle.value = withSpring(1, { damping: 8, stiffness: 120 });
    check.value = withDelay(300, withTiming(1, { duration: 520, easing: Easing.out(Easing.cubic) }));
    glow.value = withDelay(1500, withRepeat(withSequence(withTiming(1, { duration: 900 }), withTiming(0, { duration: 900 })), -1));
  }, [circle, check, glow]);

  const circleSt = useAnimatedStyle(() => ({ transform: [{ scale: circle.value }, { rotate: `${(1 - circle.value) * -90}deg` }] }));
  const checkProps = useAnimatedProps(() => ({ strokeDashoffset: 60 * (1 - check.value) }));
  const btn = useAnimatedStyle(() => ({ shadowOpacity: 0.4 + glow.value * 0.5, transform: [{ scale: 1 + glow.value * 0.03 }] }));

  return (
    <View style={[styles.root, { paddingTop: insets.top + 40 }]}>
      <LinearGradient colors={['rgba(184,255,60,0.16)', 'transparent']} style={styles.topGlow} />
      <View style={styles.hero}>
        {[0, 600, 1200].map((d) => <Ripple key={d} d={d} />)}
        <View style={styles.confBox}>
          {Array.from({ length: 64 }, (_, i) => <Confetti key={i} i={i} />)}
        </View>
        <Animated.View style={[styles.circle, circleSt]}>
          <LinearGradient colors={[C.lime, C.cyan]} start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }} style={styles.circleFill}>
            <Svg width={64} height={64} viewBox="0 0 54 54">
              <AnimatedPath d="M14 28 l9 9 l17 -19" stroke={C.bg} strokeWidth={6} fill="none" strokeLinecap="round" strokeLinejoin="round" strokeDasharray={[60, 60]} animatedProps={checkProps} />
            </Svg>
          </LinearGradient>
        </Animated.View>
      </View>

      <Animated.Text entering={FadeInDown.delay(500).springify().damping(12)} style={styles.title}>Money sent!</Animated.Text>
      <Animated.Text entering={FadeInDown.delay(600).springify().damping(12)} style={styles.amount}>
        ${int}<Text style={styles.dec}>.{dec}</Text>
      </Animated.Text>
      <Animated.Text entering={FadeInDown.delay(700).springify().damping(12)} style={styles.to}>to Maya Johnson · arrived instantly ⚡</Animated.Text>

      <Animated.View entering={FadeInDown.delay(900).springify().damping(13)} style={styles.receipt}>
        {[
          ['Transaction ID', '#NV-48213'],
          ['Date', 'Dec 28, 9:41 PM'],
          ['Fee', '$0.00'],
          ['Card', 'Nova •••• 4821'],
        ].map(([k, v], i) => (
          <Animated.View key={k} entering={FadeInDown.delay(1050 + i * 90)} style={[styles.rRow, i > 0 && styles.rLine]}>
            <Text style={styles.rKey}>{k}</Text>
            <Text style={styles.rVal}>{v}</Text>
          </Animated.View>
        ))}
      </Animated.View>

      <Animated.View entering={FadeInDown.delay(1400).springify()} style={[styles.btnWrap, { marginBottom: insets.bottom + 10 }, btn]}>
        <LinearGradient colors={[C.violet, C.pink]} start={{ x: 0, y: 0 }} end={{ x: 1, y: 0 }} style={styles.btn}>
          <Text style={styles.btnT}>Done</Text>
        </LinearGradient>
      </Animated.View>
    </View>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, backgroundColor: C.bg, paddingHorizontal: 20, alignItems: 'center' },
  topGlow: { position: 'absolute', left: 0, right: 0, top: 0, height: 420 },
  hero: { width: 200, height: 200, alignItems: 'center', justifyContent: 'center', marginTop: 30 },
  ripple: { position: 'absolute', width: 130, height: 130, borderRadius: 65, borderWidth: 2, borderColor: C.lime },
  confBox: { position: 'absolute', left: 100, top: 100, width: 0, height: 0 },
  conf: { position: 'absolute', borderRadius: 2 },
  circle: { width: 130, height: 130, borderRadius: 65, overflow: 'hidden', shadowColor: C.lime },
  circleFill: { flex: 1, alignItems: 'center', justifyContent: 'center' },
  title: { color: C.text, fontSize: 32, fontWeight: '900', marginTop: 26, letterSpacing: -0.5 },
  amount: { color: C.text, fontSize: 60, fontWeight: '900', letterSpacing: -2, marginTop: 4 },
  dec: { color: C.muted, fontSize: 30 },
  to: { color: C.muted, fontSize: 15, fontWeight: '700', marginTop: 4 },
  receipt: { alignSelf: 'stretch', backgroundColor: C.surface, borderRadius: 24, paddingHorizontal: 18, paddingVertical: 6, marginTop: 30, borderWidth: 1, borderColor: C.line },
  rRow: { flexDirection: 'row', justifyContent: 'space-between', paddingVertical: 14 },
  rLine: { borderTopWidth: 1, borderTopColor: C.line },
  rKey: { color: C.muted, fontSize: 14, fontWeight: '600' },
  rVal: { color: C.text, fontSize: 14, fontWeight: '800' },
  btnWrap: { alignSelf: 'stretch', marginTop: 'auto', borderRadius: 24, shadowColor: C.pink, shadowRadius: 20, shadowOffset: { width: 0, height: 8 } },
  btn: { height: 64, borderRadius: 24, alignItems: 'center', justifyContent: 'center' },
  btnT: { color: '#fff', fontSize: 18, fontWeight: '900' },
});
