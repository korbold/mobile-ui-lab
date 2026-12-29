import { forwardRef, useEffect } from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import Animated, {
  Easing, interpolate, type SharedValue, useAnimatedStyle, useSharedValue, withDelay, withRepeat, withSequence, withSpring, withTiming,
} from 'react-native-reanimated';
import { Contactless } from './Icons';
import { C, W, type ViewRef } from './theme';

export const CW = W - 40;
export const CH = CW * 0.6;

const Card = forwardRef<ViewRef, { flip: SharedValue<number> }>(function Card({ flip }, ref) {
  const enter = useSharedValue(0);
  const tilt = useSharedValue(0);
  const shine = useSharedValue(0);

  useEffect(() => {
    enter.value = withDelay(150, withSpring(1, { damping: 13, stiffness: 80 }));
    tilt.value = withRepeat(withTiming(1, { duration: 3000, easing: Easing.inOut(Easing.sin) }), -1, true);
    shine.value = withDelay(1000, withRepeat(withSequence(
      withTiming(1, { duration: 1300, easing: Easing.inOut(Easing.cubic) }),
      withDelay(1600, withTiming(0, { duration: 0 })),
    ), -1));
  }, [enter, tilt, shine]);

  const wrap = useAnimatedStyle(() => ({
    opacity: Math.min(1, enter.value * 1.4),
    transform: [
      { translateY: interpolate(enter.value, [0, 1], [140, 0]) + (tilt.value - 0.5) * 6 },
      { rotateZ: `${interpolate(enter.value, [0, 1], [-12, 0])}deg` },
      { scale: interpolate(enter.value, [0, 1], [0.7, 1]) },
    ],
  }));
  const front = useAnimatedStyle(() => ({
    opacity: flip.value < 0.5 ? 1 : 0,
    transform: [{ perspective: 1200 }, { rotateY: `${flip.value * 180 + (tilt.value - 0.5) * 12}deg` }],
  }));
  const back = useAnimatedStyle(() => ({
    opacity: flip.value < 0.5 ? 0 : 1,
    transform: [{ perspective: 1200 }, { rotateY: `${flip.value * 180 + 180 + (tilt.value - 0.5) * 12}deg` }],
  }));
  const sh = useAnimatedStyle(() => ({
    transform: [{ translateX: interpolate(shine.value, [0, 1], [-CW * 0.6, CW * 1.3]) }, { rotate: '20deg' }],
  }));

  return (
    <Animated.View ref={ref} style={[{ width: CW, height: CH }, wrap]}>
      {/* front */}
      <Animated.View style={[styles.face, front]}>
        <LinearGradient colors={['#4B2CFF', '#A93CFF', '#FF4FD8', '#FF8A3D']} locations={[0, 0.4, 0.75, 1]} start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }} style={StyleSheet.absoluteFill} />
        <View style={[styles.blob, { width: CW * 0.9, height: CW * 0.9, right: -CW * 0.35, top: -CW * 0.45 }]} />
        <View style={[styles.blob, { width: CW * 0.6, height: CW * 0.6, left: -CW * 0.2, bottom: -CW * 0.38 }]} />
        <Animated.View style={[styles.shine, sh]}>
          <LinearGradient colors={['transparent', 'rgba(255,255,255,0.45)', 'transparent']} start={{ x: 0, y: 0.5 }} end={{ x: 1, y: 0.5 }} style={StyleSheet.absoluteFill} />
        </Animated.View>
        <View style={styles.row}>
          <Text style={styles.brand}>nova</Text>
          <Contactless color="rgba(255,255,255,0.9)" />
        </View>
        <LinearGradient colors={['#FFE08A', '#E0A93A', '#FFF1C2']} start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }} style={styles.chip}>
          <View style={styles.chipLine} />
          <View style={[styles.chipLine, { top: 22 }]} />
        </LinearGradient>
        <Text style={styles.number}>••••  ••••  ••••  4821</Text>
        <View style={[styles.row, { marginTop: 'auto' }]}>
          <View>
            <Text style={styles.label}>CARD HOLDER</Text>
            <Text style={styles.value}>ALEX RIVERA</Text>
          </View>
          <View>
            <Text style={styles.label}>EXPIRES</Text>
            <Text style={styles.value}>12/29</Text>
          </View>
          <View style={{ flexDirection: 'row' }}>
            <View style={[styles.circle, { backgroundColor: 'rgba(255,255,255,0.85)' }]} />
            <View style={[styles.circle, { backgroundColor: 'rgba(255,255,255,0.45)', marginLeft: -14 }]} />
          </View>
        </View>
      </Animated.View>
      {/* back */}
      <Animated.View style={[styles.face, back]}>
        <LinearGradient colors={['#1B1640', '#2A1B5C', '#3D1F6B']} start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }} style={StyleSheet.absoluteFill} />
        <View style={styles.strip} />
        <View style={styles.sign}>
          <View style={styles.signLines} />
          <View style={styles.cvv}><Text style={styles.cvvText}>742</Text></View>
        </View>
        <Text style={[styles.label, { marginTop: 18 }]}>CARD NUMBER</Text>
        <Text style={[styles.value, { fontSize: 19, letterSpacing: 2 }]}>5412  7730  9015  4821</Text>
        <Text style={[styles.label, { marginTop: 'auto' }]}>Virtual card · Freeze anytime in the app</Text>
      </Animated.View>
    </Animated.View>
  );
});

export default Card;

const styles = StyleSheet.create({
  glow: { position: 'absolute', left: 24, right: 24, top: 30, bottom: -10, borderRadius: 30, backgroundColor: C.pink, shadowColor: C.pink, shadowOpacity: 1, shadowRadius: 34, shadowOffset: { width: 0, height: 16 } },
  face: { position: 'absolute', width: CW, height: CH, borderRadius: 28, overflow: 'hidden', padding: 22, backfaceVisibility: 'hidden' },
  blob: { position: 'absolute', borderRadius: 999, backgroundColor: 'rgba(255,255,255,0.12)' },
  shine: { position: 'absolute', top: -CH * 0.5, width: 90, height: CH * 2 },
  row: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  brand: { color: '#fff', fontSize: 28, fontWeight: '900', letterSpacing: -1 },
  chip: { width: 48, height: 36, borderRadius: 9, marginTop: 18, overflow: 'hidden' },
  chipLine: { position: 'absolute', left: 0, right: 0, top: 12, height: 1.5, backgroundColor: 'rgba(120,80,10,0.45)' },
  number: { color: '#fff', fontSize: 22, fontWeight: '700', letterSpacing: 1.5, marginTop: 18 },
  label: { color: 'rgba(255,255,255,0.65)', fontSize: 11, fontWeight: '700', letterSpacing: 1 },
  value: { color: '#fff', fontSize: 15, fontWeight: '800', marginTop: 3, letterSpacing: 0.5 },
  circle: { width: 30, height: 30, borderRadius: 15 },
  strip: { height: 44, backgroundColor: '#0A0818', marginHorizontal: -22, marginTop: 4 },
  sign: { flexDirection: 'row', alignItems: 'center', marginTop: 18 },
  signLines: { flex: 1, height: 38, borderRadius: 6, backgroundColor: 'rgba(255,255,255,0.85)' },
  cvv: { width: 62, height: 38, borderRadius: 6, backgroundColor: '#fff', marginLeft: 8, alignItems: 'center', justifyContent: 'center' },
  cvvText: { fontSize: 17, fontWeight: '900', color: C.bg, fontStyle: 'italic' },
});
