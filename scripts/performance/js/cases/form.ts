import type * as BodyModule from '../../../../packages/nitro-networking/src/RequestBody'
import type { JsPerformanceArea, JsPerformanceCase } from '../case'

type Module = typeof BodyModule

function fields(label: string, count: number, value: string, calls: number): JsPerformanceCase<Module> {
  return {
    name: label,
    calls: calls,
    prepare: (module) => {
      const fields = Array.from({ length: count }, (_, index) => ({ fieldName: 'field' + index, string: value }))
      const body = { getParts: () => fields }
      return () => {
        const result = module.normalizeRequestBody(body)
        if (result instanceof Promise || result.bodyFormData?.length !== count) throw new Error('Missing fields')
      }
    },
  }
}

const area: JsPerformanceArea<Module> = {
  module: 'packages/nitro-networking/src/RequestBody.ts',
  cases: [
    fields('eight text fields', 8, 'example', 80_000),
    fields('eight multiline fields', 8, 'first\nsecond\r\nthird', 50_000),
    fields('large plain text', 1, 'a'.repeat(16384), 4_000),
  ],
}
export default area
