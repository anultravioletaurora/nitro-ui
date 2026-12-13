import { mkdir, rm, writeFile } from 'node:fs/promises'
import { join, resolve } from 'node:path'

const [repoArg, hermesArg, workArg] = process.argv.slice(2)
if (repoArg === undefined || hermesArg === undefined || workArg === undefined) throw new Error('usage: run.ts <repo> <hermes-build> <workdir>')
const repo = resolve(repoArg)
const hermesBuild = resolve(hermesArg)
const work = resolve(workArg)
const rounds = Number(process.env.ROUNDS ?? '5')
const samplesPerRun = 5
const iters = 20_000_000
const sizes = [10, 60, 120]

const { compilerFlags } = (await import(join(repo, 'packages/bundler/src/release.ts'))) as { compilerFlags: string[] }
const headSplit = (await import(join(repo, 'packages/bundler/src/staticFramework.ts'))).splitStaticFramework
const baseSplit = (await import(join(repo, 'packages/bundler/src/benchBaseStaticFramework.ts'))).splitStaticFramework
const hermes = join(hermesBuild, 'bin/hermes')
const hermesc = join(hermesBuild, 'bin/hermesc')
const shermes = join(hermesBuild, 'bin/shermes')

function exec(cmd: string[], cwd?: string) {
  const r = Bun.spawnSync(cmd, { cwd: cwd, stdout: 'pipe', stderr: 'pipe' })
  if (r.exitCode !== 0) throw new Error(`${cmd.join(' ')} failed (${r.exitCode}): ${r.stderr.toString().slice(0, 2000)}`)
  return r.stdout.toString()
}

function driver(midId: number) {
  return `
;(function () {
  var app = NitroExample
  var iters = ${iters}
  var expected = iters * ${midId}
  if (app.readLoop(1000000) !== 1000000 * ${midId}) throw new Error('readLoop returned a wrong value')
  if (app.emptyLoop(1000000) !== 1000000 * ${midId}) throw new Error('emptyLoop returned a wrong value')
  if (app.size() !== ${'SIZE'}) throw new Error('size mismatch')
  var reads = [], empties = []
  for (var s = 0; s < ${samplesPerRun}; s++) {
    var t0 = Date.now(); var a = app.emptyLoop(iters); var t1 = Date.now(); var b = app.readLoop(iters); var t2 = Date.now()
    if (a !== expected || b !== expected) throw new Error('mismatch')
    empties.push(t1 - t0); reads.push(t2 - t1)
  }
  print(JSON.stringify({ reads: reads, empties: empties }))
})();
`
}

interface Target { mode: 'native' | 'hbc'; n: number; side: 'base' | 'head'; run: string[] }
const targets: Target[] = []
await rm(work, { recursive: true, force: true })

