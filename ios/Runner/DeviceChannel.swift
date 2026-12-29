import AVFoundation
import Flutter
import UIKit

/// Microphone permission and how far the screen is turned.
enum DeviceChannel {
  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "yapwheel/device", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "microphone":
        result(microphone())
      case "requestMicrophone":
        AVAudioSession.sharedInstance().requestRecordPermission { _ in
          DispatchQueue.main.async { result(microphone()) }
        }
      case "openAppSettings":
        if let url = URL(string: UIApplication.openSettingsURLString) {
          UIApplication.shared.open(url)
        }
        result(nil)
      case "quarterTurns":
        result(quarterTurns())
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  /// iOS asks only once. After that only its settings help.
  private static func microphone() -> String {
    switch AVAudioSession.sharedInstance().recordPermission {
    case .granted: return "granted"
    case .denied: return "blocked"
    default: return "denied"
    }
  }

  /// Counted like Android's `Display.getRotation()`. "landscapeRight" means
  /// that the lower edge of the phone points to the right.
  private static func quarterTurns() -> Int {
    let scene = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .first
    switch scene?.interfaceOrientation {
    case .landscapeRight: return 1
    case .portraitUpsideDown: return 2
    case .landscapeLeft: return 3
    default: return 0
    }
  }
}
