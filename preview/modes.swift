import CoreGraphics
let d = CGMainDisplayID()
let all = CGDisplayCopyAllDisplayModes(d, [kCGDisplayShowDuplicateLowResolutionModes: kCFBooleanTrue] as CFDictionary) as! [CGDisplayMode]
for m in all { print("mode", m.width, m.height, m.pixelWidth, m.pixelHeight) }
if let m = all.filter({ $0.pixelWidth == 2 * $0.width && $0.width >= 1024 && $0.height >= 700 }).min(by: { $0.width < $1.width }) {
  var c: CGDisplayConfigRef?
  CGBeginDisplayConfiguration(&c); CGConfigureDisplayWithDisplayMode(c, d, m, nil)
  print("switch to 2x:", CGCompleteDisplayConfiguration(c, .forSession).rawValue)
}
