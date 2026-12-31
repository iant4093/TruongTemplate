import AppKit
// background <App name> <dark|light> <out.tiff> <w> <h> <iconY> <iconSize> <leftX> <rightX> [plate]
let a = CommandLine.arguments
let name = a[1], dark = a[2] == "dark", out = a[3]
let W = Double(a[4])!, H = Double(a[5])! - 32, iconY = Double(a[6])!, S = Double(a[7])!, lx = Double(a[8])!, rx = Double(a[9])!
func rgb(_ h: Int, _ al: Double = 1) -> NSColor {
  NSColor(srgbRed: Double(h >> 16 & 255) / 255, green: Double(h >> 8 & 255) / 255, blue: Double(h & 255) / 255, alpha: al)
}
struct Look { let top, bottom, title, sub, foot, arrow, glow, plate: NSColor }
let look = dark
  ? Look(top: rgb(0x2A2B31), bottom: rgb(0x18181B), title: rgb(0xF2F2F2), sub: rgb(0xB4B4BA), foot: rgb(0x9A9AA0), arrow: rgb(0xC9C9CF), glow: rgb(0x8A8F9E, 0.30), plate: rgb(0xD9D9DE))
  : Look(top: rgb(0xFAF7F1), bottom: rgb(0xEDE6DA), title: rgb(0x2B2521), sub: rgb(0x6B6058), foot: rgb(0x75695F), arrow: rgb(0x5A4A3E), glow: rgb(0xFFFFFF, 0.9), plate: rgb(0x767676))
func text(_ s: String, _ size: Double, _ w: NSFont.Weight, _ c: NSColor, _ topY: Double) {
  let str = NSAttributedString(string: s, attributes: [.font: NSFont.systemFont(ofSize: size, weight: w), .foregroundColor: c])
  let sz = str.size()
  str.draw(at: NSPoint(x: (W - sz.width) / 2, y: H - topY - sz.height))
}
func draw() {
  NSGradient(starting: look.top, ending: look.bottom)!.draw(in: NSRect(x: 0, y: 0, width: W, height: H), angle: -90)
  for x in [lx, rx] {
    NSGradient(starting: look.glow, ending: look.glow.withAlphaComponent(0))!
      .draw(fromCenter: NSPoint(x: x, y: H - iconY), radius: 0, toCenter: NSPoint(x: x, y: H - iconY), radius: S * 1.25, options: [])
  }
  text("Install \(name)", 30, .semibold, look.title, 34)
  text("Drag the icon onto the Applications folder", 15, .regular, look.sub, 76)
  let mid = (lx + rx) / 2, y = H - iconY, len = 92.0
  let p = NSBezierPath(); p.lineWidth = 6; p.lineCapStyle = .round; p.lineJoinStyle = .round
  p.move(to: NSPoint(x: mid - len / 2, y: y)); p.line(to: NSPoint(x: mid + len / 2, y: y))
  p.move(to: NSPoint(x: mid + len / 2 - 24, y: y + 24)); p.line(to: NSPoint(x: mid + len / 2, y: y)); p.line(to: NSPoint(x: mid + len / 2 - 24, y: y - 24))
  look.arrow.setStroke(); p.stroke()
  // Finder writes icon names in black over a picture, so the dark look puts a light plate behind them.
  if dark {
    for (x, label) in [(lx, name), (rx, "Applications")] {
      let w = NSAttributedString(string: label == name ? label + ".app" : label, attributes: [.font: NSFont.systemFont(ofSize: 14)]).size().width + (label == name ? 10 : 26)
      look.plate.setFill()
      NSBezierPath(roundedRect: NSRect(x: x - w / 2, y: H - (iconY + S / 2 + 10) - 24, width: w, height: 24), xRadius: 12, yRadius: 12).fill()
    }
  }
  text("If macOS blocks the first launch: System Settings › Privacy & Security › Open Anyway", 12, .regular, look.foot, H - 44)
}
let extra = 24.0
let img = NSImage(size: NSSize(width: W, height: H + extra))
for scale in [1.0, 2.0] {
  let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(W * scale), pixelsHigh: Int((H + extra) * scale), bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
  rep.size = NSSize(width: W, height: H + extra)
  NSGraphicsContext.saveGraphicsState()
  NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
  look.bottom.setFill(); NSRect(x: 0, y: 0, width: W, height: extra).fill()
  let move = NSAffineTransform(); move.translateX(by: 0, yBy: extra); move.concat()
  draw()
  NSGraphicsContext.restoreGraphicsState()
  img.addRepresentation(rep)
}
try! img.tiffRepresentation(using: .lzw, factor: 1)!.write(to: URL(fileURLWithPath: out))
