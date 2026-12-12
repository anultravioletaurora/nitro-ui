import { formatConsoleArguments } from '../packages/nitro-ui-runtime/src/formatConsoleArguments'
import os from 'node:os'

function sharedLevels(levels: number): object {
  let node: object = { leaf: true }
  for (let level = 0; level < levels; level++) node = { left: node, right: node }
  return node
}

function bench(name: string, make: () => unknown[], warmup: number, samples: number) {
  const args = make()
  let out = ''
  for (let i = 0; i < warmup; i++) out = formatConsoleArguments(args)
  const times: number[] = []
  for (let i = 0; i < samples; i++) {
    const t0 = performance.now()
    out = formatConsoleArguments(args)
    times.push(performance.now() - t0)
  }
  times.sort((a, b) => a - b)
  const median = times[Math.floor(times.length / 2)]
  console.log(
    `${name}: samples=${samples} warmup=${warmup} median=${median.toFixed(2)} ms min=${times[0].toFixed(2)} ms max=${times[times.length - 1].toFixed(2)} ms outputLength=${out.length} chars outputStart=${JSON.stringify(out.slice(0, 60))}`,
  )
}

const owner = { name: 'shared' }
bench('rows20k (no sharing)', () => [Array.from({ length: 20_000 }, (_, id) => ({ id }))], 5, 30)
bench('rows20k sharing one object', () => [Array.from({ length: 20_000 }, (_, id) => ({ id, owner }))], 5, 30)
bench('sharedLevels(10)', () => [sharedLevels(10)], 5, 30)
bench('sharedLevels(18)', () => [sharedLevels(18)], 1, 5)
bench('sharedLevels(20)', () => [sharedLevels(20)], 1, 5)
bench("'state %o' sharedLevels(20)", () => ['state %o', sharedLevels(20)], 1, 5)
bench('sharedLevels(22)', () => [sharedLevels(22)], 0, 3)

console.log('--- environment ---')
console.log(`bun=${Bun.version} (${Bun.revision})`)
console.log(`platform=${os.platform()} ${os.release()} arch=${os.arch()}`)
console.log(`cpu=${os.cpus()[0]?.model} cores=${os.cpus().length} memGB=${(os.totalmem() / 1e9).toFixed(1)}`)
console.log('scope: desktop Bun JIT on Linux; Hermes on device not measured')
