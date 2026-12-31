// background <App name> <out.tiff>: the installer window's picture, at normal and Retina size.
// Positions match settings.py. The window is 760x520 including a title bar of 32 (28 before macOS 26).
import AppKit

let name = CommandLine.arguments[1]
let width = 760.0, height = 488.0, iconY = 254.0, iconSize = 160.0
let columns = [(208.0, name, name + ".app"), (552.0, "Applications", "Applications")]
// Extra below the window's edge, so a thinner title bar never shows a white strip.
let extra = 24.0

func gray(_ hex: Int) -> NSColor {
  NSColor(
    srgbRed: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255,
    blue: Double(hex & 255) / 255, alpha: 1)
}

func label(_ text: String, _ size: Double, _ weight: NSFont.Weight, _ color: NSColor) -> NSAttributedString {
  NSAttributedString(
    string: text, attributes: [.font: NSFont.systemFont(ofSize: size, weight: weight), .foregroundColor: color])
}

func centered(_ text: NSAttributedString, top: Double) {
  let size = text.size()
  text.draw(at: NSPoint(x: (width - size.width) / 2, y: height - top - size.height))
}

func draw() {
  NSGradient(starting: gray(0x2A2B31), ending: gray(0x18181B))!
    .draw(in: NSRect(x: 0, y: 0, width: width, height: height), angle: -90)
  centered(label("Install \(name)", 30, .semibold, gray(0xF2F2F2)), top: 34)
  centered(label("Drag the icon onto the Applications folder", 15, .regular, gray(0xB4B4BA)), top: 76)

  let y = height - iconY, left = width / 2 - 46, right = width / 2 + 46
  let arrow = NSBezierPath()
  arrow.lineWidth = 6
  arrow.lineCapStyle = .round
  arrow.lineJoinStyle = .round
  arrow.move(to: NSPoint(x: left, y: y))
  arrow.line(to: NSPoint(x: right, y: y))
  arrow.move(to: NSPoint(x: right - 24, y: y + 24))
  arrow.line(to: NSPoint(x: right, y: y))
  arrow.line(to: NSPoint(x: right - 24, y: y - 24))
  gray(0xC9C9CF).setStroke()
  arrow.stroke()

  // Finder writes icon names in black over a picture, in dark mode too, so each gets a light plate.
  gray(0xD9D9DE).setFill()
  for (x, short, long) in columns {
    let font = { (s: String) in label(s, 14, .regular, .black).size().width }
    let plate = max(font(short) + 26, font(long) + 10)
    NSBezierPath(
      roundedRect: NSRect(x: x - plate / 2, y: y - iconSize / 2 - 34, width: plate, height: 24),
      xRadius: 12, yRadius: 12
    ).fill()
  }

  centered(
    label(
      "If macOS blocks the first launch: System Settings › Privacy & Security › Open Anyway", 12, .regular,
      gray(0x9A9AA0)), top: height - 44)
}

let picture = NSImage(size: NSSize(width: width, height: height + extra))
for scale in [1.0, 2.0] {
  let rep = NSBitmapImageRep(
    bitmapDataPlanes: nil, pixelsWide: Int(width * scale), pixelsHigh: Int((height + extra) * scale),
    bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
    bytesPerRow: 0, bitsPerPixel: 0)!
  rep.size = picture.size
  NSGraphicsContext.saveGraphicsState()
  NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
  gray(0x18181B).setFill()
  NSRect(x: 0, y: 0, width: width, height: extra).fill()
  let up = NSAffineTransform()
  up.translateX(by: 0, yBy: extra)
  up.concat()
  draw()
  NSGraphicsContext.restoreGraphicsState()
  picture.addRepresentation(rep)
}
try! picture.tiffRepresentation(using: .lzw, factor: 1)!.write(to: URL(fileURLWithPath: CommandLine.arguments[2]))
