import type { SourceMapPayload } from 'node:module'

// Temporary typing check: null entries must be accepted by SourceMapPayload.
export const nullSourcesProbe: SourceMapPayload = {
  file: '',
  sourceRoot: '',
  version: 3,
  names: [],
  sources: [null, '/app/App.ts'],
  sourcesContent: [null, 'throw new Error()'],
  mappings: 'ACAA',
}
