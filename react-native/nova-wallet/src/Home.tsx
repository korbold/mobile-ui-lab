import { type ReactNode, useEffect, useRef, useState } from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import Animated, {
  FadeInDown, useAnimatedStyle, useSharedValue, withRepeat, withSequence, withSpring, withTiming, ZoomIn,
} from 'react-native-reanimated';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import Card from './Card';
import Chart from './Chart';
import { ArrowDown, ArrowUp, Bell, Grid, Swap } from './Icons';
import { useTap } from './Tap';
import { C, money, sleep, W, type ViewRef } from './theme';
import { useCountUp } from './useCountUp';

const TABS = ['1D', '1W', '1M', '1Y'];
const DATA = [
  [12, 14, 13, 17, 16, 19, 18, 22, 21, 24],
  [10, 13, 12, 11, 16, 15, 19, 17, 21, 25],
  [8, 11, 15, 12, 18, 16, 14, 21, 19, 27],
  [5, 9, 8, 13, 12, 17, 20, 18, 24, 29],
];
const TX = [
  { icon: '☕', name: 'Coffee Lab', when: 'Today · 9:12 AM', amt: -4.8, c: [C.orange, C.pink] },
  { icon: '🎧', name: 'Music Plus', when: 'Yesterday', amt: -9.99, c: [C.violet, C.cyan] },
  { icon: '💼', name: 'Salary · Korbold Inc', when: 'Dec 26', amt: 3200, c: [C.lime, C.cyan] },
];
const TAB_W = (W - 40 - 8) / 4;

function Action({ label, children, colors, pressed, delay }: { label: string; children: ReactNode; colors: string[]; pressed: number; delay: number }) {
  const s = useSharedValue(1);
  useEffect(() => {
    if (pressed) s.value = withSequence(withTiming(0.82, { duration: 110 }), withSpring(1, { damping: 6, stiffness: 220 }));
  }, [pressed, s]);
  const st = useAnimatedStyle(() => ({ transform: [{ scale: s.value }] }));
  return (
    <Animated.View entering={ZoomIn.delay(delay).springify().damping(9)} style={styles.action}>
      <Animated.View style={st}>
        <LinearGradient colors={colors as [string, string]} start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }} style={styles.actionBtn}>
          {children}
        </LinearGradient>
      </Animated.View>
      <Text style={styles.actionLabel}>{label}</Text>
    </Animated.View>
  );
}

