import { expect, test } from 'bun:test'
import { mkdirSync, writeFileSync } from 'node:fs'
import { findIOSDevice } from './buildIOS'

const evidence = process.env.EVIDENCE_DIR ?? '/tmp/evidence'

test('findIOSDevice classifies a simulator UDID as not physical', async () => {
  mkdirSync(evidence, { recursive: true })
  const sims = Bun.spawnSync(['xcrun', 'simctl', 'list', 'devices', 'available', '-j'])
  const parsed = JSON.parse(sims.stdout.toString())
  const udids: string[] = (Object.values(parsed.devices) as any[]).flat().map((d: any) => d.udid)
  console.log('available simulators:', udids.length)
  expect(udids.length).toBeGreaterThan(0)
  const udid = udids[0]!

  const raw = Bun.spawnSync(['xcrun', 'devicectl', 'list', 'devices', '--quiet', '--json-output', '-'])
  writeFileSync(`${evidence}/devicectl-stdout.txt`, raw.stdout)
  writeFileSync(`${evidence}/devicectl-stderr.txt`, raw.stderr)
  console.log('devicectl exit', raw.exitCode, 'stdout bytes', raw.stdout.length)
  console.log('devicectl stdout head:', raw.stdout.toString().slice(0, 400))
  console.log('devicectl stderr head:', raw.stderr.toString().slice(0, 400))

  const result = await findIOSDevice(udid, process.cwd())
  console.log('findIOSDevice result:', JSON.stringify(result))
  expect(result).toEqual({ udid: udid, physical: false })

  const unknown = await findIOSDevice('00000000-0000-0000-0000-000000000000', process.cwd())
  expect(unknown.physical).toBe(false)
}, 180000)
