import { useLayoutEffect, useMemo } from 'react'
import { ScrollView, ScrollViewContent, TapGestureRecognizer, View, useSafeAreaInsets } from 'nitro-ui-renderer'
import { createBottomTabNavigator, createStackNavigator, NavigationContainer, useNavigation, type StackNavigationProp } from 'nitro-ui-navigation'
import { Platform } from 'nitro-ui-core'
import { Text } from './Text'

type Routes = { Inbox: undefined; Detail: undefined }
const Stack = createStackNavigator<Routes>()
const Tab = createBottomTabNavigator<{ Main: undefined }>()

function Row({ text, color, onTap }: { text: string; color: string; onTap?: () => void }) {
  const gestures = useMemo(() => {
    const gesture = new TapGestureRecognizer()
    gesture.onTap = () => onTap?.()
    return [gesture]
  }, [onTap])
  return (
    <Text
      color="white"
      layout={{ paddingHorizontal: 10, paddingVertical: 12, margin: 10 }}
      style={{ background: color, cornerRadius: 4 }}
      gestureRecognizers={gestures}
    >
      {text}
    </Text>
  )
}

function InboxScreen() {
  const navigation = useNavigation<StackNavigationProp<Routes>>()
  const insets = useSafeAreaInsets()
  return (
    <View layout={{ flex: 1, paddingTop: Platform.select({ ios: 0, android: insets.top }), paddingBottom: insets.bottom }}>
      <ScrollView layout={{ flex: 1 }}>
        <ScrollViewContent layout={{ flexGrow: 1 }}>
          <Row text="First row" color="#e5484d" />
          <Row text="Open detail" color="#0090ff" onTap={() => navigation.push('Detail')} />
          {Array.from({ length: 20 }, (_, i) => (
            <Row key={i} text={`Filler ${i + 1}`} color="#46a758" />
          ))}
        </ScrollViewContent>
      </ScrollView>
    </View>
  )
}

function DetailScreen() {
  const navigation = useNavigation<StackNavigationProp<Routes>>()
  const insets = useSafeAreaInsets()
  return (
    <View layout={{ flex: 1, paddingTop: insets.top + 20, paddingHorizontal: 20 }} style={{ background: '#ffc53d' }}>
      <Row text="Go back" color="#8e4ec6" onTap={() => navigation.goBack()} />
    </View>
  )
}

function MainTab() {
  return (
    <Stack.Navigator initialRouteName="Inbox">
      <Stack.Screen name="Inbox" component={InboxScreen} options={{ headerLargeTitle: true }} />
      <Stack.Screen name="Detail" component={DetailScreen} options={{ title: 'Detail' }} />
    </Stack.Navigator>
  )
}

export function App({ onReady }: { onReady: () => void }) {
  useLayoutEffect(onReady, [onReady])
  return (
    <NavigationContainer>
      <Tab.Navigator>
        <Tab.Screen name="Main" component={MainTab} />
      </Tab.Navigator>
    </NavigationContainer>
  )
}
