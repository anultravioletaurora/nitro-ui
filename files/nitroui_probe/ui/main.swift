import UIKit
let tap = UITapGestureRecognizer()
let pan = UIPanGestureRecognizer()
let long = UILongPressGestureRecognizer()
for v in [Double.nan, .infinity, -.infinity, 1e300, -1e300] {
  tap.numberOfTapsRequired = gestureCount(v)
  tap.numberOfTouchesRequired = gestureCount(v)
  pan.maximumNumberOfTouches = gestureCount(v)
  pan.minimumNumberOfTouches = gestureCount(v)
  long.numberOfTapsRequired = gestureCount(v)
  long.numberOfTouchesRequired = gestureCount(v)
  print("UIKIT v=\(v) tap=\(tap.numberOfTapsRequired)/\(tap.numberOfTouchesRequired) pan=\(pan.minimumNumberOfTouches)..\(pan.maximumNumberOfTouches) long=\(long.numberOfTapsRequired)/\(long.numberOfTouchesRequired)")
}
tap.numberOfTapsRequired = gestureCount(2); tap.numberOfTouchesRequired = gestureCount(1)
pan.minimumNumberOfTouches = gestureCount(1); pan.maximumNumberOfTouches = gestureCount(3)
long.numberOfTapsRequired = gestureCount(1); long.numberOfTouchesRequired = gestureCount(2)
let ok = tap.numberOfTapsRequired == 2 && tap.numberOfTouchesRequired == 1 && pan.minimumNumberOfTouches == 1 && pan.maximumNumberOfTouches == 3 && long.numberOfTapsRequired == 1 && long.numberOfTouchesRequired == 2
print("UIKIT later-valid-values \(ok ? "PASS" : "FAIL") tap=\(tap.numberOfTapsRequired)/\(tap.numberOfTouchesRequired) pan=\(pan.minimumNumberOfTouches)..\(pan.maximumNumberOfTouches) long=\(long.numberOfTapsRequired)/\(long.numberOfTouchesRequired)")
exit(ok ? 0 : 1)
