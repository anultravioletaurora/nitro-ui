import { beforeAll, beforeEach, expect, mock, test } from 'bun:test'

const calls: Array<[string, unknown]> = []
function strictNative(name: string) {
  // Mirrors the native Nitro bridge: the ID parameter is a number and anything else throws.
  return (id: unknown) => {
    if (typeof id !== 'number') throw new Error(`Timers.${name}(...): Value is ${id === null ? 'null' : typeof id}, expected a number`)
    calls.push([name, id])
  }
}
class Timers {
  setTimeout(_cb: unknown, ms: unknown) { calls.push(['setTimeout', ms]); return 7 }
  setInterval(_cb: unknown, ms: unknown) { calls.push(['setInterval', ms]); return 8 }
  clearTimeout = strictNative('clearTimeout')
  clearInterval = strictNative('clearInterval')
}
class AnimationFrameScheduler {
  requestAnimationFrame(_cb: unknown) { return 9 }
  cancelAnimationFrame = strictNative('cancelAnimationFrame')
}
class Performance { now() { return 0 } timeOrigin = 0 }
const Logger = { info() {}, debug() {}, warn() {}, error() {} }

mock.module('nitro-ui-core', () => ({ Timers, AnimationFrameScheduler, Performance, Logger }))
mock.module('nitro-ui-core/url', () => ({ NativeURL: class {}, NativeURLSearchParams: class {} }))
mock.module('nitro-networking/installNetworkingGlobals', () => ({ installNetworkingGlobals() {} }))

const keys = ['setTimeout', 'clearTimeout', 'setInterval', 'clearInterval', 'requestAnimationFrame', 'cancelAnimationFrame', 'console', 'queueMicrotask', 'process', 'performance', 'URL', 'URLSearchParams', 'HermesInternal']
let g: any = {}

beforeAll(async () => {
  const glob = globalThis as any
  const saved = new Map<string, PropertyDescriptor | undefined>()
  for (const k of keys) saved.set(k, Object.getOwnPropertyDescriptor(glob, k))
  glob.HermesInternal = { enqueueJob() {} }
  try {
    await import('../src/installGlobals')
    for (const k of keys) g[k] = glob[k]
  } finally {
    for (const [k, d] of saved) {
      if (d) Object.defineProperty(glob, k, d)
      else delete glob[k]
    }
  }
})

beforeEach(() => { calls.length = 0 })

test('clearTimeout(null) is a no-op', () => {
  expect(() => g.clearTimeout(null)).not.toThrow()
  expect(calls).toEqual([])
})

test('clearInterval(null) is a no-op', () => {
  expect(() => g.clearInterval(null)).not.toThrow()
  expect(calls).toEqual([])
})

test('cancelAnimationFrame(null) is a no-op', () => {
  expect(() => g.cancelAnimationFrame(null)).not.toThrow()
  expect(calls).toEqual([])
})

test('undefined is still ignored by all three', () => {
  expect(() => { g.clearTimeout(undefined); g.clearInterval(undefined); g.cancelAnimationFrame(undefined) }).not.toThrow()
  expect(() => { g.clearTimeout(); g.clearInterval(); g.cancelAnimationFrame() }).not.toThrow()
  expect(calls).toEqual([])
})

test('numeric IDs, including 0, still reach native', () => {
  g.clearTimeout(0)
  g.clearTimeout(7)
  g.clearInterval(0)
  g.clearInterval(8)
  g.cancelAnimationFrame(0)
  g.cancelAnimationFrame(9)
  expect(calls).toEqual([
    ['clearTimeout', 0], ['clearTimeout', 7],
    ['clearInterval', 0], ['clearInterval', 8],
    ['cancelAnimationFrame', 0], ['cancelAnimationFrame', 9],
  ])
})

test('setTimeout/setInterval delay defaults to 0', () => {
  expect(g.setTimeout(() => {})).toBe(7)
  expect(g.setInterval(() => {})).toBe(8)
  expect(calls).toEqual([['setTimeout', 0], ['setInterval', 0]])
})
