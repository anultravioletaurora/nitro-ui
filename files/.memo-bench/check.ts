// Counts the memo cache copy in a production bundle built by one arm's bundler.
const root = process.argv[2]
if (root === undefined) throw new Error('usage: check.ts <arm checkout>')
const { bundle } = await import(`${root}/packages/bundler/src/bundle.ts`)
const result = await bundle(`${root}/packages/bundler/test/fixtures/memoCache/scenarios.tsx`, undefined, { mode: 'production' })
const code: string = result.output[0].code
const copies = (code.match(/data: current\.data\.map\(/g) ?? []).length
const shared = (code.match(/data: current\.data,/g) ?? []).length
console.log(`${root}: memo cache copies=${copies} shared=${shared}`)
