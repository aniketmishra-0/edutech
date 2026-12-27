import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var privacyOverlay: UIView?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Observe iOS screen recording / capture changes to display a privacy shield.
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handleCaptureChange),
      name: UIScreen.capturedDidChangeNotification,
      object: nil
    )
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  @objc private func handleCaptureChange() {
    DispatchQueue.main.async { [weak self] in
      guard let self = self,
            let window = self.window else { return }
      if UIScreen.main.isCaptured {
        if self.privacyOverlay == nil {
          let overlay = UIView(frame: window.bounds)
          overlay.autoresizingMask = [.flexibleWidth, .flexibleHeight]
          overlay.backgroundColor = UIColor(red: 0.10, green: 0.11, blue: 0.13, alpha: 0.96)
          let label = UILabel()
          label.text = "Screen Recording Blocked\nSoftPrep Proctored Mode"
          label.textColor = .white
          label.numberOfLines = 2
          label.textAlignment = .center
          label.font = UIFont.boldSystemFont(ofSize: 18)
          label.translatesAutoresizingMaskIntoConstraints = false
          overlay.addSubview(label)
          NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: overlay.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: overlay.centerYAnchor),
          ])
          self.privacyOverlay = overlay
        }
        window.addSubview(self.privacyOverlay!)
      } else {
        self.privacyOverlay?.removeFromSuperview()
      }
    }
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
