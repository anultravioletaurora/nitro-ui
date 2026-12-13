import { resolve } from 'node:path'
import { areas } from './cases'

const root = resolve(import.meta.dir, '../../..')
let failures = 0
let total = 0
for (const [areaName, area] of Object.entries(areas)) {
  const mod: unknown = await import(resolve(root, area.module))
  const names = new Set<string>()
  for (const c of area.cases) {
    total++
    if (names.has(c.name)) { console.log(`DUPLICATE ${areaName}: ${c.name}`); failures++ }
    names.add(c.name)
    if (!Number.isInteger(c.calls) || c.calls <= 0) { console.log(`BAD CALLS ${areaName}: ${c.name} ${c.calls}`); failures++ }
    try {
      const op = (c as any).prepare(mod) as () => void
      const n = Math.min(c.calls, 3000)
      const t = performance.now()
      for (let i = 0; i < n; i++) op()
      console.log(`ok ${areaName}: ${c.name} (calls=${c.calls}, ran ${n}, ${(performance.now() - t).toFixed(1)}ms)`)
    } catch (e) {
      console.log(`FAIL ${areaName}: ${c.name}: ${e instanceof Error ? e.message : String(e)}`)
      failures++
    }
  }
}
console.log(`cases=${total} failures=${failures}`)
process.exit(failures ? 1 : 0)
