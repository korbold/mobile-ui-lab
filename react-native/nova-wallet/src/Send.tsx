import { useEffect, useRef, useState } from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import Animated, {
  Easing, FadeIn, FadeInDown, FadeInUp, interpolate, useAnimatedStyle, useSharedValue, withRepeat, withSequence, withSpring, withTiming, ZoomIn,
} from 'react-native-reanimated';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { Back, Backspace, Chevrons } from './Icons';
import { useTap } from './Tap';
import { C, sleep, W, type ViewRef } from './theme';

const PEOPLE = [
  { n: 'Maya', i: 'MJ', c: [C.pink, C.orange] },
  { n: 'Leo', i: 'LK', c: [C.cyan, C.violet] },
  { n: 'Sofi', i: 'SR', c: [C.lime, C.cyan] },
  { n: 'Ian', i: 'IM', c: [C.orange, C.violet] },
  { n: 'Ava', i: 'AV', c: [C.violet, C.pink] },
];
const KEYS = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '.', '0', '<'];
const TRACK = W - 40;
const THUMB = 64;
const MAX = TRACK - THUMB - 8;

function Person({ p, i, selected }: { p: (typeof PEOPLE)[number]; i: number; selected: boolean }) {
  const s = useSharedValue(0);
  useEffect(() => {
    s.value = withSpring(selected ? 1 : 0, { damping: 10, stiffness: 180 });
  }, [selected, s]);
  const ring = useAnimatedStyle(() => ({ opacity: s.value, transform: [{ scale: 0.8 + s.value * 0.2 }] }));
  const av = useAnimatedStyle(() => ({ transform: [{ scale: 1 + s.value * 0.08 }] }));
  return (
    <Animated.View entering={ZoomIn.delay(150 + i * 70).springify().damping(10)} style={styles.person}>
      <View style={styles.avWrap}>
        <Animated.View style={[styles.ring, ring]}>
          <LinearGradient colors={[C.cyan, C.violet, C.pink]} start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }} style={StyleSheet.absoluteFill} />
          <View style={styles.ringHole} />
        </Animated.View>
        <Animated.View style={av}>
          <LinearGradient colors={p.c as [string, string]} start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }} style={styles.av}>
            <Text style={styles.avT}>{p.i}</Text>
          </LinearGradient>
        </Animated.View>
      </View>
      <Text style={[styles.pName, selected && { color: C.text }]}>{p.n}</Text>
    </Animated.View>
  );
}

function Key({ k, hit }: { k: string; hit: number }) {
  const f = useSharedValue(0);
  useEffect(() => {
    if (hit) f.value = withSequence(withTiming(1, { duration: 90 }), withTiming(0, { duration: 380 }));
  }, [hit, f]);
  const st = useAnimatedStyle(() => ({ transform: [{ scale: 1 - f.value * 0.12 }] }));
  const bg = useAnimatedStyle(() => ({ opacity: f.value }));
  return (
    <Animated.View style={[styles.key, st]}>
      <Animated.View style={[StyleSheet.absoluteFill, styles.keyFlash, bg]}>
        <LinearGradient colors={[C.violet, C.pink]} start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }} style={StyleSheet.absoluteFill} />
      </Animated.View>
      {k === '<' ? <Backspace color={C.text} /> : <Text style={styles.keyT}>{k}</Text>}
    </Animated.View>
  );
}

