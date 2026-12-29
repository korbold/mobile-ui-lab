import { Dimensions } from 'react-native';

export const C = {
  bg: '#07060F',
  surface: '#121022',
  surface2: '#1A1730',
  line: 'rgba(255,255,255,0.08)',
  text: '#F4F2FF',
  muted: '#8A86A8',
  violet: '#7B5CFF',
  pink: '#FF4FD8',
  cyan: '#2FE6FF',
  lime: '#B8FF3C',
  orange: '#FF8A3D',
};

export const NEON = [C.violet, C.pink, C.orange] as const;
export const { width: W, height: H } = Dimensions.get('window');

export const sleep = (ms: number) => new Promise<void>((r) => setTimeout(r, ms));

export function money(v: number) {
  const fixed = Math.abs(v).toFixed(2);
  const [int, dec] = fixed.split('.');
  const withCommas = int.replace(/\B(?=(\d{3})+(?!\d))/g, ',');
  return { int: withCommas, dec };
}

import type { ComponentRef } from 'react';
import type { View } from 'react-native';
export type ViewRef = ComponentRef<typeof View>;
