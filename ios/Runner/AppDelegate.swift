import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private static let shareChannel = "dev.ccsrasec.installments/share"

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "NativeShare") else {
      return
    }
    let channel = FlutterMethodChannel(
      name: Self.shareChannel,
      binaryMessenger: registrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "shareText":
        guard
          let args = call.arguments as? [String: Any],
          let text = args["text"] as? String,
          !text.isEmpty
        else {
          result(FlutterError(code: "invalid_args", message: "text is required", details: nil))
          return
        }
        result(Self.presentShareSheet(text: text, subject: args["subject"] as? String))
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private static func presentShareSheet(text: String, subject: String?) -> Bool {
    guard let presenter = topViewController() else { return false }
    let sheet = UIActivityViewController(
      activityItems: [ShareItem(text: text, subject: subject)],
      applicationActivities: nil
    )
    // No iPad a folha é um popover e precisa de uma âncora, senão o app cai.
    if let popover = sheet.popoverPresentationController {
      popover.sourceView = presenter.view
      popover.sourceRect = CGRect(
        x: presenter.view.bounds.midX, y: presenter.view.bounds.midY, width: 0, height: 0)
      popover.permittedArrowDirections = []
    }
    presenter.present(sheet, animated: true)
    return true
  }

  private static func topViewController() -> UIViewController? {
    let window = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap { $0.windows }
      .first { $0.isKeyWindow }
    var top = window?.rootViewController
    while let presented = top?.presentedViewController {
      top = presented
    }
    return top
  }
}

/// Texto com assunto: o e-mail usa o assunto, os outros apps só o texto.
private final class ShareItem: NSObject, UIActivityItemSource {
  private let text: String
  private let subject: String?

  init(text: String, subject: String?) {
    self.text = text
    self.subject = subject
  }

  func activityViewControllerPlaceholderItem(_ controller: UIActivityViewController) -> Any {
    text
  }

  func activityViewController(
    _ controller: UIActivityViewController,
    itemForActivityType activityType: UIActivity.ActivityType?
  ) -> Any? {
    text
  }

  func activityViewController(
    _ controller: UIActivityViewController,
    subjectForActivityType activityType: UIActivity.ActivityType?
  ) -> String {
    subject ?? ""
  }
}
