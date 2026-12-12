import { afterAll, describe, expect, mock, test } from 'bun:test'
import { mkdtemp, mkdir, rm, writeFile } from 'node:fs/promises'
import { tmpdir } from 'node:os'
import { join } from 'node:path'

mock.module('./prepare', () => ({ prepare: async () => { throw new Error('prepare must not run') } }))
mock.module('./run', () => ({ run: async () => { throw new Error('run must not run') } }))
mock.module('nitro-ui-bundler/internal', () => ({ devServerPort: 8081 }))
const { buildAndroidApp } = await import('./buildAndroid')

const universal = { outputFile: '/out/app-universal-release.apk', filters: [] }
const arm = { outputFile: '/out/app-arm64-v8a-release.apk', filters: [{ type: 'ABI', identifier: 'arm64-v8a' }] }
const x86 = { outputFile: '/out/app-x86_64-release.apk', filters: [{ type: 'ABI', identifier: 'x86_64' }] }
const roots: string[] = []

async function lookup(elements: unknown[], abi: string | undefined): Promise<string> {
  const root = await mkdtemp(join(tmpdir(), 'apksel-'))
  roots.push(root)
  await writeFile(join(root, 'app.json'), JSON.stringify({ name: 'Example' }))
  await mkdir(join(root, '.nitro/android/apks'), { recursive: true })
  await writeFile(join(root, '.nitro/android/apks/release.json'), JSON.stringify({ applicationId: 'com.example', elements }))
  const app = await buildAndroidApp({ root, release: true, device: undefined, abi, variant: undefined, build: false })
  return app.apk
}

afterAll(async () => { for (const r of roots) await rm(r, { recursive: true, force: true }) })

describe('APK selection', () => {
  test('universal + splits, arm64 -> arm64 split', async () => {
    expect(await lookup([universal, arm, x86], 'arm64-v8a')).toBe(arm.outputFile)
  })
  test('universal + splits, x86_64 -> x86_64 split', async () => {
    expect(await lookup([universal, arm, x86], 'x86_64')).toBe(x86.outputFile)
  })
  test('universal + splits, no ABI -> universal', async () => {
    expect(await lookup([universal, arm, x86], undefined)).toBe(universal.outputFile)
  })
  test('universal only, arm64 -> universal', async () => {
    expect(await lookup([universal], 'arm64-v8a')).toBe(universal.outputFile)
  })
  test('splits only, arm64 -> arm64 split', async () => {
    expect(await lookup([arm, x86], 'arm64-v8a')).toBe(arm.outputFile)
  })
  test('universal + arm64 split only, x86_64 -> universal fallback', async () => {
    expect(await lookup([universal, arm], 'x86_64')).toBe(universal.outputFile)
  })
  test('splits only, no matching ABI -> error', async () => {
    await expect(lookup([arm], 'x86_64')).rejects.toThrow('The variant must produce a universal APK')
  })
  test('splits only, no ABI -> error', async () => {
    await expect(lookup([arm, x86], undefined)).rejects.toThrow('The variant must produce a universal APK')
  })
})
