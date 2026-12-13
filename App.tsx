import { createRef, useLayoutEffect, useMemo, useState } from 'react'
import {
  List,
  ListDataSource,
  TapGestureRecognizer,
  Text,
  View,
  useSafeAreaInsets,
  type ListItem,
  type ListRenderers,
  type ViewDefinitionMap,
} from 'nitro-ui-renderer'

type Rows = { row: string }
type Label = ViewDefinitionMap['Text']['view']

function row(key: string, data: string, height = 24): ListItem<Rows> {
  return { type: 'row', key: key, data: data, height: height }
}

function frame() {
  return new Promise<void>((resolve) => requestAnimationFrame(() => { resolve() }))
}

const first = createRef<Label>()

function readFirst() {
  const label = first.current
  const text = label?.text
  const frameHeight = label?.parent?.getFrame().height
  return { text: text, height: frameHeight === undefined ? undefined : Math.round(frameHeight) }
}

async function settle(text: string, height: number) {
  for (let attempt = 0; attempt < 120; attempt++) {
    const current = readFirst()
    if (current.text === text && current.height === height) return current
    await frame()
  }
  return readFirst()
}

const renderers: ListRenderers<Rows> = {
  row: ({ item, index }) => (
    <Text
      ref={index === 0 ? first : undefined}
      style={{ background: index === 0 ? 'rgba(220, 40, 40, 0.5)' : 'rgba(40, 90, 220, 0.25)' }}
    >
      {item.data}
    </Text>
  ),
}

function Button({ title, onPress }: { title: string; onPress: () => void }) {
  const gestures = useMemo(() => {
    const gesture = new TapGestureRecognizer()
    gesture.onTap = onPress
    return [gesture]
  }, [onPress])
  return (
    <Text
      layout={{ padding: 12, margin: 4 }}
      style={{ background: 'rgba(120, 120, 128, 0.2)', cornerRadius: 6 }}
      gestureRecognizers={gestures}
    >
      {title}
    </Text>
  )
}

export function App({ onReady }: { onReady: () => void }) {
  useLayoutEffect(onReady, [onReady])
  const insets = useSafeAreaInsets()
  const [source] = useState(() => {
    const s = new ListDataSource<Rows>()
    s.replaceData(Array.from({ length: 200 }, (_, index) => row(String(index), `Row ${index}`)))
    return s
  })
  const [status, setStatus] = useState('Status: idle')
  const [edits, setEdits] = useState('Edits: pending')
  const [resize, setResize] = useState('Resize: pending')
  const [detail, setDetail] = useState('')

  const run = useMemo(() => async () => {
    setStatus('Status: running')
    for (let index = 0; index < 8; index++) {
      source.updateItem(0, row('0', `Revision ${index}`))
      await frame()
      await frame()
    }
    const afterEdits = await settle('Revision 7', 24)
    const editsOk = afterEdits.text === 'Revision 7' && afterEdits.height === 24
    setEdits(editsOk ? 'Edits kept 24' : 'Edits wrong')

    source.updateItem(0, row('0', 'Resized', 48))
    const afterResize = await settle('Resized', 48)
    const resizeOk = afterResize.text === 'Resized' && afterResize.height === 48
    setResize(resizeOk ? 'Resize reached 48' : 'Resize stuck')
    setDetail(`edits=${String(afterEdits.text)}/${String(afterEdits.height)} resize=${String(afterResize.text)}/${String(afterResize.height)}`)
    setStatus('Status: done')
  }, [source])

  return (
    <View layout={{ flex: 1, paddingTop: insets.top, paddingBottom: insets.bottom }}>
      <View layout={{ padding: 8 }}>
        <Text>List edit ready</Text>
        <Text>{status}</Text>
        <Text>{edits}</Text>
        <Text>{resize}</Text>
        <Text>{detail}</Text>
        <Button title="Run list edit" onPress={() => { void run() }} />
      </View>
      <List
        dataSource={source}
        renderers={renderers}
        estimatedItemSize={24}
        layout={{ flex: 1 }}
      />
    </View>
  )
}
