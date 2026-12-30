import Flutter
import Foundation

/// Decodes audio files beside the main thread and tells how far it is.
enum DecoderChannel {
  /// Only used on the main thread.
  private static var jobs: [Int: AudioFileDecoder] = [:]

  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "yapwheel/decoder", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      let values = call.arguments as? [String: Any] ?? [:]
      guard let id = values["id"] as? Int else { return result(FlutterMethodNotImplemented) }
      switch call.method {
      case "decode":
        guard let path = values["path"] as? String, let maxMs = values["maxMs"] as? Int else {
          return result(FlutterMethodNotImplemented)
        }
        decode(id, path: path, maxMs: maxMs, channel: channel, result: result)
      case "cancel":
        jobs[id]?.cancel()
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private static func decode(
    _ id: Int, path: String, maxMs: Int, channel: FlutterMethodChannel,
    result: @escaping FlutterResult
  ) {
    var shown = 0
    let job = AudioFileDecoder(path: path, maxMs: maxMs) { share in
      let percent = Int(share * 100)
      guard percent > shown else { return }
      shown = percent
      DispatchQueue.main.async {
        channel.invokeMethod("progress", arguments: ["id": id, "share": share])
      }
    }
    jobs[id] = job
    DispatchQueue.global(qos: .userInitiated).async {
      let answer = Result { try job.decode() }
      DispatchQueue.main.async {
        jobs[id] = nil
        switch answer {
        case .success(let audio?):
          result(["rate": audio.rate, "pcm": FlutterStandardTypedData(bytes: audio.pcm)])
        case .success(nil):
          // Cancelled.
          result(nil)
        case .failure(let error):
          let code = (error as? DecodeError ?? .broken).rawValue
          result(FlutterError(code: code, message: nil, details: nil))
        }
      }
    }
  }
}
