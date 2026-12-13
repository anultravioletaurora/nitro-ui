import { test, expect } from 'bun:test'
import { readFileSync, writeFileSync, mkdtempSync } from 'node:fs'
import { join } from 'node:path'
import { tmpdir } from 'node:os'
import net from 'node:net'
import dns from 'node:dns/promises'

const repo = process.env.REPO!
const source = readFileSync(join(repo, 'packages/nitro-ui-cli/src/test.ts'), 'utf8')
const match = source.match(/async function isListening\(port: number\) \{[\s\S]*?\n\}\n/)
if (!match) throw new Error('isListening not found in test.ts')
const hostLine = match[0].split('\n').find((l) => l.includes('Bun.connect'))
console.log('SOURCE ' + hostLine?.trim())
const dir = mkdtempSync(join(tmpdir(), 'isl-'))
const file = join(dir, 'isListening.ts')
writeFileSync(file, 'export ' + match[0])
const { isListening } = await import(file)

console.log('HOSTS ' + readFileSync('/etc/hosts', 'utf8').split('\n').filter((l) => /localhost/.test(l)).join(' | '))
console.log('DNS localhost ' + JSON.stringify(await dns.lookup('localhost', { all: true })))

for (const host of ['::1', '127.0.0.1', '0.0.0.0', '::']) {
  test(`detects server bound to ${host}`, async () => {
    const server = Bun.listen({ hostname: host, port: 0, socket: { data() {} } })
    try {
      const t = performance.now()
      const r = await isListening(server.port)
      console.log(`RESULT bind=${host} port=${server.port} listening=${r} ms=${(performance.now() - t).toFixed(1)}`)
      expect(r).toBe(true)
    } finally {
      server.stop(true)
    }
  })
}

test('detects node:net server listening on localhost', async () => {
  const server = net.createServer(() => {})
  await new Promise<void>((res) => server.listen(0, 'localhost', () => res()))
  const addr = server.address() as net.AddressInfo
  try {
    const t = performance.now()
    const r = await isListening(addr.port)
    console.log(`RESULT bind=node-localhost(${addr.address}) port=${addr.port} listening=${r} ms=${(performance.now() - t).toFixed(1)}`)
    expect(r).toBe(true)
  } finally {
    await new Promise((res) => server.close(res))
  }
})

test('closed port returns false quickly', async () => {
  const s = Bun.listen({ hostname: '127.0.0.1', port: 0, socket: { data() {} } })
  const port = s.port
  s.stop(true)
  const t = performance.now()
  const r = await isListening(port)
  const ms = performance.now() - t
  console.log(`RESULT bind=none port=${port} listening=${r} ms=${ms.toFixed(1)}`)
  expect(r).toBe(false)
  expect(ms).toBeLessThan(1000)
})
