import { mkdir, rm, writeFile } from 'node:fs/promises'
import { join, resolve } from 'node:path'
import { splitStaticFramework as baseSplit } from '../src/__benchBaseStaticFramework'
import { splitStaticFramework as headSplit } from '../src/staticFramework'

// Generates, for base and head bundler logic, a framework package with N exports and an app that reads one
// export in a loop. Writes two programs per side and size:
//   native-<side>-n<N>.js   : framework source (to be compiled by shermes) + app source evaluated at runtime as bytecode
//   bytecode-<side>-n<N>.js : framework + app + driver, all compiled to bytecode by hermesc

const out = resolve(process.argv[2] ?? '/tmp/export-reads')
const iterations = Number(process.argv[3] ?? 20000000)
const samples = Number(process.argv[4] ?? 5)
const sizes = [10, 60, 120]
await mkdir(out, { recursive: true })

function driver() {
  return `
;(function () {
  var now = (typeof performance === 'object' && performance !== null && typeof performance.now === 'function') ? function () { return performance.now() } : function () { return Date.now() }
  var iterations = ${iterations}
  if (NitroExample.all().length < 1) throw new Error('no exports')
  // Warm up.
  if (NitroExample.bench(iterations) !== iterations) throw new Error('bench did not read the export')
  var result = []
  for (var s = 0; s < ${samples}; s++) {
    var t0 = now()
    var hits = NitroExample.bench(iterations)
    var t1 = now()
    if (hits !== iterations) throw new Error('bench did not read the export')
    result.push(Math.round((t1 - t0) * 1e6 / iterations * 1000) / 1000)
  }
  print(JSON.stringify(result))
})();
`
}

for (const n of sizes) {
  const fixture = resolve(import.meta.dir, `fixtures/n${n}`)
  await rm(fixture, { recursive: true, force: true })
  await mkdir(fixture, { recursive: true })
  // Named nitro-ui-core so the bundler treats it as native framework, like the PR's test fixture.
  await writeFile(join(fixture, 'package.json'), JSON.stringify({ name: 'nitro-ui-core', private: true, exports: { './fixture': './framework.ts' } }, null, 2))
  await writeFile(join(fixture, 'base.ts'), `export function register(name: string, id: number) {\n  return { name: name, id: id }\n}\n`)
  const names = Array.from({ length: n }, (_, i) => `Export${i}`)
  await writeFile(join(fixture, 'framework.ts'), `import { register } from './base'\n` + names.map((name, i) => `export const ${name} = register(${JSON.stringify(name)}, ${i})`).join('\n') + '\n')
  const target = names[Math.floor(n / 2)]
  await writeFile(join(fixture, 'app.ts'), `import { ${names.join(', ')} } from 'nitro-ui-core/fixture'

export function all() {
  return [${names.join(', ')}]
}

export function bench(iterations: number) {
  let hits = 0
  for (let i = 0; i < iterations; i++) {
    if (${target} !== undefined) hits++
  }
  return hits
}
`)
  const entry = join(fixture, 'app.ts')
  for (const [side, split] of [['base', baseSplit], ['head', headSplit]] as const) {
    const result = await split(entry, { mode: 'production', platform: 'ios' })
    const getters = (result.framework.match(/Object\.defineProperty\(exports, "Export\d+"/g) ?? []).length
    const data = (result.framework.match(/^\s*exports\.Export\d+ = Export\d+;/gm) ?? []).length
    const reads = result.app.match(new RegExp(`[\\w$]+\\.${target}\\b`, 'g')) ?? []
    console.log(`[generate] ${side} n=${n}: framework export getters=${getters}, plain data exports=${data}, app reads of ${target}: ${JSON.stringify(reads.slice(0, 3))}`)
    await writeFile(join(out, `native-${side}-n${n}.js`), `${result.framework}\nvar __appSource = ${JSON.stringify(result.app)};\n(0, eval)(__appSource);\n${driver()}`)
    await writeFile(join(out, `bytecode-${side}-n${n}.js`), `${result.framework}\n${result.app}\n${driver()}`)
  }
}
console.log(`[generate] iterations per sample=${iterations}, samples per process=${samples}, out=${out}`)
