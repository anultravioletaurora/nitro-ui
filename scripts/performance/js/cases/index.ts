import type { JsPerformanceArea } from '../case'
import list from './list'
import edits from './edits'
import prefix from './prefix'
import color from './color'
import headers from './headers'
import iteration from './iteration'
import form from './form'

/**
 * Every area the suite runs. To add one, create `cases/<name>.ts` with a default
 * export and register it here under the same name.
 */
export const areas: Record<string, JsPerformanceArea<never>> = {
  list: list,
  edits: edits,
  prefix: prefix,
  color: color,
  headers: headers,
  iteration: iteration,
  form: form,
}
