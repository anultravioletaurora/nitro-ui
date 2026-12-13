const area = {
  module: 'packages/nitro-ui-renderer/src/components/List/ListDataSource.ts',
  cases: [
    { name: 'probe default', calls: 3, prepare: () => () => {} },
    { name: 'probe extended', extended: true, calls: 5, prepare: () => () => {} },
  ],
}

export default area
