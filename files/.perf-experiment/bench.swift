import Foundation
import Darwin

struct RuntimeError: Error {
  let message: String
  init(_ message: String) { self.message = message }
}

// Mirrors the nitrogen-generated struct (minus the C++ bridging members).
struct ListItemDescriptor: Equatable, Hashable, Sendable {
  let id: String
  let type: String
  let version: Double
  let width: Double?
  let height: Double?
}

#if BASE
// NativeListSnapshot.swift at the base revision.
struct NativeListSnapshot {
  let items: [ListItemDescriptor]
  let itemsById: [String: ListItemDescriptor]
  let indices: [String: Int]

  init(items: [ListItemDescriptor]) throws {
    var itemsById: [String: ListItemDescriptor] = [:]
    var indices: [String: Int] = [:]
    itemsById.reserveCapacity(items.count)
    indices.reserveCapacity(items.count)
    for (index, item) in items.enumerated() {
      guard itemsById[item.id] == nil else {
        throw RuntimeError("ListView snapshot contains a duplicate item identifier: \(item.id)")
      }
      itemsById[item.id] = item
      indices[item.id] = index
    }
    self.items = items
    self.itemsById = itemsById
    self.indices = indices
  }
}
#else
// NativeListSnapshot.swift at the head revision.
struct NativeListSnapshot {
  let items: [ListItemDescriptor]
  let indices: [String: Int]

  init(items: [ListItemDescriptor]) throws {
    var indices: [String: Int] = [:]
    indices.reserveCapacity(items.count)
    for (index, item) in items.enumerated() {
      guard indices.updateValue(index, forKey: item.id) == nil else {
        throw RuntimeError("ListView snapshot contains a duplicate item identifier: \(item.id)")
      }
    }
    self.items = items
    self.indices = indices
  }
}
#endif

// Bookkeeping of NativeListCollectionView.apply / snapshotApplied / bind, without UIKit.
final class Model {
  var snapshot: NativeListSnapshot?
  var nativeIds: [String] = []  // stands in for diffableDataSource.snapshot().itemIdentifiers
#if BASE
  var itemsById: [String: ListItemDescriptor] = [:]
  var indices: [String: Int] = [:]
  var renderableIds: Set<String> = []
#else
  var outgoing: [String: (item: ListItemDescriptor, index: Int?)] = [:]
#endif
  var registeredTypes: Set<String> = []
  var applyGeneration = 0
  var probe: (() -> Void)?

  func apply(_ target: NativeListSnapshot, crossAxisChanged: Bool) -> (generation: Int, reconfigured: [String]) {
    applyGeneration += 1
    let generation = applyGeneration
    let retainedIds = Set(nativeIds)
    var reconfiguredIds: [String] = []
#if BASE
    for item in target.items {
      _ = registeredTypes.insert(item.type)
      if retainedIds.contains(item.id) {
        let oldItem = snapshot?.itemsById[item.id]
        let oldIndex = snapshot?.indices[item.id]
        let indexChanged = oldIndex != target.indices[item.id]
        if crossAxisChanged || oldItem != item || indexChanged {
          reconfiguredIds.append(item.id)
        }
      }
      itemsById[item.id] = item
      indices[item.id] = target.indices[item.id]
      renderableIds.insert(item.id)
    }
#else
    if let snapshot {
      for (index, item) in snapshot.items.enumerated() where target.indices[item.id] == nil {
        outgoing[item.id] = (item, index)
      }
    }
    for (index, item) in target.items.enumerated() {
      _ = registeredTypes.insert(item.type)
      if retainedIds.contains(item.id) {
        let oldIndex = snapshot?.indices[item.id]
        if crossAxisChanged || oldIndex != index || snapshot?.items[index] != item {
          reconfiguredIds.append(item.id)
        }
      }
    }
#endif
    probe?()
    nativeIds = target.items.map { $0.id }
    snapshot = target
    return (generation, reconfiguredIds)
  }

  func applied(generation: Int) {
    guard applyGeneration == generation else { return }
#if BASE
    if let snapshot {
      itemsById = snapshot.itemsById
      indices = snapshot.indices
      renderableIds = Set(snapshot.indices.keys)
    } else {
      itemsById.removeAll()
      indices.removeAll()
    }
#else
    outgoing.removeAll()
#endif
  }

#if !BASE
  func lookup(_ id: String) -> (item: ListItemDescriptor, index: Int?)? {
    if let snapshot, let index = snapshot.indices[id] {
      return (snapshot.items[index], index)
    }
    return outgoing[id]
  }
#endif

