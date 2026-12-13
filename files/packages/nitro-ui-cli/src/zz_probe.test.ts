import { expect, test } from 'bun:test'
import { findIOSDevice, localHostName } from './buildIOS'

const root = process.cwd()

async function firstSimulatorUDID(): Promise<string | undefined> {
  const p = Bun.spawn(['xcrun', 'simctl', 'list', 'devices', 'available', '--json'], { stdout: 'pipe', stderr: 'inherit' })
  const text = await new Response(p.stdout).text()
  await p.exited
  const parsed = JSON.parse(text) as { devices: Record<string, { udid: string; name: string }[]> }
  return Object.values(parsed.devices).flat()[0]?.udid
}

test('findIOSDevice treats a simulator name as a simulator without throwing', async () => {
  const result = await findIOSDevice('iPhone 16 Pro', root)
  console.log('PROBE name result', JSON.stringify(result))
  expect(result).toEqual({ udid: 'iPhone 16 Pro', physical: false })
}, 60_000)

test('findIOSDevice treats a simulator UDID as a simulator without throwing', async () => {
  const udid = await firstSimulatorUDID()
  console.log('PROBE simulator udid', udid)
  expect(udid).toBeDefined()
  const result = await findIOSDevice(udid!, root)
  console.log('PROBE udid result', JSON.stringify(result))
  expect(result.physical).toBe(false)
}, 60_000)

test('localHostName returns <name>.local', async () => {
  const host = await localHostName(root)
  console.log('PROBE host', host)
  expect(host).toMatch(/^[A-Za-z0-9-]+\.local$/)
}, 30_000)
