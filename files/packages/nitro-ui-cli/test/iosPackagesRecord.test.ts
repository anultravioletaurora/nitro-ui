import { beforeAll, expect, test } from 'bun:test'
import { mkdir, mkdtemp, readFile, writeFile } from 'node:fs/promises'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { prepare } from '../src/prepare'

let root = ''
let originalText = ''
const build = () => join(root, '.nitro/build')
const marker = () => join(build(), 'marker')
const record = () => join(root, '.nitro/ios-packages.json')

async function seedBuild() {
  await mkdir(build(), { recursive: true })
  await writeFile(marker(), 'stale')
}
async function markerExists() {
  return await Bun.file(marker()).exists()
}
async function runPrepare(label: string) {
  try {
    await prepare(root, false)
    console.log(`[${label}] prepare ok`)
  } catch (error) {
    console.log(`[${label}] prepare threw (later step, after record check): ${String(error).split('\n')[0]}`)
  }
}

beforeAll(async () => {
  root = await mkdtemp(join(tmpdir(), 'nitro-ios-record-'))
  await writeFile(join(root, 'app.json'), JSON.stringify({ name: 'RecordApp' }))
  await writeFile(join(root, 'package.json'), JSON.stringify({ name: 'record-app', private: true }))
  await mkdir(join(root, 'ios/NitroUI.xcodeproj'), { recursive: true })
})

test('1 missing record clears build and writes record', async () => {
  await seedBuild()
  await runPrepare('missing')
  expect(await Bun.file(record()).exists()).toBe(true)
  originalText = await readFile(record(), 'utf8')
  const keys = Object.keys(JSON.parse(originalText).packages)
  console.log(`record keys: ${keys.join(',')}`)
  expect(keys).toContain('nitro-core')
  expect(keys).toContain('layout-provider')
  expect(await markerExists()).toBe(false)
}, 120000)

test('2 unchanged record keeps build', async () => {
  await seedBuild()
  await runPrepare('unchanged')
  expect(await markerExists()).toBe(true)
}, 120000)

test('3 moved nitro-core clears build and restores record', async () => {
  expect(originalText).not.toBe('')
  const moved = JSON.parse(originalText)
  moved.packages['nitro-core'] = '/old/node_modules/nitro-core'
  await writeFile(record(), JSON.stringify(moved, undefined, 2) + '\n')
  await seedBuild()
  await runPrepare('moved')
  expect(await markerExists()).toBe(false)
  expect(await readFile(record(), 'utf8')).toBe(originalText)
}, 120000)

test('4 added/removed packages keep build', async () => {
  expect(originalText).not.toBe('')
  const changed = JSON.parse(originalText)
  delete changed.packages['nitro-ui-dev']
  changed.packages['app-removed'] = '/gone/app-removed'
  await writeFile(record(), JSON.stringify(changed, undefined, 2) + '\n')
  await seedBuild()
  await runPrepare('added-removed')
  expect(await markerExists()).toBe(true)
}, 120000)

test('5 corrupt JSON record clears build', async () => {
  await writeFile(record(), '{ not json')
  await seedBuild()
  await runPrepare('corrupt')
  expect(await markerExists()).toBe(false)
}, 120000)

test('6 wrong-shape record clears build', async () => {
  await writeFile(record(), JSON.stringify({ packages: { 'nitro-core': 1 } }))
  await seedBuild()
  await runPrepare('wrong-shape')
  expect(await markerExists()).toBe(false)
}, 120000)
