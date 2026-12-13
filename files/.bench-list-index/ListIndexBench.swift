import Foundation

// Mirror of the nitrogen-generated ListItemDescriptor (same fields, Equatable/Hashable).
struct ListItemDescriptor: Equatable, Hashable, Sendable {
  let id: String
  let type: String
  let version: Double
  let width: Double?
  let height: Double?
}

struct DuplicateIdError: Error { let id: String }

// ---------------- BASE (ba2b2d91) extraction ----------------
enum Base {
  struct Snapshot {
    let items: [ListItemDescriptor]
    let itemsById: [String: ListItemDescriptor]
    let indices: [String: Int]

    init(items: [ListItemDescriptor]) throws {
      var itemsById: [String: ListItemDescriptor] = [:]
      var indices: [String: Int] = [:]
      itemsById.reserveCapacity(items.count)
      indices.reserveCapacity(items.count)
      for (index, item) in items.enumerated() {
        guard itemsById[item.id] == nil else { throw DuplicateIdError(id: item.id) }
        itemsById[item.id] = item
        indices[item.id] = index
      }
      self.items = items
      self.itemsById = itemsById
      self.indices = indices
    }
  }

  final class View {
    var snapshot: Snapshot?
    var itemsById: [String: ListItemDescriptor] = [:]
    var indices: [String: Int] = [:]
    var renderableIds: Set<String> = []
    var registeredTypes: Set<String> = []
    var currentIds: [String] = []   // stands in for diffableDataSource.snapshot().itemIdentifiers
    var applyGeneration = 0
    var sink = 0
    var reconfigured = 0

    @inline(never)
    func apply(_ target: Snapshot, crossAxisChanged: Bool) {
      applyGeneration += 1
      let retainedIds = Set(currentIds)
      var reconfiguredIds: [String] = []
      for item in target.items {
        if registeredTypes.insert(item.type).inserted { sink &+= 1 }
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
      let identifiers = target.items.map { $0.id }
      currentIds = identifiers
      reconfigured &+= reconfiguredIds.count
      snapshot = target
    }

    @inline(never)
    func snapshotApplied() {
      if let snapshot {
        itemsById = snapshot.itemsById
        indices = snapshot.indices
        renderableIds = Set(snapshot.indices.keys)
      } else {
        itemsById.removeAll()
        indices.removeAll()
      }
    }

    func replace(_ items: [ListItemDescriptor]) throws {
      let target = try Snapshot(items: items)
      apply(target, crossAxisChanged: false)
      snapshotApplied()
    }
  }
}

// ---------------- HEAD (07289e65) extraction ----------------
enum Head {
  struct Snapshot {
    let items: [ListItemDescriptor]
    let indices: [String: Int]

    init(items: [ListItemDescriptor]) throws {
      var indices: [String: Int] = [:]
      indices.reserveCapacity(items.count)
      for (index, item) in items.enumerated() {
        guard indices.updateValue(index, forKey: item.id) == nil else { throw DuplicateIdError(id: item.id) }
      }
      self.items = items
      self.indices = indices
    }
  }

  final class View {
    var snapshot: Snapshot?
    var outgoing: [Snapshot] = []
    var disconnectedCount = 0
    var registeredTypes: Set<String> = []
    var currentIds: [String] = []
    var applyGeneration = 0
    var sink = 0
    var reconfigured = 0

    @inline(never)
    func apply(_ target: Snapshot, crossAxisChanged: Bool) {
      applyGeneration += 1
      if let snapshot { outgoing.append(snapshot) }
      let retainedIds = Set(currentIds)
      var reconfiguredIds: [String] = []
      for (index, item) in target.items.enumerated() {
        if registeredTypes.insert(item.type).inserted { sink &+= 1 }
        if retainedIds.contains(item.id) {
          let oldIndex = snapshot?.indices[item.id]
          if crossAxisChanged || oldIndex != index || snapshot?.items[index] != item {
            reconfiguredIds.append(item.id)
          }
        }
      }
      let identifiers = target.items.map { $0.id }
      currentIds = identifiers
      reconfigured &+= reconfiguredIds.count
      snapshot = target
    }

    @inline(never)
    func snapshotApplied() {
      outgoing.removeAll()
      disconnectedCount = 0
    }

    func replace(_ items: [ListItemDescriptor]) throws {
      let target = try Snapshot(items: items)
      apply(target, crossAxisChanged: false)
      snapshotApplied()
    }
  }
}

// ---------------- driver ----------------
let args = CommandLine.arguments
guard args.count >= 4, let warmup = Int(args[2]), let iterations = Int(args[3]) else {
  print("usage: bench <base|head> <warmup> <iterations>"); exit(2)
}
let variant = args[1]
let rowCount = 1024
let changedRow = 512

func makeItems(version: Double) -> [ListItemDescriptor] {
  return (0..<rowCount).map { i in
    ListItemDescriptor(id: "row-\(i)", type: i % 16 == 0 ? "header" : "row",
                       version: i == changedRow ? version : 0, width: nil, height: 44)
  }
}
let itemsA = makeItems(version: 0)
let itemsB = makeItems(version: 1)

var samples: [Double] = []
samples.reserveCapacity(iterations)
var reconfigured = 0
var sink = 0

func run(_ replace: ([ListItemDescriptor]) throws -> Void) throws {
  try replace(itemsA)
  var flip = true
  for _ in 0..<warmup { try replace(flip ? itemsB : itemsA); flip.toggle() }
  for _ in 0..<iterations {
    let input = flip ? itemsB : itemsA
    flip.toggle()
    let t0 = DispatchTime.now().uptimeNanoseconds
    try replace(input)
    let t1 = DispatchTime.now().uptimeNanoseconds
    samples.append(Double(t1 - t0) / 1000.0)
  }
}

do {
  switch variant {
  case "base":
    let view = Base.View()
    try run { try view.replace($0) }
    reconfigured = view.reconfigured; sink = view.sink
  case "head":
    let view = Head.View()
    try run { try view.replace($0) }
    reconfigured = view.reconfigured; sink = view.sink
  default:
    print("unknown variant"); exit(2)
  }
} catch {
  print("error: \(error)"); exit(1)
}

let sorted = samples.sorted()
func pct(_ p: Double) -> Double { sorted[min(sorted.count - 1, Int(Double(sorted.count) * p))] }
let mean = samples.reduce(0, +) / Double(samples.count)
let reconfPerReplace = Double(reconfigured) / Double(iterations + warmup + 1)
// fields: variant median_us p10_us p90_us mean_us n reconfigured_per_replacement sink
print(String(format: "%@ %.2f %.2f %.2f %.2f %d %.3f %d", variant, pct(0.5), pct(0.1), pct(0.9), mean, samples.count, reconfPerReplace, sink))
