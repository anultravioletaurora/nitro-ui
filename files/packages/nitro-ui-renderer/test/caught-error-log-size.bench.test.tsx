import { afterAll, expect, spyOn, test } from 'bun:test'
import { Component, useState, type ReactNode } from 'react'
import type { ViewController } from '../src/specs/ViewController.nitro'
import { FakeView, Text } from './listHarness'
import { formatConsoleArguments } from '../../nitro-ui-runtime/src/formatConsoleArguments'

const { renderRoot } = await import('../src/renderRoot')

const DEPTH = Number(process.env.BENCH_DEPTH ?? 20)
const SAMPLES = Number(process.env.BENCH_SAMPLES ?? 5)

let boundaryInstance: any
class Boundary extends Component<{ children: ReactNode }, { failed: boolean }> {
  state = { failed: false }
  static getDerivedStateFromError() {
    return { failed: true }
  }
  componentDidMount() {
    boundaryInstance = this
  }
  render() {
    return this.state.failed ? <Text>Failed</Text> : this.props.children
  }
}

let trigger: (() => void) | undefined
function Leaf(): ReactNode {
  const [fail, setFail] = useState(false)
  trigger = () => setFail(true)
  if (fail) throw new Error('Render failed')
  return <Text>leaf</Text>
}
function Nested({ depth }: { depth: number }): ReactNode {
  return depth <= 0 ? <Leaf /> : <Nested depth={depth - 1} />
}

const errorLog = spyOn(console, 'error').mockImplementation(() => {})
afterAll(() => errorLog.mockRestore())

async function settle(done: () => boolean, max = 500) {
  for (let turn = 0; turn < max && !done(); turn++) await new Promise(resolve => setTimeout(resolve, 0))
}
function findCaught() {
  return errorLog.mock.calls.find(call => call[0] === 'NitroUI Renderer Caught Error:')
}

async function produceCaughtCall() {
  trigger = undefined
  boundaryInstance = undefined
  errorLog.mockClear()
  const controller = { view: new FakeView('root'), addOnSizeChangedListener: () => {} }
  // Boundary + (DEPTH - 1) Nested + Leaf = DEPTH components below the root providers
  renderRoot(<Boundary><Nested depth={DEPTH - 2} /></Boundary>, controller as unknown as ViewController)
  await settle(() => trigger !== undefined && boundaryInstance !== undefined)
  for (let i = 0; i < 5; i++) await new Promise(resolve => setTimeout(resolve, 0))
  if (trigger === undefined) throw new Error('mount did not finish')
  const fiber = boundaryInstance?._reactInternals
  const build = fiber && ('_debugOwner' in fiber || '_debugStack' in fiber) ? 'development' : 'production'
  errorLog.mockClear()
  trigger()
  await settle(() => findCaught() !== undefined)
  const caught = findCaught()
  if (caught === undefined) throw new Error('no caught-error log produced')
  return { args: caught as unknown[], build }
}

test('caught-error log size benchmark', async () => {
  const results: { chars: number; ms: number; thirdArgType: string; thirdArgChars: number }[] = []
  let build = ''
  // warm-up (not recorded)
  {
    const w = await produceCaughtCall()
    build = w.build
    formatConsoleArguments(w.args)
  }
  for (let i = 0; i < SAMPLES; i++) {
    const { args } = await produceCaughtCall()
    Bun.gc(true)
    const t0 = performance.now()
    const formatted = formatConsoleArguments(args)
    const t1 = performance.now()
    const third = formatConsoleArguments([args[2]])
    results.push({ chars: formatted.length, ms: t1 - t0, thirdArgType: typeof args[2], thirdArgChars: third.length })
    console.log(`sample ${i + 1}: formatted log = ${formatted.length} chars (${(formatted.length / 1e6).toFixed(3)} MB), format time = ${(t1 - t0).toFixed(2)} ms, 3rd arg type = ${typeof args[2]}, 3rd arg formatted = ${third.length} chars`)
  }
  const sorted = [...results].sort((a, b) => a.ms - b.ms)
  const median = sorted[Math.floor(sorted.length / 2)]
  const sizes = results.map(r => r.chars)
  console.log(`SUMMARY depth=${DEPTH} samples=${results.length} NODE_ENV=${process.env.NODE_ENV} reactBuild=${build} logChars(min/max)=${Math.min(...sizes)}/${Math.max(...sizes)} (~${(Math.max(...sizes) / 1e6).toFixed(3)} MB) medianFormatMs=${median.ms.toFixed(2)} rss=${(process.memoryUsage().rss / 1e6).toFixed(1)} MB`)
  expect(results.length).toBe(SAMPLES)
}, 1_800_000)
