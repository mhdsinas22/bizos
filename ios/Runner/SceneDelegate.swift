import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  override func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    super.scene(scene, openURLContexts: URLContexts)
    for context in URLContexts {
      _ = VoiceExpenseBridge.shared.handleOpenURL(context.url)
      _ = ShortcutBridge.shared.handleOpenURL(context.url)
    }
  }
}
