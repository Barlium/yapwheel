import AudioToolbox
import Foundation

/// The raw value is a name of the Dart enum `WavProblem`.
enum DecodeError: String, Error {
  case unsupported, broken, empty, tooLong
}

/// Turns one audio file into samples with the decoders of the phone.
final class AudioFileDecoder {
  /// Mono, 16 bit, little endian.
  struct Audio {
    let rate: Int
    let pcm: Data
  }

  private static let blockFrames = 8192

  /// Encoders fill up the last block, that must not make a file too long.
  private static let toleranceMs = 200

  private let path: String
  private let maxMs: Int
  private let onProgress: (Double) -> Void
  private let lock = NSLock()
  private var cancelled = false

  init(path: String, maxMs: Int, onProgress: @escaping (Double) -> Void) {
    self.path = path
    self.maxMs = maxMs
    self.onProgress = onProgress
  }

  func cancel() {
    lock.lock()
    cancelled = true
    lock.unlock()
  }

  private var isCancelled: Bool {
    lock.lock()
    defer { lock.unlock() }
    return cancelled
  }

  /// Nil when cancelled. Blocks, so never call it on the main thread.
  func decode() throws -> Audio? {
    var opened: ExtAudioFileRef?
    let url = URL(fileURLWithPath: path) as CFURL
    guard ExtAudioFileOpenURL(url, &opened) == noErr, let file = opened else {
      throw DecodeError.unsupported
    }
    defer { ExtAudioFileDispose(file) }

    let source = try format(of: file)
    let rate = Int(source.mSampleRate)
    let channels = Int(source.mChannelsPerFrame)
    guard rate > 0, channels > 0 else { throw DecodeError.unsupported }
    try setOutput(of: file, rate: source.mSampleRate, channels: channels)
    let total = length(of: file)

    var pcm = Data()
    var frames = 0
    var block = [Int16](repeating: 0, count: Self.blockFrames * channels)
    while !isCancelled {
      let count = try read(file, into: &block, channels: channels)
      if count == 0 {
        guard frames > 0 else { throw DecodeError.empty }
        return Audio(rate: rate, pcm: pcm.prefix(maxMs * rate / 1000 * 2))
      }
      pcm.append(mix(block, frames: count, channels: channels))
      frames += count
      if frames * 1000 > (maxMs + Self.toleranceMs) * rate { throw DecodeError.tooLong }
      if total > 0 { onProgress(Double(frames) / Double(total)) }
    }
    return nil
  }

  private func format(of file: ExtAudioFileRef) throws -> AudioStreamBasicDescription {
    var format = AudioStreamBasicDescription()
    var size = UInt32(MemoryLayout<AudioStreamBasicDescription>.size)
    guard
      ExtAudioFileGetProperty(file, kExtAudioFileProperty_FileDataFormat, &size, &format) == noErr
    else { throw DecodeError.unsupported }
    return format
  }

  private func setOutput(of file: ExtAudioFileRef, rate: Double, channels: Int) throws {
    let frameBytes = UInt32(2 * channels)
    var output = AudioStreamBasicDescription(
      mSampleRate: rate,
      mFormatID: kAudioFormatLinearPCM,
      mFormatFlags: kAudioFormatFlagIsSignedInteger | kAudioFormatFlagIsPacked,
      mBytesPerPacket: frameBytes,
      mFramesPerPacket: 1,
      mBytesPerFrame: frameBytes,
      mChannelsPerFrame: UInt32(channels),
      mBitsPerChannel: 16,
      mReserved: 0
    )
    let size = UInt32(MemoryLayout<AudioStreamBasicDescription>.size)
    guard
      ExtAudioFileSetProperty(file, kExtAudioFileProperty_ClientDataFormat, size, &output) == noErr
    else { throw DecodeError.unsupported }
  }

  /// Zero when the file does not say it.
  private func length(of file: ExtAudioFileRef) -> Int64 {
    var frames: Int64 = 0
    var size = UInt32(MemoryLayout<Int64>.size)
    ExtAudioFileGetProperty(file, kExtAudioFileProperty_FileLengthFrames, &size, &frames)
    return frames
  }

  private func read(
    _ file: ExtAudioFileRef, into block: inout [Int16], channels: Int
  ) throws -> Int {
    var count = UInt32(Self.blockFrames)
    let status = block.withUnsafeMutableBytes { bytes -> OSStatus in
      var buffers = AudioBufferList(
        mNumberBuffers: 1,
        mBuffers: AudioBuffer(
          mNumberChannels: UInt32(channels),
          mDataByteSize: UInt32(bytes.count),
          mData: bytes.baseAddress
        )
      )
      return ExtAudioFileRead(file, &count, &buffers)
    }
    guard status == noErr else { throw DecodeError.broken }
    return Int(count)
  }

  /// Mixes all channels into one.
  private func mix(_ block: [Int16], frames: Int, channels: Int) -> Data {
    var mono = [Int16](repeating: 0, count: frames)
    for frame in 0..<frames {
      var sum = 0
      for channel in 0..<channels { sum += Int(block[frame * channels + channel]) }
      mono[frame] = Int16(sum / channels)
    }
    return mono.withUnsafeBytes { Data($0) }
  }
}
