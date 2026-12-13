import { test, expect } from 'bun:test'
import { spyOn, restoreAllMocks, isMock } from '../packages/nitro-ui-harness/src/mock'

function makeObj() {
  return { m(this: { tag: string }, x: number) { return `${this.tag}:${x}` }, tag: 'o' }
}

test('own method spied twice is restored to original', () => {
  const obj = makeObj(); const orig = obj.m
  spyOn(obj, 'm'); spyOn(obj, 'm')
  restoreAllMocks()
  expect(isMock(obj.m)).toBe(false)
  expect(obj.m).toBe(orig)
})

test('prototype method spied twice on instance: own prop removed', () => {
  class A { m() { return 1 } }
  const a = new A()
  spyOn(a, 'm'); spyOn(a, 'm')
  restoreAllMocks()
  expect(Object.hasOwn(a, 'm')).toBe(false)
  expect(a.m).toBe(A.prototype.m)
})

test('triple spy restored to original', () => {
  const obj = makeObj(); const orig = obj.m
  spyOn(obj, 'm'); spyOn(obj, 'm'); spyOn(obj, 'm')
  restoreAllMocks()
  expect(obj.m).toBe(orig)
})

test('chained spies both record and reach original with this', () => {
  const obj = makeObj()
  const s1 = spyOn(obj, 'm'); const s2 = spyOn(obj, 'm')
  expect(obj.m(3)).toBe('o:3')
  expect(s1.mock.calls).toEqual([[3]])
  expect(s2.mock.calls).toEqual([[3]])
  restoreAllMocks()
})

test('first spy manually restored mid-test, then restoreAllMocks', () => {
  const obj = makeObj(); const orig = obj.m
  const s1 = spyOn(obj, 'm'); spyOn(obj, 'm')
  s1.mockRestore()
  restoreAllMocks()
  expect(obj.m).toBe(orig)
})

test('second spy manually restored mid-test, then restoreAllMocks', () => {
  const obj = makeObj(); const orig = obj.m
  spyOn(obj, 'm'); const s2 = spyOn(obj, 'm')
  s2.mockRestore()
  restoreAllMocks()
  expect(obj.m).toBe(orig)
})

test('restore, then re-spy, then restoreAllMocks', () => {
  const obj = makeObj(); const orig = obj.m
  const s1 = spyOn(obj, 'm'); s1.mockRestore()
  spyOn(obj, 'm')
  restoreAllMocks()
  expect(obj.m).toBe(orig)
})

test('interleaved keys and objects all restored', () => {
  const a = { x() { return 'x' }, y() { return 'y' } }
  const b = { z() { return 'z' } }
  const ox = a.x, oy = a.y, oz = b.z
  spyOn(a, 'x'); spyOn(b, 'z'); spyOn(a, 'y'); spyOn(a, 'x'); spyOn(b, 'z')
  restoreAllMocks()
  expect([a.x, a.y, b.z]).toEqual([ox, oy, oz])
})

test('second restoreAllMocks is a no-op; new spy after it still restores', () => {
  const obj = makeObj(); const orig = obj.m
  spyOn(obj, 'm'); spyOn(obj, 'm')
  restoreAllMocks(); restoreAllMocks()
  expect(obj.m).toBe(orig)
  spyOn(obj, 'm')
  expect(isMock(obj.m)).toBe(true)
  restoreAllMocks()
  expect(obj.m).toBe(orig)
})