  // makeCell + bind lookups for one cell.
  func bindIndex(_ id: String) -> Int {
#if BASE
    guard itemsById[id] != nil else { return -3 }
    guard let item = itemsById[id] else { return -2 }
    _ = item.height
    guard renderableIds.contains(id), let index = indices[id] else { return -1 }
    return index
#else
    guard lookup(id)?.item != nil else { return -3 }
    guard let (item, index) = lookup(id) else { return -2 }
    _ = item.height
    guard let index else { return -1 }
    return index
#endif
  }
}

func makeItems(_ n: Int) -> [ListItemDescriptor] {
  return (0..<n).map { ListItemDescriptor(id: "row-\($0)", type: "row", version: 0, width: nil, height: 44) }
}

func edit(_ items: inout [ListItemDescriptor], _ k: Int) {
  let old = items[k]
  items[k] = ListItemDescriptor(id: old.id, type: old.type, version: old.version + 1, width: old.width, height: old.height)
}

func nowNs() -> UInt64 { return DispatchTime.now().uptimeNanoseconds }

func inUse() -> Int {
  var stats = malloc_statistics_t()
  malloc_zone_statistics(nil, &stats)
  return Int(stats.size_in_use)
}

func maxRssMiB() -> Double {
  var usage = rusage()
  getrusage(RUSAGE_SELF, &usage)
  return Double(usage.ru_maxrss) / 1048576.0
}

func f(_ x: Double) -> String { return String(format: "%.3f", x) }

func runTime(arm: String) {
  let rows = 1024
  var items = makeItems(rows)
  let model = Model()
  let first = model.apply(try! NativeListSnapshot(items: items), crossAxisChanged: false)
  model.applied(generation: first.generation)
  var checksum = 0
  var step = 0
  func iterate() {
    step += 1
    edit(&items, (step &* 7919) % rows)
    let target = try! NativeListSnapshot(items: items)
    let result = model.apply(target, crossAxisChanged: false)
    for id in result.reconfigured { checksum &+= model.bindIndex(id) + 1 }
    checksum &+= result.reconfigured.count
    model.applied(generation: result.generation)
  }
  for _ in 0..<1000 { iterate() }
  var samples: [Double] = []
  for _ in 0..<21 {
    let t0 = nowNs()
    for _ in 0..<500 { iterate() }
    samples.append(Double(nowNs() - t0) / 500.0 / 1000.0)
  }
  let sorted = samples.sorted()
  let median = sorted[sorted.count / 2]
  print("{\"mode\":\"time\",\"arm\":\"\(arm)\",\"rows\":\(rows),\"samples\":\(samples.count),\"itersPerSample\":500,\"medianUs\":\(f(median)),\"minUs\":\(f(sorted.first!)),\"maxUs\":\(f(sorted.last!)),\"checksum\":\(checksum)}")
}

func runMem(arm: String) {
  let rows = 10_000
  let overlaps = 32
  var items = makeItems(rows)
  let start = inUse()
  let model = Model()
  var peak = 0
  model.probe = { peak = max(peak, inUse() - start) }
  let first = model.apply(try! NativeListSnapshot(items: items), crossAxisChanged: false)
  model.applied(generation: first.generation)
  let settledBefore = inUse() - start
  var generation = first.generation
  var reconfigured = 0
  for i in 0..<overlaps {
    edit(&items, (i * 313) % rows)
    let target = try! NativeListSnapshot(items: items)
    peak = max(peak, inUse() - start)
    let result = model.apply(target, crossAxisChanged: false)
    generation = result.generation
    reconfigured += result.reconfigured.count
    peak = max(peak, inUse() - start)
  }
  model.applied(generation: generation)
  let settledAfter = inUse() - start
  let mib = 1048576.0
  print("{\"mode\":\"mem\",\"arm\":\"\(arm)\",\"rows\":\(rows),\"overlaps\":\(overlaps),\"peakMiB\":\(f(Double(peak) / mib)),\"settledFirstMiB\":\(f(Double(settledBefore) / mib)),\"settledAfterMiB\":\(f(Double(settledAfter) / mib)),\"maxRssMiB\":\(f(maxRssMiB())),\"reconfigured\":\(reconfigured)}")
}

func main() {
  let args = CommandLine.arguments
  guard args.count == 3 else { fatalError("usage: bench time|mem arm") }
  switch args[1] {
  case "time": runTime(arm: args[2])
  case "mem": runMem(arm: args[2])
  default: fatalError("unknown mode")
  }
}

main()
