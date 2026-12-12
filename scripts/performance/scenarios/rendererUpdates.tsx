import { createRef } from 'react'
import { expect, render, waitFor } from 'nitro-ui-harness'
import { Image, List, ListDataSource, Text, View, type ListItem, type ListRenderers, type ViewDefinitionMap } from 'nitro-ui-renderer'
import { ImageFactory, ImageLoader, type ImageView } from 'nitro-ui-renderer/hybrids'

function frame(): Promise<void> {
  return new Promise((resolve) => requestAnimationFrame(() => { resolve() }))
}

type Rows = { row: string }

// Changing keys exercises the disjoint Android diff. Keeping keys forces a content rebind of every visible cell.
export async function prepareListReplacement(disjoint: boolean) {
  function rows(version: number): ListItem<Rows>[] {
    const prefix = disjoint ? version : 0
    return Array.from({ length: 1024 }, (_, index) => ({
      type: 'row', key: `${prefix}-${index}`, height: 24, data: `Row ${index} v${version}`,
    }))
  }
  const first = createRef<ViewDefinitionMap['Text']['view']>()
  // RecyclerView can detach the old row after mounting its replacement. Do not let
  // the outgoing row clear the new row's ref when the two have different IDs.
  const final = disjoint ? createRef<ViewDefinitionMap['Text']['view']>() : first
  const renderers: ListRenderers<Rows> = {
    row: ({ index, item }) => {
      const ref = item.key === '8-0' ? final : first
      return <Text ref={index === 0 ? ref : undefined}>{item.data}</Text>
    },
  }
  const source = new ListDataSource<Rows>()
  source.replaceData(rows(0))
  await render(<List dataSource={source} renderers={renderers} estimatedItemSize={24} />)
  await waitFor(() => expect(first.current?.text).toBe('Row 0 v0'))
  const updates = Array.from({ length: 8 }, (_, index) => rows(index + 1))
  return {
    async run() {
      for (const update of updates) {
        source.replaceData(update)
        // Android posts the snapshot to the main looper. Allow a traversal before the next update.
        await frame()
        await frame()
      }
    },
    async verify() {
      await waitFor(() => {
        expect(final.current?.text).toBe('Row 0 v8')
        expect(final.current?.parent?.getFrame().height).toBe(24)
      })
    },
  }
}

export async function prepareLabelColors() {
  const label = createRef<ViewDefinitionMap['Text']['view']>()
  function labels(color: string) {
    return <View>{Array.from({ length: 96 }, (_, index) => (
      <Text key={index} ref={index === 0 ? label : undefined} color={color}>{`Label ${index}`}</Text>
    ))}</View>
  }
  const tree = await render(labels('#ff0000'))
  const initial = label.current
  if (initial === null) throw new Error('Missing label')
  const height = initial.getFrame().height
  const updates = Array.from({ length: 31 }, (_, index) => labels(index % 2 === 0 ? '#0000ff' : '#ff0000'))
  return {
    async run() {
      for (const update of updates) await tree.rerender(update)
    },
    verify() {
      expect(label.current).toBe(initial)
      expect(initial.color).toBe(0x0000ffff)
      expect(initial.getFrame().height).toBe(height)
    },
  }
}

// A thumbnail and an original-resolution consumer share one encoded source.
export async function prepareImageSizes() {
  const bitmap = ImageFactory.createBlankImage(512, 512, false, { r: 1, g: 0, b: 0 })
  const bytes = bitmap.toEncodedImageData('png').buffer
  let loads = 0
  const loader = new ImageLoader(async () => {
    loads += 1
    return bytes
  })
  const ref = createRef<ImageView>()
  await render(<Image ref={ref} image={loader} layout={{ width: 32, height: 32 }} />)
  const view = ref.current
  if (view === null) throw new Error('Missing thumbnail')
  let original = await loader.loadImage()
  return {
    async run() {
      for (let pass = 0; pass < 16; pass++) {
        loader.requestImage(view)
        await frame()
        original = await loader.loadImage()
      }
    },
    verify() {
      expect(loads).toBe(1)
      expect(original.width).toBe(512)
      expect(view.getFrame().width).toBe(32)
    },
  }
}