for (const n of sizes) {
  const dir = join(work, 'fixtures', `n${n}`)
  await mkdir(dir, { recursive: true })
  const names = Array.from({ length: n }, (_, i) => `E${i}`)
  const midId = Math.floor(n / 2)
  const mid = names[midId]
  // Package self-reference named nitro-ui-core, like the PR's own fixture, so the module lands in the native framework split.
  await writeFile(join(dir, 'package.json'), JSON.stringify({ name: 'nitro-ui-core', private: true, exports: { './fixture': './framework.ts' } }, null, 2))
  await writeFile(join(dir, 'framework.ts'), names.map((name, i) => `export const ${name} = { id: ${i} }`).join('\n') + '\n')
  await writeFile(join(dir, 'app.ts'), `import { ${names.join(', ')} } from 'nitro-ui-core/fixture'
const all = [${names.join(', ')}]
export function size() { return all.length }
export function readLoop(count: number) {
  let c = 0
  for (let i = 0; i < count; i++) { const v = ${mid}; c += v.id }
  return c
}
const local = { id: ${midId} }
export function emptyLoop(count: number) {
  let c = 0
  for (let i = 0; i < count; i++) { const v = local; c += v.id }
  return c
}
`)
  for (const side of ['base', 'head'] as const) {
    const split = await (side === 'base' ? baseSplit : headSplit)(join(dir, 'app.ts'), { mode: 'production', platform: 'ios' })
    const out = join(work, `n${n}-${side}`)
    await mkdir(out, { recursive: true })
    const getters = (split.framework.match(/Object\.defineProperty\(exports,\s*"[^"]+",\s*\{[^}]*get:/g) ?? []).length
    const plain = (split.framework.match(/\bexports\.E\d+ = E\d+;/g) ?? []).length
    const appReads = (split.app.match(new RegExp(`\\.${mid}\\b`, 'g')) ?? []).length
    console.log(`[build] n=${n} side=${side} framework getter exports=${getters} plain export statements=${plain} app references to .${mid}=${appReads}`)
    await writeFile(join(out, 'framework.js'), split.framework)
    await writeFile(join(out, 'app.js'), split.app)
    const drive = driver(midId).replace('SIZE', String(n))
    // Mode hbc: framework + app as one hermesc -O bytecode file, run in the hermes interpreter.
    await writeFile(join(out, 'bench.js'), `${split.framework}\n${split.app}\n${drive}`)
    exec([hermesc, ...compilerFlags, '-emit-binary', '-out', 'bench.hbc', 'bench.js'], out)
    targets.push({ mode: 'hbc', n: n, side: side, run: [hermes, join(out, 'bench.hbc')] })
    // Mode native: framework compiled to native code by shermes (Release flags), app compiled to bytecode by the VM via indirect eval.
    try {
      await writeFile(join(out, 'native.js'), `${split.framework}\n(0, eval)(${JSON.stringify(`${split.app}\n${drive}`)});\n`)
      exec([shermes, ...compilerFlags, '-w', '-o', 'native.bin', 'native.js'], out)
      exec([join(out, 'native.bin')])
      targets.push({ mode: 'native', n: n, side: side, run: [join(out, 'native.bin')] })
    } catch (error) {
      console.log(`[build] native mode unavailable for n=${n} side=${side}: ${String(error).slice(0, 600)}`)
    }
  }
}

// Warm-up run of every binary (discarded).
for (const t of targets) exec(t.run)

const samples = new Map<string, { ns: number[]; readMs: number[]; emptyMs: number[] }>()
const key = (t: Target) => `${t.mode} n=${t.n} ${t.side}`
for (let r = 0; r < rounds; r++) {
  for (const n of sizes) {
    for (const mode of ['native', 'hbc'] as const) {
      const pair = targets.filter((t) => t.n === n && t.mode === mode)
      const order = r % 2 === 0 ? pair : pair.toReversed()
      for (const t of order) {
        const lines = exec(t.run).trim().split('\n')
        const parsed = JSON.parse(lines[lines.length - 1] ?? '') as { reads: number[]; empties: number[] }
        const entry = samples.get(key(t)) ?? { ns: [], readMs: [], emptyMs: [] }
        for (let i = 0; i < parsed.reads.length; i++) {
          const read = parsed.reads[i] ?? 0
          const empty = parsed.empties[i] ?? 0
          entry.ns.push(((read - empty) * 1e6) / iters)
          entry.readMs.push(read)
          entry.emptyMs.push(empty)
        }
        samples.set(key(t), entry)
      }
    }
  }
}

const median = (xs: number[]) => { const s = xs.toSorted((a, b) => a - b); const m = Math.floor(s.length / 2); return s.length % 2 ? s[m]! : (s[m - 1]! + s[m]!) / 2 }
console.log(`\nIterations per loop: ${iters}. Samples per binary: ${rounds} rounds x ${samplesPerRun} = ${rounds * samplesPerRun} (base/head alternated, 1 discarded warm-up run each).`)
console.log('ns/read = (export-read loop ms - local-read loop ms) / iterations')
for (const mode of ['native', 'hbc'] as const) {
  for (const n of sizes) {
    const b = samples.get(`${mode} n=${n} base`)
    const h = samples.get(`${mode} n=${n} head`)
    if (b === undefined || h === undefined) { console.log(`${mode} n=${n}: not measured`); continue }
    const fmt = (x: { ns: number[]; readMs: number[]; emptyMs: number[] }) => `${median(x.ns).toFixed(2)} ns/read (min ${Math.min(...x.ns).toFixed(2)}, max ${Math.max(...x.ns).toFixed(2)}; loop ${median(x.readMs)} ms vs baseline ${median(x.emptyMs)} ms, n=${x.ns.length})`
    console.log(`${mode.padEnd(6)} exports=${String(n).padStart(3)}  base ${fmt(b)}  |  head ${fmt(h)}  |  base/head ${(median(b.ns) / Math.max(median(h.ns), 0.01)).toFixed(1)}x`)
  }
}
