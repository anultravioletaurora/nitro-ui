import { expect, mock, test } from 'bun:test'
import { mkdtempSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'

// Only bundling is stubbed: the host loop, server, zod schema and executor are the real sources.
mock.module('rolldown', () => ({
  build: async () => ({ output: [{ code: '// stub bundle', map: JSON.stringify({ version: 3, sources: [], mappings: '' }) }] }),
}))
mock.module('nitro-ui-bundler/internal', () => ({
  appPlugins: () => ({ name: 'stub' }),
  inlinePlatform: () => ({ name: 'stub' }),
  nativeAssets: () => ({ name: 'stub' }),
  reactCompiler: () => ({ name: 'stub' }),
  SourceMaps: class {
    constructor(_root: string) {}
    add(code: string) { return code }
    async symbolicate(stack: string) { return { message: stack } }
  },
}))

const TIMEOUT = 2000
const STEP = 1800
const HOOKS = 7
const sleep = (ms: number) => new Promise<void>((resolve) => setTimeout(resolve, ms))

test('passing test whose hooks together exceed timeout+10s is not reported as unresponsive', async () => {
  const root = mkdtempSync(join(tmpdir(), 'harness-step-'))
  writeFileSync(join(root, 'slow.harness.ts'), '// placeholder, the fake app defines the tests\n')
  const collect = await import('../src/collect')
  const { execute } = await import('../src/execute')
  const { runHarness } = await import('../src/host/runHarness')

  const sent: string[] = []
  const logs: string[] = []
  const errs: string[] = []
  const origLog = console.log
  const origErr = console.error
  console.log = (...a: unknown[]) => { logs.push(a.map(String).join(' ')); origLog(...a) }
  console.error = (...a: unknown[]) => { errs.push(a.map(String).join(' ')); origErr(...a) }

  function startFakeApp(port: number) {
    const ws = new WebSocket(`ws://localhost:${port}/harness?platform=ios`)
    const send = (m: { type: string } & Record<string, unknown>) => {
      sent.push(m.type)
      try { ws.send(JSON.stringify(m)) } catch {}
      return Promise.resolve()
    }
    ws.onopen = () => { send({ type: 'hello', platform: 'ios' }) }
    ws.onmessage = async (event) => {
      const msg = JSON.parse(String(event.data))
      if (msg.type !== 'run') return
      const tree = collect.resetCollection()
      collect.describe('slow hooks', () => {
        for (let i = 0; i < HOOKS; i++) collect.beforeEach(() => sleep(STEP))
        collect.test('passes', () => sleep(STEP))
      })
      collect.finishCollection()
      await send({ type: 'collected', paths: collect.listTests(tree) })
      const errors = await execute(tree, {
        testNamePattern: undefined,
        testTimeout: msg.testTimeout,
        onTestStart: (path: string[], timeout: number) => send({ type: 'test-start', path, timeout }),
        onStep: (timeout: number) => send({ type: 'step', timeout }),
        onTestResult: (path: string[], status: string, duration: number, errors: unknown[]) => send({ type: 'test-result', path, status, duration, errors }),
        afterEachTest: async () => {},
        takeUncaughtErrors: () => [],
      } as any)
      await send({ type: 'file-done', errors })
    }
  }

  const t0 = performance.now()
  let summary: any
  try {
    summary = await runHarness({
      root, entry: join(root, 'index.ts'), platform: 'ios' as any, patterns: [], ignored: [],
      testNamePattern: undefined, testTimeout: TIMEOUT, launchTimeout: 10_000, reactCompiler: false, plugins: [],
      launch: async (_url: string, port: number) => { startFakeApp(port) },
    })
  } finally {
    console.log = origLog
    console.error = origErr
  }
  const elapsed = Math.round(performance.now() - t0)
  const record = { elapsedMs: elapsed, summary, stepMessagesSent: sent.filter((t) => t === 'step').length, hostErrors: errs, unresponsive: logs.filter((l) => l.includes('stopped responding')) }
  origLog('RESULT ' + JSON.stringify(record))
  writeFileSync(join(process.env.EVIDENCE_DIR ?? tmpdir(), 'step-watchdog-result.json'), JSON.stringify({ ...record, logs }, null, 2))

  expect(errs.filter((e) => e.includes('Ignored an unexpected message'))).toEqual([])
  expect(record.unresponsive).toEqual([])
  expect(summary.tests).toEqual({ passed: 1, failed: 0, skipped: 0, todo: 0 })
  expect(elapsed).toBeGreaterThan(TIMEOUT + 10_000)
}, 60_000)
