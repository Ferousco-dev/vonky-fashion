import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    if let registrar = self.registrar(forPlugin: "VonkyPaper") {
      let channel = FlutterMethodChannel(
        name: "vonky/paper", binaryMessenger: registrar.messenger())
      channel.setMethodCallHandler { [weak self] call, result in
        self?.paper(call, result)
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// Opens the phone's own print or share sheet for a picture of a receipt.
  private func paper(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    if call.method == "open" {
      // Web links only, opened in the browser.
      if let text = call.arguments as? String, let link = URL(string: text),
        link.scheme == "https" || link.scheme == "http"
      {
        UIApplication.shared.open(link)
        result(nil)
      } else {
        result(FlutterError(code: "unavailable", message: nil, details: nil))
      }
      return
    }
    guard let data = (call.arguments as? FlutterStandardTypedData)?.data,
      let image = UIImage(data: data), var top = window?.rootViewController
    else {
      result(FlutterError(code: "unavailable", message: nil, details: nil))
      return
    }
    while let next = top.presentedViewController { top = next }
    switch call.method {
    case "print":
      let info = UIPrintInfo(dictionary: nil)
      info.outputType = .general
      info.jobName = "Receipt"
      let printer = UIPrintInteractionController.shared
      printer.printInfo = info
      printer.printingItem = image
      printer.present(animated: true, completionHandler: nil)
      result(nil)
    case "share":
      let sheet = UIActivityViewController(activityItems: [image], applicationActivities: nil)
      sheet.popoverPresentationController?.sourceView = top.view
      sheet.popoverPresentationController?.sourceRect = CGRect(
        x: top.view.bounds.midX, y: 80, width: 1, height: 1)
      top.present(sheet, animated: true)
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}
