import type { JsPerformanceArea } from '../case'
import headers from './headers'

// Review experiment: restrict the suite to the Headers area touched by the PR.
export const areas: Record<string, JsPerformanceArea<never>> = {
  headers: headers,
}
