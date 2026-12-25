import Cocoa
import FlutterMacOS
import Network

class MainFlutterWindow: NSWindow {
  /// The side of `org.screenone.app/device` that only the system knows.
  private let device = DeviceChannel()

  /// Its full screen, for the buttons of the player.
  private let fullScreen = FullScreenChannel()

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
