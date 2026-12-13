import { beforeEach, expect, test } from 'bun:test'
import { mkdtemp, mkdir, readFile, writeFile } from 'node:fs/promises'
import { join, resolve } from 'node:path'
import { tmpdir } from 'node:os'
import { buildIOS, lastIOSBuild } from '../packages/bundler/src/ios/build'

const fake = resolve(import.meta.dir, 'fakebin')
const log = join(fake, 'log')
let root: string
let products: string
const signal = new AbortController().signal

beforeEach(async () => {
  root = await mkdtemp(join(tmpdir(), 'nitro-ios-'))
  products = join(root, '.nitro/ios/Build/Products/Debug-iphonesimulator')
  await writeFile(log, '')
  await writeFile(join(fake, 'devices.json'), JSON.stringify({ devices: { 'com.apple.CoreSimulator.SimRuntime.iOS-27-2': [{ name: 'iPhone 17', udid: 'UDID-1', state: 'Shutdown' }] } }))
})

function settings(items: unknown[]) { return writeFile(join(fake, 'settings.json'), JSON.stringify(items)) }
function app(target: string, product: string, type = 'com.apple.product-type.application') {
  return { target, action: 'build', buildSettings: { PRODUCT_TYPE: type, TARGET_BUILD_DIR: products, FULL_PRODUCT_NAME: product } }
}
async function calls() { return (await readFile(log, 'utf8')).split('\n').filter(Boolean) }
const ios = (scheme: string, target?: string) => ({ project: '/p/Example.xcodeproj', scheme, target }) as any

test('build with scheme Example Dev returns the application target product', async () => {
  await settings([app('NitroUI Example', 'NitroUI Example.app'), app('ExampleTests', 'ExampleTests.xctest', 'com.apple.product-type.bundle.unit-test')])
  const result = await buildIOS(root, ios('Example Dev'), signal)
  console.log('build result:', JSON.stringify(result))
  expect(result).toEqual({ udid: 'UDID-1', app: join(products, 'NitroUI Example.app') })
  const c = await calls()
  console.log('xcrun calls:\n' + c.join('\n'))
  const show = c.find((line) => line.includes('-showBuildSettings'))
  expect(show).toBeDefined()
  expect(show).toContain('|-scheme|Example Dev|')
  expect(show).toContain('|-destination|generic/platform=iOS Simulator|')
  expect(show).toContain('|-derivedDataPath|' + join(root, '.nitro/ios'))
  expect(c.some((line) => line.includes('|-destination|id=UDID-1|') && line.endsWith('|build'))).toBe(true)
})

test('last build without a build fails before booting a simulator', async () => {
  await settings([app('NitroUI Example', 'NitroUI Example.app')])
  await expect(lastIOSBuild(root, ios('Example Dev'), signal)).rejects.toThrow('No iOS build yet')
  const c = await calls()
  expect(c.filter((line) => line.startsWith('simctl'))).toEqual([])
})

test('last build with scheme Example Dev finds NitroUI Example.app', async () => {
  await settings([app('NitroUI Example', 'NitroUI Example.app')])
  await mkdir(join(products, 'NitroUI Example.app'), { recursive: true })
  const result = await lastIOSBuild(root, ios('Example Dev'), signal)
  console.log('last build result:', JSON.stringify(result))
  expect(result).toEqual({ udid: 'UDID-1', app: join(products, 'NitroUI Example.app') })
})

test('two application targets without ios.target ask for ios.target', async () => {
  await settings([app('First', 'First.app'), app('Second', 'Second.app')])
  await expect(buildIOS(root, ios('Both'), signal)).rejects.toThrow('Set ios.target')
})

test('ios.target picks one of two application targets', async () => {
  await settings([app('First', 'First.app'), app('Second', 'Second.app')])
  const result = await buildIOS(root, ios('Both', 'Second'), signal)
  expect(result.app).toBe(join(products, 'Second.app'))
})

test('ios.target that does not exist asks for ios.target', async () => {
  await settings([app('NitroUI Example', 'NitroUI Example.app')])
  await expect(buildIOS(root, ios('Example Dev', 'Missing'), signal)).rejects.toThrow('Set ios.target')
})

test('malformed and non-application entries are ignored', async () => {
  await settings([
    { target: 'NoSettings' },
    { target: 'BadDir', buildSettings: { PRODUCT_TYPE: 'com.apple.product-type.application', TARGET_BUILD_DIR: 3, FULL_PRODUCT_NAME: 'Bad.app' } },
    app('Framework', 'Lib.framework', 'com.apple.product-type.framework'),
    app('NitroUI Example', 'NitroUI Example.app'),
  ])
  const result = await buildIOS(root, ios('Example Dev'), signal)
  expect(result.app).toBe(join(products, 'NitroUI Example.app'))
})
