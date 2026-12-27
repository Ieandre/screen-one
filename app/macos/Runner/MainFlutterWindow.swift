import AVFoundation
import Cocoa
import FlutterMacOS
import Network
import Security

class MainFlutterWindow: NSWindow {
  /// The side of `org.screenone.app/device` that only the system knows.
  private let device = DeviceChannel()

  /// Its full screen, for the buttons of the player.
  private let fullScreen = FullScreenChannel()

  /// What the plugin of the secure storage does not do on a Mac.
  private let keychain = KeychainChannel()

  private let sound = SoundChannel()

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    // 16:9, as on Windows; the screens are laid out for a television.
    setContentSize(NSSize(width: 1280, height: 720))
    contentMinSize = NSSize(width: 960, height: 540)
    contentViewController = flutterViewController
    center()
    // Where it was closed, when it was already opened.
    setFrameAutosaveName("Main")

    RegisterGeneratedPlugins(registry: flutterViewController)
    device.register(with: flutterViewController.engine.binaryMessenger)
    keychain.register(with: flutterViewController.engine.binaryMessenger)
    sound.register(with: flutterViewController.engine.binaryMessenger)
    fullScreen.register(
      with: flutterViewController.engine.binaryMessenger,
      window: self
    )

    super.awakeFromNib()
  }
}

/// The Mac's side of `org.screenone.app/device`, as `MainActivity` is on
/// Android: whether the Mac is connected to a network, and its settings.
final class DeviceChannel {
  private let monitor = NWPathMonitor()

  /// Whether a network is there; nil until the system has told.
  /// Read and written on the main thread only.
  private var connected: Bool?

  func register(with messenger: FlutterBinaryMessenger) {
    monitor.pathUpdateHandler = { [weak self] path in
      let satisfied = path.status == .satisfied
      DispatchQueue.main.async { self?.connected = satisfied }
    }
    monitor.start(queue: DispatchQueue(label: "org.screenone.app.network"))

    let channel = FlutterMethodChannel(
      name: "org.screenone.app/device",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "hasInternet":
        result(self?.connected)
      case "openNetworkSettings":
        // The pane of System Settings for the network, on every version
        // from macOS 12.
        if let url = URL(
          string: "x-apple.systempreferences:com.apple.preference.network"
        ) {
          NSWorkspace.shared.open(url)
        }
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  deinit {
    monitor.cancel()
  }
}

/// The Mac's side of `org.screenone.app/window`: takes the full screen, and
/// tells when it changes, as the green button and the menu do it too.
final class FullScreenChannel {
  private weak var window: NSWindow?
  private var observers: [NSObjectProtocol] = []

  func register(with messenger: FlutterBinaryMessenger, window: NSWindow) {
    self.window = window
    let channel = FlutterMethodChannel(
      name: "org.screenone.app/window",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "isFullScreen":
        result(self?.isFullScreen ?? false)
      case "setFullScreen":
        if let enabled = call.arguments as? Bool, enabled != self?.isFullScreen {
          self?.window?.toggleFullScreen(nil)
        }
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    for (name, enabled) in [
      (NSWindow.didEnterFullScreenNotification, true),
      (NSWindow.didExitFullScreenNotification, false),
    ] {
      observers.append(
        NotificationCenter.default.addObserver(
          forName: name,
          object: window,
          queue: .main
        ) { _ in
          channel.invokeMethod("fullScreenChanged", arguments: enabled)
        }
      )
    }
  }

  private var isFullScreen: Bool {
    window?.styleMask.contains(.fullScreen) ?? false
  }

  deinit {
    observers.forEach(NotificationCenter.default.removeObserver)
  }
}

/// The Mac's side of `org.screenone.app/keychain`: finds the items of every
/// build of the app and empties them, without reading any. Reading one of
/// another build makes macOS ask for the password of the Mac.
final class KeychainChannel {
  func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "org.screenone.app/keychain",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self,
        let arguments = call.arguments as? [String: Any],
        let account = arguments["account"] as? String
      else {
        result(FlutterMethodNotImplemented)
        return
      }
      do {
        switch call.method {
        case "find":
          result([
            "build": try self.build(),
            "current": UserDefaults.standard.string(forKey: self.inUse(account)),
            "names": try self.names(of: account),
          ])
        case "use":
          UserDefaults.standard.set(
            arguments["name"] as? String,
            forKey: self.inUse(account)
          )
          result(nil)
        case "empty":
          for name in arguments["names"] as? [String] ?? [] {
            try self.empty(name, of: account)
          }
          result(nil)
        default:
          result(FlutterMethodNotImplemented)
        }
      } catch {
        result(
          FlutterError(
            code: "keychain \((error as NSError).code)",
            message: nil,
            details: nil
          )
        )
      }
    }
  }

  private func inUse(_ account: String) -> String {
    "keychain.\(account)"
  }

  private func items(of account: String) -> [CFString: Any] {
    [kSecClass: kSecClassGenericPassword, kSecAttrService: account]
  }

  private func names(of account: String) throws -> [String] {
    var query = items(of: account)
    query[kSecMatchLimit] = kSecMatchLimitAll
    query[kSecReturnAttributes] = true
    var found: CFTypeRef?
    let status = SecItemCopyMatching(query as CFDictionary, &found)
    if status == errSecItemNotFound { return [] }
    try check(status)
    let attributes = found as? [[String: Any]] ?? []
    return attributes.compactMap { $0[kSecAttrAccount as String] as? String }
  }

  private func empty(_ name: String, of account: String) throws {
    var query = items(of: account)
    query[kSecAttrAccount] = name
    // Never empty data: macOS then asks for the password of the Mac.
    let nothing: [CFString: Any] = [kSecValueData: Data("{}".utf8)]
    try check(SecItemUpdate(query as CFDictionary, nothing as CFDictionary))
  }

  /// The hash of the signature: what the keychain knows a build by, without
  /// an Apple certificate.
  private func build() throws -> String {
    var code: SecCode?
    try check(SecCodeCopySelf([], &code))
    var file: SecStaticCode?
    try check(SecCodeCopyStaticCode(code!, [], &file))
    var signature: CFDictionary?
    try check(SecCodeCopySigningInformation(file!, [], &signature))
    let hash = (signature as? [String: Any])?[kSecCodeInfoUnique as String]
    guard let hash = hash as? Data else {
      throw NSError(domain: NSOSStatusErrorDomain, code: Int(errSecCSUnsigned))
    }
    return hash.map { String(format: "%02x", $0) }.joined()
  }

  private func check(_ status: OSStatus) throws {
    guard status == errSecSuccess else {
      throw NSError(domain: NSOSStatusErrorDomain, code: Int(status))
    }
  }
}

/// The Mac's side of `org.screenone.app/sound`: plays the sound of the
/// opening, for `DeviceOpeningSound`.
final class SoundChannel {
  private static let sampleRate = 48_000.0
  private static let channels = 2

