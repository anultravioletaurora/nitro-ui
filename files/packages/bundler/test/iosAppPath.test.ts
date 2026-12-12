import { afterAll, beforeEach, expect, mock, test } from 'bun:test'
import { mkdirSync, mkdtempSync, rmSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'

const calls: string[][] = []
let settings: unknown = []

mock.module('../src/run', () => ({
  run: async (command: string[]) => {
    calls.push(command)
    if (command.includes('simctl') && command.includes('list')) {
      return JSON.stringify({ devices: { 'com.apple.CoreSimulator.SimRuntime.iOS-27-2': [
        { name: 'iPhone 17', udid: 'UDID-1', state: 'Booted' },
      ] } })
    }
    if (command.includes('-showBuildSettings')) return JSON.stringify(settings)
    return ''
  },
}))

const { buildIOS, lastIOSBuild } = await import('../src/ios/build')

const tmp = mkdtempSync(join(tmpdir(), 'nitro-ios-'))
const root = join(tmp, 'root')
const products = join(tmp, 'DerivedData', 'Build', 'Products', 'Debug-iphonesimulator')
afterAll(() => rmSync(tmp, { recursive: true, force: true }))
beforeEach(() => { calls.length = 0 })

const app = (target: string, product: string) => ({ target, buildSettings: {
  PRODUCT_TYPE: 'com.apple.product-type.application', TARGET_BUILD_DIR: products, FULL_PRODUCT_NAME: product,
} })
const other = (target: string, type: string) => ({ target, buildSettings: {
  PRODUCT_TYPE: type, TARGET_BUILD_DIR: products, FULL_PRODUCT_NAME: `${target}.xctest`,
} })
const signal = new AbortController().signal
const ios = { project: '/p/Example.xcodeproj', scheme: 'Example Dev' }

test('CASE1 build: scheme name differs from app product', async () => {
  settings = [app('NitroUI Example', 'NitroUI Example.app'), other('ExampleTests', 'com.apple.product-type.bundle.unit-test'), other('Widget', 'com.apple.product-type.app-extension')]
  const result = await buildIOS(root, ios, signal)
  console.log('CASE1 app =', result.app)
  expect(result.app).toBe(join(products, 'NitroUI Example.app'))
  expect(result.udid).toBe('UDID-1')
  const query = calls.find((c) => c.includes('-showBuildSettings'))
  console.log('CASE1 query =', JSON.stringify(query))
  expect(query).toBeDefined()
  expect(query).toContain('Example Dev')
  expect(query).toContain('-json')
})

test('CASE2 build: two app targets without ios.target throws', async () => {
  settings = [app('NitroUI Example', 'NitroUI Example.app'), app('Other App', 'Other.app')]
  let message = ''
  try { await buildIOS(root, ios, signal) } catch (error) { message = String(error) }
  console.log('CASE2 error =', message)
  expect(message).toContain('Set ios.target')
})

test('CASE3 build: ios.target selects one of two app targets', async () => {
  settings = [app('NitroUI Example', 'NitroUI Example.app'), app('Other App', 'Other.app')]
  const result = await buildIOS(root, { ...ios, target: 'Other App' } as any, signal)
  console.log('CASE3 app =', result.app)
  expect(result.app).toBe(join(products, 'Other.app'))
})

test('CASE4 build: ios.target naming a non-app target throws', async () => {
  settings = [app('NitroUI Example', 'NitroUI Example.app'), other('ExampleTests', 'com.apple.product-type.bundle.unit-test')]
  let message = ''
  try { await buildIOS(root, { ...ios, target: 'ExampleTests' } as any, signal) } catch (error) { message = String(error) }
  console.log('CASE4 error =', message)
  expect(message).toContain('Set ios.target')
})

test('CASE5 last build: missing app reports no build', async () => {
  settings = [app('NitroUI Example', 'Missing.app')]
  let message = ''
  try { await lastIOSBuild(root, ios, signal) } catch (error) { message = String(error) }
  console.log('CASE5 error =', message)
  expect(message).toContain('No iOS build yet')
})

test('CASE6 last build: existing app with differing name is found', async () => {
  mkdirSync(join(products, 'NitroUI Example.app'), { recursive: true })
  settings = [app('NitroUI Example', 'NitroUI Example.app')]
  const result = await lastIOSBuild(root, ios, signal)
  console.log('CASE6 app =', result.app)
  expect(result.app).toBe(join(products, 'NitroUI Example.app'))
})
