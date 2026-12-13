import { equals, matchesObject } from '../packages/nitro-ui-harness/src/equals.ts'
import { AsymmetricMatcher } from '../packages/nitro-ui-harness/src/asymmetric.ts'
import { writeFileSync, mkdirSync } from 'node:fs'

const mod: any = await import('/tmp/jestcmp/node_modules/expect/build/index.js')
const jexpect: any = mod.expect ?? mod.default

const u8 = (...b: number[]) => new Uint8Array(b).buffer
const anyH = () => new AsymmetricMatcher('anything', (v) => v !== null && v !== undefined)
const cyc = (k: number) => { const m = new Map<unknown, unknown>(); m.set({ k }, m); return m }

type Case = [string, () => unknown, (jest: boolean) => unknown]
const cases: Case[] = [
  ['AB diff bytes', () => u8(1, 2), () => u8(1, 3)],
  ['AB diff length', () => u8(1, 2), () => u8(1, 2, 3)],
  ['AB equal bytes', () => u8(1, 2), () => u8(1, 2)],
  ['DV diff bytes', () => new DataView(u8(1, 2)), () => new DataView(u8(1, 3))],
  ['DV subrange equal', () => new DataView(u8(9, 1, 2, 9), 1, 2), () => new DataView(u8(1, 2))],
  ['DV subrange diff', () => new DataView(u8(9, 1, 2, 9), 1, 2), () => new DataView(u8(9, 1, 2, 9), 0, 2)],
  ['AB vs DV same bytes', () => u8(1, 2), () => new DataView(u8(1, 2))],
  ['nested AB diff', () => ({ x: u8(1) }), () => ({ x: u8(2) })],
  ['array of DV diff', () => [new DataView(u8(1))], () => [new DataView(u8(2))]],
  ['AB extra prop same bytes', () => Object.assign(u8(1), { tag: 1 }), () => u8(1)],
  ['Map obj keys equal', () => new Map([[{ k: 1 }, 'v']]), () => new Map([[{ k: 1 }, 'v']])],
  ['Map obj keys diff values', () => new Map([[{ k: 1 }, 'v']]), () => new Map([[{ k: 1 }, 'w']])],
  ['Map diff obj keys', () => new Map([[{ k: 1 }, 'v']]), () => new Map([[{ k: 2 }, 'v']])],
  ['Map dup-equal keys vs distinct', () => new Map([[{ k: 1 }, 1], [{ k: 1 }, 1]]), () => new Map([[{ k: 1 }, 1], [{ k: 2 }, 1]])],
  ['Map distinct vs dup-equal keys', () => new Map([[{ k: 1 }, 1], [{ k: 2 }, 1]]), () => new Map([[{ k: 1 }, 1], [{ k: 1 }, 1]])],
  ['Map key undefined prop', () => new Map([[{ k: 1, u: undefined }, 1]]), () => new Map([[{ k: 1 }, 1]])],
  ['Map key class vs plain', () => new Map([[new (class K { k = 1 })(), 1]]), () => new Map([[{ k: 1 }, 1]])],
  ['Map nested Map key', () => new Map([[new Map([[{ a: 1 }, 2]]), 3]]), () => new Map([[new Map([[{ a: 1 }, 2]]), 3]])],
  ['Map AB values diff', () => new Map([[1, u8(1)]]), () => new Map([[1, u8(2)]])],
  ['Map obj key with AB diff', () => new Map([[{ b: u8(1) }, 1]]), () => new Map([[{ b: u8(2) }, 1]])],
  ['Map cyclic obj keys', () => cyc(1), () => cyc(1)],
  ['Map cyclic obj keys diff', () => cyc(1), () => cyc(2)],
  ['Map expected key matcher', () => new Map([[{ k: 1 }, 1]]), (j) => new Map([[j ? jexpect.anything() : anyH(), 1]])],
  ['Map primitive keys reordered', () => new Map([[1, 'a'], [2, 'b']]), () => new Map([[2, 'b'], [1, 'a']])],
  ['Set obj equal', () => new Set([{ k: 1 }]), () => new Set([{ k: 1 }])],
  ['obj containing Map obj keys (partial)', () => ({ m: new Map([[{ k: 1 }, 1]]), x: 1 }), () => ({ m: new Map([[{ k: 1 }, 1]]) })],
]

const jr = (fn: () => void) => { try { fn(); return 'P' } catch { return 'F' } }
const hr = (b: boolean) => (b ? 'P' : 'F')
const rows: any[] = []
let diffs = 0
for (const [name, a, b] of cases) {
  let h: string
  try {
    h = hr(equals(a(), b(false))) + hr(equals(a(), b(false), true)) + hr(matchesObject(a(), b(false) as object))
  } catch (e) { h = 'ERR:' + String(e).slice(0, 60) }
  const j = jr(() => jexpect(a()).toEqual(b(true))) + jr(() => jexpect(a()).toStrictEqual(b(true))) + jr(() => jexpect(a()).toMatchObject(b(true) as object))
  const same = h === j
  if (!same) diffs++
  rows.push({ name, harness: h, jest: j, same })
  console.log(`${same ? 'SAME' : 'DIFF'} | harness E/S/M=${h} | jest E/S/M=${j} | ${name}`)
}
console.log(`SUMMARY: ${diffs} of ${cases.length} cases differ from jest expect@30.2.0`)
const dir = process.env.EVIDENCE_DIR || '/tmp/evidence'
mkdirSync(dir, { recursive: true })
writeFileSync(`${dir}/compare.json`, JSON.stringify(rows, null, 2))
