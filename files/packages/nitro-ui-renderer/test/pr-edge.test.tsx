import { expect, test } from 'bun:test'
import type { ListItem } from '../src/components/List/ListDataSource'
import { FakeView, List, ListDataSource, Text, listView, mount, texts } from './listHarness'

type Types = { row: { title: string } }
function item(i: number, title = `Row ${i}`): ListItem<Types> { return { key: `row-${i}`, type: 'row', data: { title: title }, height: 60 } }
function data(n = 100): ListItem<Types>[] { return Array.from({ length: n }, (_, i) => item(i)) }
function make(prefix: string) {
  return { row: ({ item }: { item: ListItem<Types> }) => <Text>{`${prefix}:${item.data.title}`}</Text> }
}
function cell(cells: FakeView[], i: number): FakeView { const c = cells[i]; if (c === undefined) throw new Error('cell'); return c }

test('edge: recycle, change renderers, recycle and update again', () => {
  const app = mount()
  const source = new ListDataSource<Types>()
  source.replaceData(data())
  app.render(<List dataSource={source} renderers={make('A')} />)
  const list = listView()
  const cells = [0, 1, 2].map(() => new FakeView('cell'))
  cells.forEach((c, i) => list.requestCell(i, i, c))
  list.requestCell(0, 50, cell(cells, 0))
  expect(texts(cell(cells, 0))).toEqual(['A:Row 50'])
  app.render(<List dataSource={source} renderers={make('B')} />)
  expect(cells.map(c => texts(c))).toEqual([['B:Row 50'], ['B:Row 1'], ['B:Row 2']])
  list.requestCell(0, 60, cell(cells, 0))
  list.requestCell(1, 61, cell(cells, 1))
  expect(cells.map(c => texts(c))).toEqual([['B:Row 60'], ['B:Row 61'], ['B:Row 2']])
  app.renderer.flushSync(() => source.updateItem(61, item(61, 'Updated')))
  expect(texts(cell(cells, 1))).toEqual(['B:Updated'])
  app.render(<List dataSource={source} renderers={make('C')} />)
  expect(cells.map(c => texts(c))).toEqual([['C:Row 60'], ['C:Updated'], ['C:Row 2']])
  list.requestCell(2, 70, cell(cells, 2))
  expect(cells.map(c => texts(c))).toEqual([['C:Row 60'], ['C:Updated'], ['C:Row 70']])
  app.unmount()
})

test('edge: rebinding a removed slot cellId before the List commits the removal', () => {
  const app = mount()
  const source = new ListDataSource<Types>()
  source.replaceData(data(10))
  app.render(<List dataSource={source} renderers={make('A')} />)
  const list = listView()
  const cells = [0, 1, 2, 3].map(() => new FakeView('cell'))
  cells.forEach((c, i) => list.requestCell(i, i, c))
  source.removeItem(1) // slot for cell 1 dropped; List re-render scheduled, not flushed
  list.requestCell(1, 4, cell(cells, 1)) // index 4 is now row-5
  expect(texts(cell(cells, 1))).toEqual(['A:Row 5'])
  list.requestCell(1, 6, cell(cells, 1)) // refresh path on the new slot -> row-7
  expect(texts(cell(cells, 1))).toEqual(['A:Row 7'])
  expect(cells.map(c => texts(c))).toEqual([['A:Row 0'], ['A:Row 7'], ['A:Row 2'], ['A:Row 3']])
  app.unmount()
})

test('edge: two cells swap items via refresh path', () => {
  const app = mount()
  const source = new ListDataSource<Types>()
  source.replaceData(data(10))
  app.render(<List dataSource={source} renderers={make('A')} />)
  const list = listView()
  const cells = [0, 1].map(() => new FakeView('cell'))
  cells.forEach((c, i) => list.requestCell(i, i, c))
  list.requestCell(0, 1, cell(cells, 0))
  list.requestCell(1, 0, cell(cells, 1))
  expect(cells.map(c => texts(c))).toEqual([['A:Row 1'], ['A:Row 0']])
  app.render(<List dataSource={source} renderers={make('A')} />)
  expect(cells.map(c => texts(c))).toEqual([['A:Row 1'], ['A:Row 0']])
  app.unmount()
})

test('edge: replaceData after recycle keeps every cell on its current item', () => {
  const app = mount()
  const source = new ListDataSource<Types>()
  source.replaceData(data())
  app.render(<List dataSource={source} renderers={make('A')} />)
  const list = listView()
  const cells = [0, 1, 2].map(() => new FakeView('cell'))
  cells.forEach((c, i) => list.requestCell(i, i, c))
  list.requestCell(0, 40, cell(cells, 0))
  const next = data().map((it, i) => item(i, `New ${i}`))
  app.renderer.flushSync(() => source.replaceData(next))
  expect(cells.map(c => texts(c))).toEqual([['A:New 40'], ['A:New 1'], ['A:New 2']])
  app.unmount()
})

test('layout: dirty portal root is solved after a refresh-only rebind; clean root is skipped', () => {
  const layout = (globalThis as any).nitroLayout
  const originalApply = layout.NLApplyLayout
  const originalDirty = layout.NLIsDirty
  const applied: number[] = []
  let dirty: Set<number> | undefined
  layout.NLApplyLayout = (p: number) => { applied.push(p); originalApply(p) }
  layout.NLIsDirty = (p: number) => dirty === undefined ? true : dirty.has(p)
  try {
    const app = mount()
    const source = new ListDataSource<Types>()
    source.replaceData(data())
    app.render(<List dataSource={source} renderers={make('A')} />)
    const list = listView()
    const cells = [0, 1].map(() => new FakeView('cell'))
    cells.forEach((c, i) => list.requestCell(i, i, c))
    applied.length = 0
    dirty = new Set([cell(cells, 0).layoutNodePtr])
    list.requestCell(0, 10, cell(cells, 0))
    expect(texts(cell(cells, 0))).toEqual(['A:Row 10'])
    console.log('applied roots', JSON.stringify(applied), 'cell0', cell(cells, 0).layoutNodePtr, 'cell1', cell(cells, 1).layoutNodePtr)
    expect(applied).toContain(cell(cells, 0).layoutNodePtr)
    expect(applied).not.toContain(cell(cells, 1).layoutNodePtr)
    dirty = undefined
    app.unmount()
  } finally {
    layout.NLApplyLayout = originalApply
    layout.NLIsDirty = originalDirty
  }
})
