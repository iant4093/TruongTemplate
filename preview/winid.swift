import CoreGraphics
import Foundation
let want = CommandLine.arguments[1]
for w in CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as! [[String: Any]] {
  let owner = w[kCGWindowOwnerName as String] as? String ?? "", n = w[kCGWindowName as String] as? String ?? ""
  if owner == "Finder" && n == want { print(w[kCGWindowNumber as String]!); exit(0) }
}
