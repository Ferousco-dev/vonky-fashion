import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)
    self.title = "Vonky"
    // The sidebar runs to the top, under the three window buttons.
    self.titleVisibility = .hidden
    self.titlebarAppearsTransparent = true
    self.styleMask.insert(.fullSizeContentView)
    // Never narrower than the sidebar layout needs.
    self.minSize = NSSize(width: 900, height: 620)
    if windowFrame.width < 1100 {
      self.setContentSize(NSSize(width: 1180, height: 780))
      self.center()
    }

    RegisterGeneratedPlugins(registry: flutterViewController)

    let channel = FlutterMethodChannel(
      name: "vonky/paper", binaryMessenger: flutterViewController.engine.binaryMessenger)
    channel.setMethodCallHandler { [weak self] call, result in
      self?.paper(call, result)
    }

    super.awakeFromNib()
  }

  /// Opens the Mac's own print or share panel for a picture of a receipt.
  private func paper(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    if call.method == "open" {
      // Web links only, opened in the browser.
      if let text = call.arguments as? String, let link = URL(string: text),
        link.scheme == "https" || link.scheme == "http"
      {
        NSWorkspace.shared.open(link)
        result(nil)
      } else {
        result(FlutterError(code: "unavailable", message: nil, details: nil))
      }
      return
    }
    guard let data = (call.arguments as? FlutterStandardTypedData)?.data,
      let image = NSImage(data: data), let view = contentView
    else {
      result(FlutterError(code: "unavailable", message: nil, details: nil))
      return
    }
    switch call.method {
    case "print":
      // Captured at three times its size, so it prints at a third.
      let size = NSSize(width: image.size.width / 3, height: image.size.height / 3)
      let page = NSImageView(frame: NSRect(origin: .zero, size: size))
      page.image = image
      page.imageScaling = .scaleProportionallyUpOrDown
      let job = NSPrintOperation(view: page)
      job.jobTitle = "Receipt"
      job.runModal(for: self, delegate: nil, didRun: nil, contextInfo: nil)
      result(nil)
    case "share":
      let picker = NSSharingServicePicker(items: [image])
      let top = NSRect(x: view.bounds.midX, y: view.bounds.maxY - 80, width: 1, height: 1)
      picker.show(relativeTo: top, of: view, preferredEdge: .minY)
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}
