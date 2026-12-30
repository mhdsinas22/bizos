import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    if let url = launchOptions?[.url] as? URL {
      _ = ShortcutBridge.shared.handleOpenURL(url)
      _ = VoiceExpenseBridge.shared.handleOpenURL(url)
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ShortcutBridge") {
      ShortcutBridge.shared.setup(with: registrar.messenger())
    }
    if let voiceRegistrar = engineBridge.pluginRegistry.registrar(forPlugin: "VoiceExpenseBridge") {
      VoiceExpenseBridge.shared.setup(with: voiceRegistrar.messenger())
    }
  }

  override func application(
    _ app: UIApplication,
    open url: URL,
    options: [UIApplication.OpenURLOptionsKey: Any] = [:]
  ) -> Bool {
    if VoiceExpenseBridge.shared.handleOpenURL(url) {
      return true
    }
    if ShortcutBridge.shared.handleOpenURL(url) {
      return true
    }
    return super.application(app, open: url, options: options)
  }
}
