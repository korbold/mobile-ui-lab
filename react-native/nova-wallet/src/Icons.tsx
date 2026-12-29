import Svg, { Path, Circle, Rect } from 'react-native-svg';

type P = { size?: number; color?: string; stroke?: number };

export const Bell = ({ size = 22, color = '#fff', stroke = 2 }: P) => (
  <Svg width={size} height={size} viewBox="0 0 24 24" fill="none">
    <Path d="M6 16V11a6 6 0 1 1 12 0v5l1.5 2h-15L6 16Z" stroke={color} strokeWidth={stroke} strokeLinejoin="round" />
    <Path d="M10 20a2 2 0 0 0 4 0" stroke={color} strokeWidth={stroke} strokeLinecap="round" />
  </Svg>
);

export const ArrowUp = ({ size = 22, color = '#fff', stroke = 2.4 }: P) => (
  <Svg width={size} height={size} viewBox="0 0 24 24" fill="none">
    <Path d="M7 17 17 7M9 7h8v8" stroke={color} strokeWidth={stroke} strokeLinecap="round" strokeLinejoin="round" />
  </Svg>
);

export const ArrowDown = ({ size = 22, color = '#fff', stroke = 2.4 }: P) => (
  <Svg width={size} height={size} viewBox="0 0 24 24" fill="none">
    <Path d="M17 7 7 17M15 17H7V9" stroke={color} strokeWidth={stroke} strokeLinecap="round" strokeLinejoin="round" />
  </Svg>
);

export const Swap = ({ size = 22, color = '#fff', stroke = 2.2 }: P) => (
  <Svg width={size} height={size} viewBox="0 0 24 24" fill="none">
    <Path d="M4 8h14l-3-3M20 16H6l3 3" stroke={color} strokeWidth={stroke} strokeLinecap="round" strokeLinejoin="round" />
  </Svg>
);

export const Grid = ({ size = 22, color = '#fff', stroke = 2 }: P) => (
  <Svg width={size} height={size} viewBox="0 0 24 24" fill="none">
    <Rect x="4" y="4" width="6.5" height="6.5" rx="2" stroke={color} strokeWidth={stroke} />
    <Rect x="13.5" y="4" width="6.5" height="6.5" rx="2" stroke={color} strokeWidth={stroke} />
    <Rect x="4" y="13.5" width="6.5" height="6.5" rx="2" stroke={color} strokeWidth={stroke} />
    <Rect x="13.5" y="13.5" width="6.5" height="6.5" rx="2" stroke={color} strokeWidth={stroke} />
  </Svg>
);

export const Back = ({ size = 22, color = '#fff', stroke = 2.4 }: P) => (
  <Svg width={size} height={size} viewBox="0 0 24 24" fill="none">
    <Path d="M15 5 8 12l7 7" stroke={color} strokeWidth={stroke} strokeLinecap="round" strokeLinejoin="round" />
  </Svg>
);

export const Chevrons = ({ size = 22, color = '#fff', stroke = 2.6 }: P) => (
  <Svg width={size} height={size} viewBox="0 0 24 24" fill="none">
    <Path d="m6 6 6 6-6 6M13 6l6 6-6 6" stroke={color} strokeWidth={stroke} strokeLinecap="round" strokeLinejoin="round" />
  </Svg>
);

export const Contactless = ({ size = 26, color = '#fff' }: P) => (
  <Svg width={size} height={size} viewBox="0 0 24 24" fill="none">
    {[4, 8, 12].map((r, i) => (
      <Path key={i} d={`M${6 + r * 0.55} ${12 - r * 0.75}a${r} ${r} 0 0 1 0 ${r * 1.5}`} stroke={color} strokeWidth={2} strokeLinecap="round" opacity={1 - i * 0.2} />
    ))}
  </Svg>
);

export const Backspace = ({ size = 24, color = '#fff' }: P) => (
  <Svg width={size} height={size} viewBox="0 0 24 24" fill="none">
    <Path d="M9 5h11v14H9l-6-7 6-7Z" stroke={color} strokeWidth={2} strokeLinejoin="round" />
    <Path d="m12 9 5 6M17 9l-5 6" stroke={color} strokeWidth={2} strokeLinecap="round" />
  </Svg>
);

export const Dot = ({ size = 8, color = '#fff' }: P) => (
  <Svg width={size} height={size}>
    <Circle cx={size / 2} cy={size / 2} r={size / 2} fill={color} />
  </Svg>
);
