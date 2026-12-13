import Foundation

// Verbatim body of TextLine.firstLine(of:) at the base revision.
@inline(never)
func baseFirstLine(of text: String) -> String {
  guard let lineBreak = text.firstIndex(where: \.isNewline) else { return text }
  return String(text[..<lineBreak])
}

// Verbatim body of TextLine.firstLine(of:) at the head revision.
@inline(never)
func headFirstLine(of text: String) -> String {
  guard let lineBreak = text.unicodeScalars.firstIndex(where: { scalar in
    switch scalar.value {
    case 10...13, 0x85, 0x2028, 0x2029: return true
    default: return false
    }
  }) else { return text }
  return String(text[..<lineBreak])
}

var sink = 0

@inline(never)
func runBase(_ text: String, _ n: Int) -> Int {
  var acc = 0
  for _ in 0..<n { acc &+= baseFirstLine(of: text).utf8.count }
  return acc
}

@inline(never)
func runHead(_ text: String, _ n: Int) -> Int {
  var acc = 0
  for _ in 0..<n { acc &+= headFirstLine(of: text).utf8.count }
  return acc
}

func now() -> UInt64 { DispatchTime.now().uptimeNanoseconds }

// Runtime-dependent suffix so the optimizer cannot constant-fold inputs.
let dyn = CommandLine.arguments.count > 99 ? "?" : ""

struct Case { let name: String; let text: String; let iters: Int }
let cases: [Case] = [
  Case(name: "short label (ASCII, no break)", text: "Hello, world" + dyn, iters: 200_000),
  Case(name: "short label with break", text: "Hello\nworld" + dyn, iters: 200_000),
  Case(name: "medium label (80 ASCII, no break)", text: String(repeating: "Settings and more ", count: 4) + "abcdefgh" + dyn, iters: 100_000),
  Case(name: "short non-ASCII/emoji label", text: "Gr\u{FC}\u{DF}e \u{1F44B}\u{1F3FD} \u{645}\u{631}\u{62D}\u{628}\u{627}" + dyn, iters: 100_000),
  Case(name: "long text (~2.2 KB, break near end)", text: String(repeating: "lorem ipsum dolor sit amet ", count: 80) + "\r\nsecond line" + dyn, iters: 2_000),
]

// Correctness check: random strings mixing newline kinds, CRLF, combining marks, ZWJ emoji.
let pool: [String] = ["a", "b", " ", "\n", "\r", "\r\n", "\u{0B}", "\u{0C}", "\u{85}", "\u{2028}", "\u{2029}", "\u{301}", "e\u{301}", "\u{1F468}\u{200D}\u{1F469}\u{200D}\u{1F467}", "\u{600}", "\u{1F1FA}", "\u{1F1F8}", "\u{FC}", "\u{200D}", "\u{1F3FD}"]
var rng = SystemRandomNumberGenerator()
var mismatches = 0
let checked = 300_000
for _ in 0..<checked {
  var s = ""
  for _ in 0..<Int.random(in: 0...12, using: &rng) { s += pool.randomElement(using: &rng)! }
  if baseFirstLine(of: s) != headFirstLine(of: s) { mismatches += 1 }
}
print("correctness: \(checked) random inputs, mismatches=\(mismatches)")
for c in cases where baseFirstLine(of: c.text) != headFirstLine(of: c.text) { print("MISMATCH on case \(c.name)") }

func median(_ a: [Double]) -> Double { let s = a.sorted(); return s.count % 2 == 1 ? s[s.count/2] : (s[s.count/2-1] + s[s.count/2]) / 2 }

let rounds = 48
print("rounds=\(rounds) per case, base/head interleaved, warm-up before timing; values are ns per call")
for c in cases {
  for _ in 0..<5 { sink &+= runBase(c.text, c.iters / 10 + 1); sink &+= runHead(c.text, c.iters / 10 + 1) }
  var b: [Double] = [], h: [Double] = []
  for r in 0..<rounds {
    func tb() { let t0 = now(); sink &+= runBase(c.text, c.iters); b.append(Double(now() - t0) / Double(c.iters)) }
    func th() { let t0 = now(); sink &+= runHead(c.text, c.iters); h.append(Double(now() - t0) / Double(c.iters)) }
    if r % 2 == 0 { tb(); th() } else { th(); tb() }
  }
  let mb = median(b), mh = median(h)
  print(String(format: "%@ [len=%d scalars, iters/round=%d, samples=%d each]\n  base median %.1f ns (min %.1f, max %.1f)\n  head median %.1f ns (min %.1f, max %.1f)\n  speedup %.2fx", c.name, c.text.unicodeScalars.count, c.iters, b.count, mb, b.min()!, b.max()!, mh, h.min()!, h.max()!, mb / mh))
}
print("sink=\(sink)")
