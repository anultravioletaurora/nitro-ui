import { afterAll, beforeAll, expect, test } from 'bun:test'
import { mkdtemp, rm, writeFile } from 'node:fs/promises'
import { join } from 'node:path'
import { runInNewContext } from 'node:vm'
import { bundle, type BundleOptions } from '../src/bundle'
import { splitStaticFramework } from '../src/staticFramework'

let dir = ''

beforeAll(async () => {
  dir = await mkdtemp(join(import.meta.dir, 'emitted-chunk-'))
  await writeFile(join(dir, 'emit.mjs'), `export default function (context, options) {
  return { name: 'test-emit-chunk', buildStart() { this.emitFile({ type: 'chunk', id: options.id, fileName: 'plugin.js' }) } }
}\n`)
  await writeFile(join(dir, 'pluginSide.ts'), `globalThis.started = (globalThis.started ?? []).concat('plugin')\n`)
  await writeFile(join(dir, 'App.tsx'), `globalThis.started = (globalThis.started ?? []).concat('app')\n`)
  await writeFile(join(dir, 'Lazy.tsx'), `import * as React from 'react'\nexport const react = React\nexport const value = 'lazy'\n`)
  await writeFile(join(dir, 'DynamicApp.tsx'), `import * as React from 'react'\nglobalThis.started = ['app']\nglobalThis.appReact = React\nglobalThis.pending = import('./Lazy').then((m) => { globalThis.lazyValue = m.value; globalThis.lazyReact = m.react })\n`)
})

afterAll(async () => {
  if (dir !== '') await rm(dir, { recursive: true, force: true })
})

function pluginOptions(): BundleOptions {
  return { mode: 'production', reactCompiler: false, appPlugins: { root: dir, entries: [['./emit.mjs', { id: join(dir, 'pluginSide.ts') }]] } }
}

function startedEntry(app: string) {
  return /\}, ("\.\/[^"]+")\)\n\}\)\(\)\n$/.exec(app)?.[1] ?? '<unknown>'
}

test('static framework build rejects a plugin-emitted entry chunk', async () => {
  let outcome: string
  try {
    const split = await splitStaticFramework(join(dir, 'App.tsx'), pluginOptions())
    const context: Record<string, any> = {}
    let ran = ''
    try { runInNewContext(split.framework, context); runInNewContext(split.app, context); ran = JSON.stringify(context.started) } catch (e) { ran = `run error ${(e as Error).message}` }
    outcome = `built; app starts ${startedEntry(split.app)}; started=${ran}`
  } catch (error) {
    outcome = `threw: ${(error as Error).message}`
  }
  console.log(`[emitted-chunk] ${outcome}`)
  expect(outcome).toContain('more than one entry chunk')
  expect(outcome).toContain('app.js')
  expect(outcome).toContain('plugin.js')
}, 60000)

test('dynamic import app still builds, starts app.js and shares React with the lazy chunk', async () => {
  const split = await splitStaticFramework(join(dir, 'DynamicApp.tsx'), { mode: 'production', reactCompiler: false })
  const entry = startedEntry(split.app)
  const context: Record<string, any> = { console: console }
  runInNewContext(split.framework, context)
  runInNewContext(split.app, context)
  await context.pending
  console.log(`[dynamic-import] entry=${entry} started=${JSON.stringify(context.started)} lazy=${context.lazyValue} sameReact=${context.appReact === context.lazyReact}`)
  expect(entry).toBe('"./app.js"')
  expect(context.started).toEqual(['app'])
  expect(context.lazyValue).toBe('lazy')
  expect(context.lazyReact).toBe(context.appReact)
}, 60000)

test('plain IIFE release bundle already rejects the same plugin', async () => {
  let outcome: string
  try {
    const result = await bundle(join(dir, 'App.tsx'), undefined, pluginOptions())
    outcome = `built ${result.output.length} outputs: ${result.output.map((o) => o.fileName).join(', ')}`
  } catch (error) {
    outcome = `threw: ${String((error as Error).message).split('\n')[0]}`
  }
  console.log(`[plain-bundle] ${outcome}`)
  expect(outcome.startsWith('threw')).toBe(true)
}, 60000)
