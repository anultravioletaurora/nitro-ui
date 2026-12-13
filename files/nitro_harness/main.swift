import Foundation
struct RuntimeError: Error { init(_ m: String) {} }
let text = try! String(contentsOfFile: CommandLine.arguments[1], encoding: .utf8)
var lines = text.components(separatedBy: "\n")
if lines.last == "" { lines.removeLast() }
for line in lines {
  do { _ = try WebSocketURL.parse(line); print("ACCEPT") } catch { print("REJECT") }
}
