import { useEffect, useMemo } from 'react';
import Animated, { Easing, useAnimatedProps, useSharedValue, withRepeat, withTiming } from 'react-native-reanimated';
import Svg, { Circle, Defs, LinearGradient as SvgGrad, Path, Stop } from 'react-native-svg';
import { C } from './theme';

const AnimatedPath = Animated.createAnimatedComponent(Path);
const AnimatedCircle = Animated.createAnimatedComponent(Circle);

function build(data: number[], w: number, h: number) {
  const min = Math.min(...data);
  const max = Math.max(...data);
  const pts = data.map((v, i) => ({
    x: (i / (data.length - 1)) * w,
    y: h - 10 - ((v - min) / (max - min || 1)) * (h - 26),
  }));
  let d = `M${pts[0].x} ${pts[0].y}`;
  let len = 0;
  for (let i = 0; i < pts.length - 1; i++) {
    const p0 = pts[i - 1] ?? pts[i];
    const p1 = pts[i];
    const p2 = pts[i + 1];
    const p3 = pts[i + 2] ?? p2;
    const c1x = p1.x + (p2.x - p0.x) / 6;
    const c1y = p1.y + (p2.y - p0.y) / 6;
    const c2x = p2.x - (p3.x - p1.x) / 6;
    const c2y = p2.y - (p3.y - p1.y) / 6;
    d += ` C${c1x} ${c1y} ${c2x} ${c2y} ${p2.x} ${p2.y}`;
    len += Math.hypot(p2.x - p1.x, p2.y - p1.y);
  }
  const area = `${d} L${w} ${h} L0 ${h} Z`;
  return { d, area, len: len * 1.08, xs: pts.map((p) => p.x), ys: pts.map((p) => p.y) };
}

export default function Chart({ data, width, height }: { data: number[]; width: number; height: number }) {
  const { d, area, len, xs, ys } = useMemo(() => build(data, width, height), [data, width, height]);
  const p = useSharedValue(0);
  const pulse = useSharedValue(0);

  useEffect(() => {
    p.value = 0;
    p.value = withTiming(1, { duration: 1500, easing: Easing.out(Easing.cubic) });
    pulse.value = withRepeat(withTiming(1, { duration: 1300, easing: Easing.out(Easing.quad) }), -1);
  }, [data, p, pulse]);

  const line = useAnimatedProps(() => ({ strokeDashoffset: len * (1 - p.value) }));
  const fill = useAnimatedProps(() => ({ opacity: p.value }));
  const dotPos = () => {
    'worklet';
    const f = p.value * (xs.length - 1);
    const i = Math.min(xs.length - 2, Math.floor(f));
    const t = f - i;
    return { x: xs[i] + (xs[i + 1] - xs[i]) * t, y: ys[i] + (ys[i + 1] - ys[i]) * t };
  };
  const dot = useAnimatedProps(() => {
    const q = dotPos();
    return { cx: q.x, cy: q.y };
  });
  const ring = useAnimatedProps(() => {
    const q = dotPos();
    return { cx: q.x, cy: q.y, r: 6 + pulse.value * 14, opacity: (1 - pulse.value) * 0.8 };
  });

  return (
    <Svg width={width} height={height}>
      <Defs>
        <SvgGrad id="stroke" x1="0" y1="0" x2="1" y2="0">
          <Stop offset="0" stopColor={C.cyan} />
          <Stop offset="0.5" stopColor={C.violet} />
          <Stop offset="1" stopColor={C.pink} />
        </SvgGrad>
        <SvgGrad id="area" x1="0" y1="0" x2="0" y2="1">
          <Stop offset="0" stopColor={C.violet} stopOpacity="0.45" />
          <Stop offset="1" stopColor={C.violet} stopOpacity="0" />
        </SvgGrad>
      </Defs>
      <AnimatedPath d={area} fill="url(#area)" animatedProps={fill} />
      <AnimatedPath d={d} stroke="url(#stroke)" strokeWidth={4} fill="none" strokeLinecap="round" strokeDasharray={[len, len]} animatedProps={line} />
      <AnimatedCircle fill={C.pink} animatedProps={ring} />
      <AnimatedCircle r={6} fill="#fff" stroke={C.pink} strokeWidth={3} animatedProps={dot} />
    </Svg>
  );
}
