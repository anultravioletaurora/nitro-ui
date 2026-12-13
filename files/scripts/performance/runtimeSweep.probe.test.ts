import { test, expect, mock } from 'bun:test'

mock.module('nitro-ui-harness', () => ({ expect: expect, render: async () => { throw new Error('render unused') } }))
mock.module('nitro-ui-renderer', () => ({ View: () => null }))

// Spec-like animation frame queue: callbacks requested during a frame run next frame; cancel within the batch suppresses.
let queue: { id: number, cb: (t: number) => void }[] = []
const cancelled = new Set<number>()
let nextId = 1
let scheduled = false
function tick() {
  scheduled = false
  const batch = queue
  queue = []
  const now = performance.now()
  for (const entry of batch) {
    if (cancelled.has(entry.id)) { cancelled.delete(entry.id); continue }
    entry.cb(now)
  }
}
globalThis.requestAnimationFrame = ((cb: (t: number) => void) => {
  const id = nextId++
  queue.push({ id: id, cb: cb })
  if (!scheduled) { scheduled = true; setTimeout(tick, 1) }
  return id
}) as typeof requestAnimationFrame
globalThis.cancelAnimationFrame = ((id?: number) => { if (id !== undefined) cancelled.add(id) }) as typeof cancelAnimationFrame

const sweep = await import('./scenarios/runtimeSweep')

for (const read of [false, true]) {
  test(`url-append readEveryTime=${read} passes verify`, () => {
    const scenario = sweep.prepareURLAppend(read)
    scenario.run()
    scenario.verify()
  })
  test(`url-append readEveryTime=${read} verify rejects a wrong character count`, () => {
    const scenario = sweep.prepareURLAppend(read)
    // Run twice so the accumulated count is doubled.
    scenario.run()
    scenario.run()
    expect(() => scenario.verify()).toThrow()
  })
}

test('url-record passes verify', () => {
  const scenario = sweep.prepareURLRecord()
  scenario.run()
  scenario.verify()
})

test('frame-callbacks passes verify', async () => {
  const scenario = sweep.prepareFrameCallbacks()
  await scenario.run()
  await scenario.verify()
}, 30_000)

test('frame-callbacks verify rejects a scheduler that ignores cancellation', async () => {
  const original = globalThis.cancelAnimationFrame
  globalThis.cancelAnimationFrame = (() => {}) as typeof cancelAnimationFrame
  try {
    const scenario = sweep.prepareFrameCallbacks()
    await scenario.run()
    await expect(scenario.verify()).rejects.toThrow()
  } finally {
    globalThis.cancelAnimationFrame = original
  }
}, 30_000)
