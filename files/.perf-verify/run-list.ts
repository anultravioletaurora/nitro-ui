import { mkdtemp, rm, writeFile } from 'node:fs/promises'
import { tmpdir } from 'node:os'
import { join, resolve } from 'node:path'
import { spawn } from 'bun'
import { bundle } from '../packages/bundler/src/bundle'
import { compilerFlags } from '../packages/bundler/src/release'
import list from '../scripts/performance/js/cases/list'

// Same build and measurement as scripts/performance/js/run.ts, restricted to the List area,
// with more alternating rounds and a warm-up run per binary.
const head = resolve(import.meta.dir, '..')
const base = resolve(process.argv[2] ?? '/tmp/nui-base')
const shermes = resolve(process.argv[3] ?? '/tmp/hermes-host/bin/shermes')
const rounds = Number(process.argv[4] ?? '21')
const MODULE = 'packages/nitro-ui-renderer/src/components/List/ListDataSource.ts'

async function run(command: string[], cwd: string) {
  const child = spawn(command, { cwd: cwd, stdout: 'pipe', stderr: 'inherit' })
  const output = await new Response(child.stdout).text()
  const status = await child.exited
  if (status !== 0) throw new Error(`${command[0]} exited with ${status}`)
  const usage = child.resourceUsage()
  if (usage === undefined) throw new Error('no resource usage')
  return { output: output, userMicros: Number(usage.cpuTime.user) }
}

async function build(id: string, checkout: string, caseName: string, dir: string): Promise<string> {
  const entry = join(dir, `${id}.entry.js`)
  const bundled = join(dir, `${id}.js`)
  const binary = join(dir, id)
  await writeFile(entry, [
    `import * as subject from ${JSON.stringify(join(checkout, MODULE))}`,
    `import area from ${JSON.stringify(join(head, 'scripts/performance/js/cases/list.ts'))}`,
    `import { runCase } from ${JSON.stringify(join(head, 'scripts/performance/js/case.ts'))}`,
    `print(JSON.stringify(runCase(area, ${JSON.stringify(caseName)}, subject)))`,
    '',
  ].join('\n'))
  await bundle(entry, bundled, { mode: 'production' })
  await run([shermes, ...compilerFlags, '-w', '-o', binary, bundled], dir)
  return binary
}

async function measure(binary: string, calls: number, dir: string): Promise<number> {
  const r = await run([binary], dir)
  if (JSON.parse(r.output) !== calls) throw new Error(`${binary} did not complete ${calls} calls`)
  return r.userMicros / calls // user CPU microseconds per call (includes a share of startup)
}

const median = (xs: number[]) => {
  const s = xs.toSorted((a, b) => a - b)
  const m = Math.floor(s.length / 2)
  return s.length % 2 ? s[m]! : (s[m - 1]! + s[m]!) / 2
}
const q = (xs: number[], p: number) => {
  const s = xs.toSorted((a, b) => a - b)
  return s[Math.min(s.length - 1, Math.max(0, Math.round(p * (s.length - 1))))]!
}

const dir = await mkdtemp(join(tmpdir(), 'list-pr-'))
try {
  const cases = [] as { name: string; calls: number; head: string; base: string; hs: number[]; bs: number[] }[]
  for (const [i, c] of list.cases.entries()) {
    const h = await build(`head-${i}`, head, c.name, dir)
    const b = await build(`base-${i}`, base, c.name, dir)
    await measure(h, c.calls, dir) // warm-up
    await measure(b, c.calls, dir) // warm-up
    cases.push({ name: c.name, calls: c.calls, head: h, base: b, hs: [], bs: [] })
  }
  for (let r = 0; r < rounds; r++) {
    for (const c of cases) {
      const order = r % 2 === 0 ? (['base', 'head'] as const) : (['head', 'base'] as const)
      for (const side of order) {
        const v = await measure(side === 'head' ? c.head : c.base, c.calls, dir)
        ;(side === 'head' ? c.hs : c.bs).push(v)
      }
    }
  }
  console.log(`\nList JS performance (Static Hermes, release compiler flags). ${rounds} alternating base/head pairs per case after 1 warm-up each.`)
  console.log('Values: median user CPU in microseconds per call. Paired ratio = head/base within each round.\n')
  console.log('| Case | calls/run | Base us/call | Head us/call | Change (medians) | Median paired change | Paired change IQR |')
  console.log('|---|---:|---:|---:|---:|---:|---:|')
  for (const c of cases) {
    const bm = median(c.bs)
    const hm = median(c.hs)
    const ratios = c.hs.map((h, i) => h / c.bs[i]!)
    const pct = (x: number) => `${x >= 1 ? '+' : ''}${((x - 1) * 100).toFixed(2)}%`
    console.log(`| ${c.name} | ${c.calls} | ${bm.toFixed(3)} | ${hm.toFixed(3)} | ${pct(hm / bm)} | ${pct(median(ratios))} | [${pct(q(ratios, 0.25))}, ${pct(q(ratios, 0.75))}] |`)
  }
  console.log(`\nsamples per side per case: ${rounds}`)
} finally {
  await rm(dir, { recursive: true, force: true })
}
