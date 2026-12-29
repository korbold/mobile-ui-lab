import { useCallback, useState } from 'react';
import { StatusBar } from 'expo-status-bar';
import { View } from 'react-native';
import Animated, { FadeIn, FadeOut } from 'react-native-reanimated';
import { SafeAreaProvider } from 'react-native-safe-area-context';
import Home from './src/Home';
import Send from './src/Send';
import Splash from './src/Splash';
import Success from './src/Success';
import { TapProvider } from './src/Tap';
import { C } from './src/theme';

type Screen = 'splash' | 'home' | 'send' | 'success';

export default function App() {
  const [screen, setScreen] = useState<Screen>('splash');
  const [amount, setAmount] = useState('0');
  const toHome = useCallback(() => setScreen('home'), []);
  const toSend = useCallback(() => setScreen('send'), []);
  const toSuccess = useCallback((a: string) => {
    setAmount(a);
    setScreen('success');
  }, []);

  return (
    <SafeAreaProvider>
      <StatusBar style="light" />
      <View style={{ flex: 1, backgroundColor: C.bg }}>
        <TapProvider>
          <Animated.View key={screen} entering={FadeIn.duration(420)} exiting={FadeOut.duration(250)} style={{ flex: 1 }}>
            {screen === 'splash' && <Splash onDone={toHome} />}
            {screen === 'home' && <Home onSend={toSend} />}
            {screen === 'send' && <Send onDone={toSuccess} />}
            {screen === 'success' && <Success amount={amount} />}
          </Animated.View>
        </TapProvider>
      </View>
    </SafeAreaProvider>
  );
}
