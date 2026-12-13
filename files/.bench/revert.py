import sys
from pathlib import Path

# Rebuild the base View.swift by removing exactly the block this PR adds.
path = Path(sys.argv[1])
text = path.read_text()
block = (
    "    // A translated, positive diagonal scale needs no Core Animation decomposition.\n"
    "    var matrix = view.transform3D\n"
    "    if matrix.m11 > 0 && matrix.m22 > 0 && matrix.m33 > 0 && matrix.m44 == 1\n"
    "        && matrix.m12 == 0 && matrix.m13 == 0 && matrix.m14 == 0\n"
    "        && matrix.m21 == 0 && matrix.m23 == 0 && matrix.m24 == 0\n"
    "        && matrix.m31 == 0 && matrix.m32 == 0 && matrix.m34 == 0 {\n"
    "      if matrix.m11 != next.x || matrix.m22 != next.y || matrix.m33 != next.z {\n"
    "        matrix.m11 = CGFloat(next.x)\n"
    "        matrix.m22 = CGFloat(next.y)\n"
    "        matrix.m33 = CGFloat(next.z)\n"
    "        view.transform3D = matrix\n"
    "      }\n"
    "      return\n"
    "    }\n"
)
if text.count(block) != 1:
    raise SystemExit("PR fast-path block not found exactly once in " + str(path))
path.write_text(text.replace(block, ""))
print("Removed the axis-aligned scale fast path from", path)
