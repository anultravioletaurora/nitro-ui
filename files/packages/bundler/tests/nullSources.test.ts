import { expect, test } from 'bun:test'
import { SourceMaps } from '../src/sourceMaps'

test('maps frames when sources contains a null entry', async () => {
  const maps = new SourceMaps('/app')
  const script = maps.add('throw new Error()', {
    version: 3, names: [], sources: [null, '/app/App.ts'] as any, sourcesContent: [null, 'throw new Error()'] as any,
    mappings: 'ACAA',
  })
  const url = script.split('sourceURL=')[1]
  const result = await maps.symbolicate(`Error\n    at app (${url}:1:1)`)
  console.log('NULLSRC result', JSON.stringify({ fileName: result.source?.fileName, line: result.source?.line, code: result.source?.code }))
  expect(result.source?.fileName).toBe('App.ts')
  expect(result.source?.line).toBe(1)
  expect(result.source?.code).toBe('throw new Error()')
})

test('accepts a JSON string map with null sourcesContent', async () => {
  const maps = new SourceMaps('/app')
  const script = maps.add('x', JSON.stringify({ version: 3, names: [], sources: ['/app/A.ts'], sourcesContent: [null], mappings: 'AAAA' }))
  const url = script.split('sourceURL=')[1]
  const result = await maps.symbolicate(`Error\n    at app (${url}:1:1)`)
  console.log('NULLCONTENT result', JSON.stringify({ message: result.message, source: result.source }))
  expect(result.message).toContain('A.ts:1:1')
  expect(result.source).toBeNull()
})
