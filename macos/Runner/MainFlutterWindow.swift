import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  /// Size of the window's content (without the title bar) when the app
  /// opens: wide enough for the two-pane layout and the side panel with
  /// every tool, on a 16:9 or wider monitor.
  private static let initialContentSize = NSSize(width: 1671, height: 828)

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController
    // Always open at the size below: macOS would otherwise restore the
    // frame the window had when the app last quit.
    self.isRestorable = false
    self.setFrame(initialFrame(), display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()
  }

  /// [initialContentSize], shrunk to the screen if it is smaller, and
  /// centered on it.
  private func initialFrame() -> NSRect {
    var frame = frameRect(
      forContentRect: NSRect(origin: .zero, size: Self.initialContentSize))
    guard let visible = (screen ?? NSScreen.main)?.visibleFrame else {
      return frame
    }
    frame.size.width = min(frame.width, visible.width)
    frame.size.height = min(frame.height, visible.height)
    frame.origin.x = visible.midX - frame.width / 2
    frame.origin.y = visible.midY - frame.height / 2
    return frame
  }
}