export default function Home({ onSend }: { onSend: () => void }) {
  const insets = useSafeAreaInsets();
  const { tap } = useTap();
  const flip = useSharedValue(0);
  const [tab, setTab] = useState(1);
  const [sendHit, setSendHit] = useState(0);
  const cardRef = useRef<ViewRef>(null);
  const sendRef = useRef<ViewRef>(null);
  const tabRef = useRef<ViewRef>(null);
  const balance = useCountUp(12840.56, 1700, 700);
  const { int, dec } = money(balance);

  const pill = useSharedValue(TAB_W * 1);
  const ping = useSharedValue(0);
  const bell = useSharedValue(0);

  useEffect(() => {
    ping.value = withRepeat(withTiming(1, { duration: 1400 }), -1);
    bell.value = withRepeat(withSequence(withTiming(1, { duration: 90 }), withTiming(-1, { duration: 180 }), withTiming(0, { duration: 90 }), withTiming(0, { duration: 2200 })), -1);
  }, [ping, bell]);

  useEffect(() => {
    pill.value = withSpring(TAB_W * tab, { damping: 14, stiffness: 160 });
  }, [tab, pill]);

  useEffect(() => {
    let alive = true;
    (async () => {
      await sleep(3200);
      if (!alive) return;
      await tap(cardRef);
      flip.value = withSpring(1, { damping: 14, stiffness: 70 });
      await sleep(2300);
      if (!alive) return;
      await tap(cardRef);
      flip.value = withSpring(0, { damping: 14, stiffness: 70 });
      await sleep(1500);
      if (!alive) return;
      await tap(tabRef, (TAB_W * 2.5 + 4) / (W - 40));
      setTab(2);
      await sleep(2000);
      if (!alive) return;
      await tap(sendRef);
      setSendHit((h) => h + 1);
      await sleep(380);
      if (alive) onSend();
    })();
    return () => { alive = false; };
  }, [tap, flip, onSend]);

  const pillSt = useAnimatedStyle(() => ({ transform: [{ translateX: pill.value }] }));
  const pingSt = useAnimatedStyle(() => ({ opacity: 1 - ping.value, transform: [{ scale: 1 + ping.value * 1.6 }] }));
  const bellSt = useAnimatedStyle(() => ({ transform: [{ rotate: `${bell.value * 16}deg` }] }));
  const up = { opacity: balance / 12840.56, transform: [{ scale: 0.8 + 0.2 * (balance / 12840.56) }] };

  return (
    <View style={[styles.root, { paddingTop: insets.top + 6 }]}>
      <LinearGradient colors={['rgba(123,92,255,0.25)', 'transparent']} style={styles.topGlow} />
      <Animated.View entering={FadeInDown.duration(500)} style={styles.header}>
        <LinearGradient colors={[C.cyan, C.violet]} style={styles.avatar}><Text style={styles.avatarT}>A</Text></LinearGradient>
        <View style={{ flex: 1, marginLeft: 12 }}>
          <Text style={styles.hello}>Good evening</Text>
          <Text style={styles.name}>Alex Rivera ✨</Text>
        </View>
        <View style={styles.bellBox}>
          <Animated.View style={bellSt}><Bell color={C.text} /></Animated.View>
          <View style={styles.badgeWrap}>
            <Animated.View style={[styles.badge, styles.badgePing, pingSt]} />
            <View style={styles.badge} />
          </View>
        </View>
      </Animated.View>

      <View style={{ alignItems: 'center', marginTop: 14 }}>
        <Card ref={cardRef} flip={flip} />
      </View>

      <View style={styles.actions}>
        <View ref={sendRef} collapsable={false}>
          <Action label="Send" colors={[C.violet, C.pink]} pressed={sendHit} delay={500}><ArrowUp /></Action>
        </View>
        <Action label="Receive" colors={[C.cyan, C.violet]} pressed={0} delay={580}><ArrowDown /></Action>
        <Action label="Swap" colors={[C.orange, C.pink]} pressed={0} delay={660}><Swap /></Action>
        <Action label="More" colors={['#2B2747', '#3A3560']} pressed={0} delay={740}><Grid /></Action>
      </View>

      <Animated.View entering={FadeInDown.delay(700).springify().damping(14)} style={styles.panel}>
        <View style={styles.balRow}>
          <View>
            <Text style={styles.balLabel}>Total balance</Text>
            <Text style={styles.bal}>${int}<Text style={styles.balDec}>.{dec}</Text></Text>
          </View>
          <Animated.View style={[styles.chip, up]}><Text style={styles.chipT}>▲ 8.2%</Text></Animated.View>
        </View>
        <View ref={tabRef} collapsable={false} style={styles.tabs}>
          <Animated.View style={[styles.pill, pillSt]}>
            <LinearGradient colors={[C.violet, C.pink]} start={{ x: 0, y: 0 }} end={{ x: 1, y: 0 }} style={StyleSheet.absoluteFill} />
          </Animated.View>
          {TABS.map((t, i) => (
            <Text key={t} style={[styles.tab, i === tab && { color: '#fff' }]}>{t}</Text>
          ))}
        </View>
        <Chart data={DATA[tab]} width={W - 72} height={88} />
      </Animated.View>

      <Text style={styles.section}>Recent activity</Text>
      {TX.map((t, i) => (
        <Animated.View key={t.name} entering={FadeInDown.delay(900 + i * 110).springify().damping(13)} style={styles.tx}>
          <LinearGradient colors={t.c as [string, string]} start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }} style={styles.txIcon}>
            <Text style={{ fontSize: 20 }}>{t.icon}</Text>
          </LinearGradient>
          <View style={{ flex: 1, marginLeft: 12 }}>
            <Text style={styles.txName}>{t.name}</Text>
            <Text style={styles.txWhen}>{t.when}</Text>
          </View>
          <Text style={[styles.txAmt, t.amt > 0 && { color: C.lime }]}>
            {t.amt > 0 ? '+' : '−'}${money(t.amt).int}.{money(t.amt).dec}
          </Text>
        </Animated.View>
      ))}
    </View>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, backgroundColor: C.bg, paddingHorizontal: 20 },
  topGlow: { position: 'absolute', left: 0, right: 0, top: 0, height: 360 },
  header: { flexDirection: 'row', alignItems: 'center' },
  avatar: { width: 46, height: 46, borderRadius: 23, alignItems: 'center', justifyContent: 'center' },
  avatarT: { color: '#fff', fontWeight: '900', fontSize: 19 },
  hello: { color: C.muted, fontSize: 13, fontWeight: '600' },
  name: { color: C.text, fontSize: 19, fontWeight: '800', marginTop: 1 },
  bellBox: { width: 46, height: 46, borderRadius: 16, backgroundColor: C.surface, alignItems: 'center', justifyContent: 'center', borderWidth: 1, borderColor: C.line },
  badgeWrap: { position: 'absolute', top: 11, right: 12 },
  badge: { width: 9, height: 9, borderRadius: 5, backgroundColor: C.pink },
  badgePing: { position: 'absolute' },
  actions: { flexDirection: 'row', justifyContent: 'space-between', marginTop: 18, paddingHorizontal: 6 },
  action: { alignItems: 'center', width: 76 },
  actionBtn: { width: 60, height: 60, borderRadius: 22, alignItems: 'center', justifyContent: 'center' },
  actionLabel: { color: C.text, fontSize: 13, fontWeight: '700', marginTop: 8 },
  panel: { marginTop: 14, backgroundColor: C.surface, borderRadius: 26, padding: 16, borderWidth: 1, borderColor: C.line },
  balRow: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  balLabel: { color: C.muted, fontSize: 13, fontWeight: '600' },
  bal: { color: C.text, fontSize: 32, fontWeight: '900', letterSpacing: -1, marginTop: 2 },
  balDec: { color: C.muted, fontSize: 20 },
  chip: { backgroundColor: 'rgba(184,255,60,0.14)', paddingHorizontal: 10, paddingVertical: 6, borderRadius: 12 },
  chipT: { color: C.lime, fontWeight: '800', fontSize: 13 },
  tabs: { flexDirection: 'row', backgroundColor: C.surface2, borderRadius: 14, padding: 4, marginVertical: 10 },
  pill: { position: 'absolute', top: 4, left: 4, width: TAB_W, height: 30, borderRadius: 11, overflow: 'hidden' },
  tab: { width: TAB_W, height: 30, lineHeight: 30, textAlign: 'center', color: C.muted, fontWeight: '800', fontSize: 13 },
  section: { color: C.text, fontSize: 17, fontWeight: '800', marginTop: 14, marginBottom: 2 },
  tx: { flexDirection: 'row', alignItems: 'center', paddingVertical: 6 },
  txIcon: { width: 46, height: 46, borderRadius: 16, alignItems: 'center', justifyContent: 'center' },
  txName: { color: C.text, fontSize: 15, fontWeight: '700' },
  txWhen: { color: C.muted, fontSize: 12, marginTop: 2 },
  txAmt: { color: C.text, fontSize: 15, fontWeight: '800' },
});
