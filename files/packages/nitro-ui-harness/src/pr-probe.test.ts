import { test, expect as bunExpect } from 'bun:test'
import { expect, AssertionError } from './expect'

function outcomes(run: () => void, n = 3): string[] {
  const result: string[] = []
  for (let i = 0; i < n; i++) {
    try {
      run()
      result.push('pass')
    } catch (error) {
      if (error instanceof AssertionError) result.push('fail')
      else throw error
    }
  }
  return result
}

test('toMatch /g pattern reused 3 times passes every time', () => {
  const re = /a/g
  const r = outcomes(() => expect('a').toMatch(re))
  console.log('toMatch /g:', r.join(','))
  bunExpect(r).toEqual(['pass', 'pass', 'pass'])
})

test('toMatch /y pattern reused 3 times passes every time', () => {
  const re = /a/y
  const r = outcomes(() => expect('a').toMatch(re))
  console.log('toMatch /y:', r.join(','))
  bunExpect(r).toEqual(['pass', 'pass', 'pass'])
})

test('not.toMatch /g on a matching string fails every time', () => {
  const re = /a/g
  const r = outcomes(() => expect('a').not.toMatch(re))
  console.log('not.toMatch /g matching:', r.join(','))
  bunExpect(r).toEqual(['fail', 'fail', 'fail'])
})

test('toMatch does not mutate the caller regex lastIndex', () => {
  const re = /a/g
  expect('xa').toMatch(re)
  console.log('lastIndex after toMatch:', re.lastIndex)
  bunExpect(re.lastIndex).toBe(0)
})

test('toMatch ignores a preset lastIndex (Jest semantics)', () => {
  const re = /a/g
  re.lastIndex = 5
  const r = outcomes(() => expect('a').toMatch(re), 1)
  console.log('preset lastIndex=5:', r.join(','), 'lastIndex now', re.lastIndex)
  bunExpect(r).toEqual(['pass'])
})

test('toMatch keeps flags: /A/i matches a, sticky /a/y anchors at 0', () => {
  bunExpect(outcomes(() => expect('a').toMatch(/A/i), 1)).toEqual(['pass'])
  bunExpect(outcomes(() => expect('ba').toMatch(/a/y), 1)).toEqual(['fail'])
  bunExpect(outcomes(() => expect('ba').toMatch(/a/g), 1)).toEqual(['pass'])
})

test('PROBE (out of scope): expect.stringMatching(/a/g) reused 3 times', () => {
  const matcher = expect.stringMatching(/a/g)
  const r = outcomes(() => expect({ v: 'a' }).toEqual({ v: matcher }))
  console.log('stringMatching /g:', r.join(','))
  bunExpect(r).toEqual(['pass', 'pass', 'pass'])
})

test('PROBE (out of scope): toThrow(/a/g) reused 3 times', () => {
  const re = /a/g
  const r = outcomes(() => expect(() => { throw new Error('a') }).toThrow(re))
  console.log('toThrow /g:', r.join(','))
  bunExpect(r).toEqual(['pass', 'pass', 'pass'])
})