  /// Waking the sound output up takes long: never on the main thread.
  private let work = DispatchQueue(
    label: "org.screenone.app.sound",
    qos: .userInteractive
  )

  /// On `work` only.
  private var engine: AVAudioEngine?
  private var cues: [String: (player: AVAudioPlayerNode, sound: AVAudioPCMBuffer)] = [:]

  func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "org.screenone.app/sound",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "prepare":
        let samples = call.arguments as? [String: FlutterStandardTypedData] ?? [:]
        self?.answer(result) { $0.prepare(samples) }
      case "play":
        let name = call.arguments as? String ?? ""
        self?.answer(result) { $0.play(name) }
      case "release":
        self?.answer(result) {
          $0.release()
          return nil
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func answer(
    _ result: @escaping FlutterResult,
    with task: @escaping (SoundChannel) -> Int?
  ) {
    work.async { [self] in
      let latency = task(self)
      DispatchQueue.main.async { result(latency) }
    }
  }

  /// Loads the cues, by name; nil without a sound output.
  private func prepare(_ samples: [String: FlutterStandardTypedData]) -> Int? {
    release()
    let engine = AVAudioEngine()
    // Without an output, the mixer would stop the app.
    let output = engine.outputNode.outputFormat(forBus: 0)
    guard output.sampleRate > 0, output.channelCount > 0,
      let format = AVAudioFormat(
        standardFormatWithSampleRate: Self.sampleRate,
        channels: AVAudioChannelCount(Self.channels)
      )
    else { return nil }
    var cues: [String: (player: AVAudioPlayerNode, sound: AVAudioPCMBuffer)] = [:]
    for (name, bytes) in samples {
      guard let sound = Self.sound(of: bytes.data, in: format) else { return nil }
      let player = AVAudioPlayerNode()
      engine.attach(player)
      engine.connect(player, to: engine.mainMixerNode, format: format)
      cues[name] = (player, sound)
    }
    do {
      try engine.start()
    } catch {
      return nil
    }
    // Already playing nothing, a player starts its sound at once.
    cues.values.forEach { $0.player.play() }
    self.engine = engine
    self.cues = cues
    return latency(of: engine)
  }

  private func play(_ name: String) -> Int? {
    guard let engine, engine.isRunning, let cue = cues[name] else { return nil }
    cue.player.scheduleBuffer(cue.sound)
    return latency(of: engine)
  }

  private func release() {
    engine?.stop()
    engine = nil
    cues = [:]
  }

  /// How long a sound takes to be heard, in milliseconds.
  private func latency(of engine: AVAudioEngine) -> Int {
    Int((engine.outputNode.presentationLatency * 1000).rounded())
  }

  /// The samples, 16 bits and stereo, as the engine wants them.
  private static func sound(
    of data: Data,
    in format: AVAudioFormat
  ) -> AVAudioPCMBuffer? {
    let frames = data.count / (channels * MemoryLayout<Int16>.size)
    guard
      let buffer = AVAudioPCMBuffer(
        pcmFormat: format,
        frameCapacity: AVAudioFrameCount(frames)
      ),
      let output = buffer.floatChannelData
    else { return nil }
    buffer.frameLength = AVAudioFrameCount(frames)
    data.withUnsafeBytes { bytes in
      for frame in 0..<frames {
        for channel in 0..<channels {
          let sample = bytes.loadUnaligned(
            fromByteOffset: (frame * channels + channel) * MemoryLayout<Int16>.size,
            as: Int16.self
          )
          output[channel][frame] = Float(Int16(littleEndian: sample)) / 32_768
        }
      }
    }
    return buffer
  }
}
