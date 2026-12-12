import type * as HeadersModule from '../../../../packages/nitro-networking/src/Headers'
import type { JsPerformanceArea, JsPerformanceCase } from '../case'

type Module = typeof HeadersModule

function fields(label: string, value: string, calls: number): JsPerformanceCase<Module> {
  return {
    name: label,
    calls: calls,
    prepare: (module) => {
      const row = { 'X-Value': value }
      return () => {
        if (module.requestHeaderFields(row)['x-value'] === undefined) throw new Error('Missing header')
      }
    },
  }
}

const area: JsPerformanceArea<Module> = {
  module: 'packages/nitro-networking/src/Headers.ts',
  cases: [
    {
      name: 'eight request fields',
      calls: 60_000,
      prepare: (module) => {
        const input = {
          'Accept': 'application/json',
          'Accept-Language': 'en, da;q=0.9',
          'Content-Type': 'application/json',
          'Content-Length': '112',
          'User-Agent': 'NitroUI',
          'Cache-Control': 'max-age=0',
          'X-Request': '1234',
          'If-None-Match': '"abcdef"',
        }
        return () => {
          if (module.requestHeaderFields(input)['x-request'] !== '1234') throw new Error('Missing request ID')
        }
      },
    },
    fields('long token', 'A'.repeat(2048), 20_000),
    fields('outer padding', ' '.repeat(24) + 'value\r\n', 200_000),
    fields('internal whitespace x64', 'first' + ' '.repeat(64) + 'last', 4_000),
    fields('internal whitespace x256', 'first' + ' '.repeat(256) + 'last', 500),
    {
      name: 'read a single response field',
      calls: 1_000_000,
      prepare: (module) => {
        const response = module.Headers.fromResponse([{ name: 'Cache-Control', value: 'public' }])
        return () => {
          if (response.get('Cache-Control') !== 'public') throw new Error('Missing caching directive')
        }
      },
    },
  ],
}
export default area