export default function Send({ onDone }: { onDone: (amount: string) => void }) {
  const insets = useSafeAreaInsets();
  const { tap } = useTap();
  const [sel, setSel] = useState(-1);
  const [amount, setAmount] = useState('');
  const [hits, setHits] = useState<Record<string, number>>({});
  const [sending, setSending] = useState(false);
  const personRef = useRef<ViewRef>(null);
  const keyRefs = useRef<Record<string, ViewRef | null>>({});
  const thumbRef = useRef<ViewRef>(null);
  const x = useSharedValue(0);
  const shimmer = useSharedValue(0);
  const caret = useSharedValue(1);

  useEffect(() => {
    shimmer.value = withRepeat(withTiming(1, { duration: 1500, easing: Easing.inOut(Easing.quad) }), -1);
    caret.value = withRepeat(withSequence(withTiming(0, { duration: 450 }), withTiming(1, { duration: 450 })), -1);
  }, [shimmer, caret]);

  useEffect(() => {
    let alive = true;
    (async () => {
      await sleep(1000);
      if (!alive) return;
      await tap(personRef, 0.5, 0.35);
      setSel(0);
      await sleep(800);
      for (const k of ['2', '5', '0']) {
        if (!alive) return;
        await tap({ current: keyRefs.current[k] });
        setHits((h) => ({ ...h, [k]: (h[k] ?? 0) + 1 }));
        setAmount((a) => a + k);
        await sleep(420);
      }
      await sleep(500);
      if (!alive) return;
      await tap(thumbRef);
      x.value = withTiming(MAX, { duration: 1000, easing: Easing.inOut(Easing.cubic) });
      await sleep(1100);
      if (!alive) return;
      setSending(true);
      await sleep(800);
      if (alive) onDone('250');
    })();
    return () => { alive = false; };
  }, [tap, x, onDone]);

  const thumb = useAnimatedStyle(() => ({ transform: [{ translateX: x.value }] }));
  const fill = useAnimatedStyle(() => ({ width: x.value + THUMB + 8 }));
  const label = useAnimatedStyle(() => ({
    opacity: interpolate(shimmer.value, [0, 0.5, 1], [0.45, 1, 0.45]) * (1 - x.value / MAX),
    transform: [{ translateX: x.value * 0.3 }],
  }));
  const caretSt = useAnimatedStyle(() => ({ opacity: caret.value }));

  const digits = amount === '' ? [] : amount.split('');

  return (
    <View style={[styles.root, { paddingTop: insets.top + 6 }]}>
      <LinearGradient colors={['rgba(255,79,216,0.18)', 'transparent']} style={styles.topGlow} />
      <Animated.View entering={FadeInDown.duration(450)} style={styles.header}>
        <View style={styles.iconBtn}><Back color={C.text} /></View>
        <Text style={styles.title}>Send money</Text>
        <View style={{ width: 46 }} />
      </Animated.View>

      <Text style={styles.label}>Send to</Text>
      <View style={styles.people}>
        {PEOPLE.map((p, i) => (
          <View key={p.n} ref={i === 0 ? personRef : undefined} collapsable={false}>
            <Person p={p} i={i} selected={sel === i} />
          </View>
        ))}
      </View>

      <View style={styles.amountBox}>
        <View style={styles.amountRow}>
          <Text style={[styles.cur, digits.length > 0 && { color: C.text }]}>$</Text>
          {digits.length === 0 && <Text style={[styles.amt, { color: C.muted }]}>0</Text>}
          {digits.map((d, i) => (
            <Animated.Text key={`${i}-${d}`} entering={FadeInUp.springify().damping(9).stiffness(220)} style={styles.amt}>{d}</Animated.Text>
          ))}
          <Animated.View style={[styles.caret, caretSt]} />
        </View>
        {sel >= 0 ? (
          <Animated.Text entering={FadeIn.duration(300)} style={styles.to}>to Maya Johnson · No fees ⚡</Animated.Text>
        ) : (
          <Text style={styles.to}>Balance $12,840.56</Text>
        )}
      </View>

      <View style={styles.pad}>
        {KEYS.map((k) => (
          <View key={k} ref={(r) => { keyRefs.current[k] = r; }} collapsable={false} style={styles.keyCell}>
            <Key k={k} hit={hits[k] ?? 0} />
          </View>
        ))}
      </View>

      <View style={[styles.track, { marginBottom: insets.bottom + 10 }]}>
        <Animated.View style={[styles.fill, fill]}>
          <LinearGradient colors={[C.violet, C.pink, C.orange]} start={{ x: 0, y: 0 }} end={{ x: 1, y: 0 }} style={StyleSheet.absoluteFill} />
        </Animated.View>
        <Animated.Text style={[styles.slideT, label]}>{sending ? 'Sending…' : `Slide to send $${amount || '0'}`}</Animated.Text>
        <Animated.View ref={thumbRef} style={[styles.thumb, thumb]}>
          <Chevrons color={C.violet} />
        </Animated.View>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, backgroundColor: C.bg, paddingHorizontal: 20 },
  topGlow: { position: 'absolute', left: 0, right: 0, top: 0, height: 320 },
  header: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  iconBtn: { width: 46, height: 46, borderRadius: 16, backgroundColor: C.surface, alignItems: 'center', justifyContent: 'center', borderWidth: 1, borderColor: C.line },
  title: { color: C.text, fontSize: 19, fontWeight: '800' },
  label: { color: C.muted, fontSize: 14, fontWeight: '700', marginTop: 24 },
  people: { flexDirection: 'row', justifyContent: 'space-between', marginTop: 14 },
  person: { alignItems: 'center', width: 70 },
  avWrap: { width: 70, height: 70, alignItems: 'center', justifyContent: 'center' },
  ring: { position: 'absolute', width: 70, height: 70, borderRadius: 35, overflow: 'hidden', alignItems: 'center', justifyContent: 'center' },
  ringHole: { width: 63, height: 63, borderRadius: 32, backgroundColor: C.bg },
  av: { width: 56, height: 56, borderRadius: 28, alignItems: 'center', justifyContent: 'center' },
  avT: { color: '#fff', fontWeight: '900', fontSize: 17 },
  pName: { color: C.muted, fontSize: 13, fontWeight: '700', marginTop: 6 },
  amountBox: { alignItems: 'center', marginTop: 26, marginBottom: 10 },
  amountRow: { flexDirection: 'row', alignItems: 'center', height: 96 },
  cur: { color: C.muted, fontSize: 44, fontWeight: '800', marginRight: 4, marginTop: -18 },
  amt: { color: C.text, fontSize: 84, fontWeight: '900', letterSpacing: -3 },
  caret: { width: 4, height: 64, borderRadius: 2, backgroundColor: C.pink, marginLeft: 6 },
  to: { color: C.muted, fontSize: 15, fontWeight: '700', marginTop: 4 },
  pad: { flexDirection: 'row', flexWrap: 'wrap', marginTop: 'auto', marginBottom: 18 },
  keyCell: { width: '33.33%', alignItems: 'center', paddingVertical: 5 },
  key: { width: 96, height: 64, borderRadius: 22, alignItems: 'center', justifyContent: 'center', overflow: 'hidden' },
  keyFlash: { borderRadius: 22, overflow: 'hidden' },
  keyT: { color: C.text, fontSize: 30, fontWeight: '700' },
  track: { height: THUMB + 8, borderRadius: (THUMB + 8) / 2, backgroundColor: C.surface2, justifyContent: 'center', overflow: 'hidden', borderWidth: 1, borderColor: C.line },
  fill: { position: 'absolute', left: 0, top: 0, bottom: 0, borderRadius: (THUMB + 8) / 2, overflow: 'hidden' },
  slideT: { position: 'absolute', left: 0, right: 0, textAlign: 'center', color: C.text, fontSize: 17, fontWeight: '800' },
  thumb: { position: 'absolute', left: 4, width: THUMB, height: THUMB, borderRadius: THUMB / 2, backgroundColor: '#fff', alignItems: 'center', justifyContent: 'center', shadowColor: C.pink, shadowOpacity: 0.8, shadowRadius: 14 },
});
