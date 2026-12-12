import { useLayoutEffect, useMemo, useRef, useState } from 'react'
import { List, ListDataSource, type ListItem, type ListRenderers, TapGestureRecognizer, TextInput, View, useSafeAreaInsets, type TextInputRef } from 'nitro-ui-renderer'
import { Text } from './Text'

type RowTypes = { row: { title: string } }
const items: readonly ListItem<RowTypes>[] = Array.from({ length: 60 }, (_, index) => ({
  key: `${index + 1}`,
  type: 'row',
  data: { title: `Row ${index + 1}` },
}))
const colors = ['#e5484d', '#0090ff', '#46a758', '#f76b15']

const renderers: ListRenderers<RowTypes> = {
  row: ({ item, index }) => (
    <View layout={{ height: 64, paddingHorizontal: 16, justifyContent: 'center' }} style={{ background: colors[index % colors.length] }}>
      <Text color="white">{index === 39 ? 'Target row' : item.data.title}</Text>
    </View>
  ),
}

type FocusState = 'idle' | 'focused' | 'blurred'

export function App({ onReady }: { onReady: () => void }) {
  useLayoutEffect(onReady, [onReady])
  const insets = useSafeAreaInsets()
  const inputRef = useRef<TextInputRef>(null)
  const [focusState, setFocusState] = useState<FocusState>('idle')
  const [source] = useState(() => {
    const s = new ListDataSource<RowTypes>({})
    s.replaceData(items)
    return s
  })
  const focusGesture = useMemo(() => {
    const gesture = new TapGestureRecognizer()
    gesture.onTap = () => { inputRef.current?.focus() }
    return [gesture]
  }, [])

  const stateLabel = focusState === 'idle' ? 'State idle' : focusState === 'focused' ? 'State focused' : 'State blurred'

  return (
    <View layout={{ flex: 1, paddingTop: insets.top + 8 }}>
      <Text layout={{ padding: 8 }}>KDM ready</Text>
      <Text
        layout={{ padding: 12, margin: 8 }}
        style={{ background: '#ffc53d', cornerRadius: 6 }}
        color="black"
        gestureRecognizers={focusGesture}
      >Focus input</Text>
      <TextInput
        ref={inputRef}
        placeholder="Type here"
        layout={{ marginHorizontal: 8, padding: 8, height: 44 }}
        style={{ background: 'rgba(120, 120, 128, 0.16)' }}
        onFocus={() => setFocusState('focused')}
        onBlur={() => setFocusState(state => (state === 'focused' ? 'blurred' : state))}
      />
      <Text layout={{ padding: 8 }}>{stateLabel}</Text>
      <List
        dataSource={source}
        renderers={renderers}
        keyboardDismissMode="on-drag"
        layout={{ flex: 1 }}
      />
    </View>
  )
}
