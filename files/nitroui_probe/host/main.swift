import Foundation
let args = CommandLine.arguments
let kind = args[1]
let v = Double(args[2])!
let expected = args[3]
var got = ""
switch kind {
case "gesture":
  let r = gestureCount(v)
  got = r == Int.max ? "max" : (r == Int.min ? "min" : String(r))
case "detent":
  let detents: [Double] = [0.3, 0.6, 1]
  if v != -1, detentIndex(v).map(detents.indices.contains) != true {
    let shown = detentIndex(v).map(String.init) ?? "\(v)"
    got = "throw"
    print("  message: sheetInitialDetentIndex \(shown) is out of range for \(detents.count) sheet heights.")
  } else {
    let idx = detentIndex(v) ?? 0
    got = "ok:\(idx == -1 ? detents.count - 1 : idx)"
  }
default: break
}
let pass = got == expected
print("\(pass ? "PASS" : "FAIL") \(kind)(\(args[2])) got=\(got) expected=\(expected)")
exit(pass ? 0 : 1)
