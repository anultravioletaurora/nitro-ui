// Measures the settled memory of the Debug example app on the dev launcher (no dev server) for base and head builds.
const dir = '/tmp/nui-bench'
const apps: Record<string, string> = { base: `${dir}/base.app`, head: `${dir}/head.app` }
const ROUNDS = 10
const SETTLE_MS = 8000

function run(cmd: string[], allowFail = false): string {
  const r = Bun.spawnSync(cmd, { stdout: 'pipe', stderr: 'pipe' })
  if (r.exitCode !== 0 && !allowFail) throw new Error(`${cmd.join(' ')} exited ${r.exitCode}: ${r.stderr.toString()}`)
  return r.stdout.toString()
}

function toMiB(v: string, unit: string): number {
  const n = parseFloat(v)
  switch (unit) {
    case 'G': return n * 1024
    case 'M': return n
    case 'K': return n / 1024
    default: return n / (1024 * 1024)
  }
}

const bundleId = run(['plutil', '-extract', 'CFBundleIdentifier', 'raw', '-o', '-', `${apps.head}/Info.plist`]).trim()
const baseId = run(['plutil', '-extract', 'CFBundleIdentifier', 'raw', '-o', '-', `${apps.base}/Info.plist`]).trim()
if (bundleId !== baseId) throw new Error('bundle ids differ')

type Dev = { udid: string; name: string; state: string }
const list = JSON.parse(run(['xcrun', 'simctl', 'list', 'devices', 'available', '-j'])) as { devices: Record<string, Dev[]> }
const ver = (k: string) => { const m = /iOS-(\d+)-(\d+)/.exec(k); return m ? [Number(m[1]), Number(m[2])] : [0, 0] }
const keys = Object.keys(list.devices).filter((k) => /SimRuntime\.iOS-/.test(k) && (list.devices[k] ?? []).some((d) => d.name.startsWith('iPhone')))
keys.sort((a, b) => { const [a1, a2] = ver(a); const [b1, b2] = ver(b); return (b1! - a1!) || (b2! - a2!) })
const runtimeKey = keys[0]
if (!runtimeKey) throw new Error('no iOS simulator runtime with an iPhone device')
const iphones = list.devices[runtimeKey]!.filter((d) => d.name.startsWith('iPhone'))
const device = iphones.find((d) => d.state === 'Booted') ?? iphones[0]!
run(['xcrun', 'simctl', 'bootstatus', device.udid, '-b'])

type Sample = { footprint: number; peak: number; rss: number; cpu: string }
const samples: Record<string, Sample[]> = { base: [], head: [] }

function measureOnce(variant: string): Sample {
  run(['xcrun', 'simctl', 'terminate', device.udid, bundleId], true)
  run(['xcrun', 'simctl', 'uninstall', device.udid, bundleId], true)
  run(['xcrun', 'simctl', 'install', device.udid, apps[variant]!])
  const out = run(['xcrun', 'simctl', 'launch', device.udid, bundleId])
  const m = /:\s*(\d+)/.exec(out)
  if (!m) throw new Error(`could not parse pid from: ${out}`)
  const pid = m[1]!
  Bun.sleepSync(SETTLE_MS)
  const vm = run(['vmmap', '--summary', pid], true)
  const fp = /Physical footprint:\s+([\d.]+)([KMG]?)/.exec(vm)
  const pk = /Physical footprint \(peak\):\s+([\d.]+)([KMG]?)/.exec(vm)
  const ps = run(['ps', '-o', 'rss=,time=', '-p', pid], true).trim().split(/\s+/)
  run(['xcrun', 'simctl', 'terminate', device.udid, bundleId], true)
  if (!fp) throw new Error(`vmmap did not report physical footprint for pid ${pid}:\n${vm.slice(0, 2000)}`)
  return {
    footprint: toMiB(fp[1]!, fp[2]!),
    peak: pk ? toMiB(pk[1]!, pk[2]!) : NaN,
    rss: Number(ps[0] ?? NaN) / 1024,
    cpu: ps[1] ?? '?',
  }
}

// Warmup (discarded)
for (const v of ['base', 'head']) { const s = measureOnce(v); console.log(`warmup ${v}: footprint=${s.footprint.toFixed(2)} MiB rss=${s.rss.toFixed(2)} MiB`) }

for (let i = 0; i < ROUNDS; i++) {
  const order = i % 2 === 0 ? ['base', 'head'] : ['head', 'base']
  for (const v of order) {
    const s = measureOnce(v)
    samples[v]!.push(s)
    console.log(`round ${i + 1} ${v}: footprint=${s.footprint.toFixed(2)} MiB peak=${s.peak.toFixed(2)} MiB rss=${s.rss.toFixed(2)} MiB cpu=${s.cpu}`)
  }
}

function stats(xs: number[]) {
  const s = [...xs].sort((a, b) => a - b)
  const mean = s.reduce((a, b) => a + b, 0) / s.length
  const sd = Math.sqrt(s.reduce((a, b) => a + (b - mean) ** 2, 0) / Math.max(1, s.length - 1))
  const med = s.length % 2 ? s[(s.length - 1) / 2]! : (s[s.length / 2 - 1]! + s[s.length / 2]!) / 2
  return { n: s.length, med, mean, sd, min: s[0]!, max: s[s.length - 1]! }
}
const fmt = (o: ReturnType<typeof stats>) => `n=${o.n} median=${o.med.toFixed(2)} mean=${o.mean.toFixed(2)} sd=${o.sd.toFixed(2)} min=${o.min.toFixed(2)} max=${o.max.toFixed(2)} MiB`

console.log('\n=== Results: Debug example app idle on dev launcher, settled ' + SETTLE_MS / 1000 + ' s after launch ===')
for (const metric of ['footprint', 'peak', 'rss'] as const) {
  const b = stats(samples.base!.map((s) => s[metric]))
  const h = stats(samples.head!.map((s) => s[metric]))
  console.log(`${metric} base: ${fmt(b)}`)
  console.log(`${metric} head: ${fmt(h)}`)
  console.log(`${metric} delta (base - head) median: ${(b.med - h.med).toFixed(2)} MiB (${(((b.med - h.med) / b.med) * 100).toFixed(1)}%)`)
}

console.log('\n=== Environment ===')
console.log(run(['sw_vers']).trim())
console.log(run(['xcodebuild', '-version']).trim())
console.log(`arch: ${run(['uname', '-m']).trim()}  cpu: ${run(['sysctl', '-n', 'machdep.cpu.brand_string'], true).trim()}  model: ${run(['sysctl', '-n', 'hw.model'], true).trim()}`)
console.log(`simulator runtime: ${runtimeKey}  device: ${device.name} (${device.udid})`)
console.log(`bundle: ${bundleId}  build: Debug iphonesimulator  bun: ${Bun.version}`)
console.log(`samples per variant: ${ROUNDS} (+1 warmup each), settle ${SETTLE_MS} ms`)
