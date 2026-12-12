import type { JsPerformanceArea } from '../case'
import list from './list'
import color from './color'

/**
 * Every area the suite runs. To add one, create `cases/<name>.ts` with a default
 * export and register it here under the same name.
 */
export const areas: Record<string, JsPerformanceArea<never>> = {
  list: list,
  color: color,
}
