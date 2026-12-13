import sys
from pathlib import Path

path = Path(sys.argv[1])
source = path.read_text()
start_marker = "    // A translated, positive diagonal scale needs no Core Animation decomposition.\n"
end_marker = "      return\n    }\n    let current = scale\n"
start = source.index(start_marker)
end = source.index(end_marker, start)
reverted = source[:start] + "    let current = scale\n" + source[end + len(end_marker):]
assert "needs no Core Animation decomposition" not in reverted
assert "matrix.m44" not in reverted
assert reverted.count("let current = scale") == 1
path.write_text(reverted)
print(f"Removed {len(source) - len(reverted)} bytes of the axis-aligned fast path from {path}")
