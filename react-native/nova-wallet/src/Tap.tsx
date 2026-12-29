import { createContext, useCallback, useContext, type ReactNode, type RefObject } from 'react';
import { StyleSheet, View } from 'react-native';
import Animated, { Easing, useAnimatedStyle, useSharedValue, withSequence, withTiming } from 'react-native-reanimated';
import { sleep, type ViewRef } from './theme';

type Target = { current: ViewRef | null };
type Ctx = { tap: (ref: Target, fx?: number, fy?: number) => Promise<void> };

const TapCtx = createContext<Ctx>({ tap: async () => {} });
export const useTap = () => useContext(TapCtx);

/** Shows a touch ripple where the autopilot "taps", like a finger on the screen. */
export function TapProvider({ children }: { children: ReactNode }) {
  const x = useSharedValue(0);
  const y = useSharedValue(0);
  const s = useSharedValue(0);
  const o = useSharedValue(0);

  const tap = useCallback(async (ref: Target, fx = 0.5, fy = 0.5) => {
    const r = await new Promise<{ x: number; y: number; w: number; h: number }>((res) => {
      if (!ref.current) return res({ x: 0, y: 0, w: 0, h: 0 });
      ref.current.measureInWindow((px, py, w, h) => res({ x: px, y: py, w, h }));
    });
    x.value = r.x + r.w * fx;
    y.value = r.y + r.h * fy;
    s.value = 0.5;
    s.value = withTiming(1.7, { duration: 560, easing: Easing.out(Easing.cubic) });
    o.value = withSequence(withTiming(0.95, { duration: 110 }), withTiming(0, { duration: 450 }));
    await sleep(150);
  }, [x, y, s, o]);

  const st = useAnimatedStyle(() => ({
    opacity: o.value,
    transform: [{ translateX: x.value - 22 }, { translateY: y.value - 22 }, { scale: s.value }],
  }));

  return (
    <TapCtx.Provider value={{ tap }}>
      <View style={{ flex: 1 }}>
        {children}
        <Animated.View pointerEvents="none" style={[styles.dot, st]} />
      </View>
    </TapCtx.Provider>
  );
}

const styles = StyleSheet.create({
  dot: {
    position: 'absolute',
    left: 0,
    top: 0,
    width: 44,
    height: 44,
    borderRadius: 22,
    backgroundColor: 'rgba(255,255,255,0.28)',
    borderWidth: 2,
    borderColor: 'rgba(255,255,255,0.85)',
  },
});
