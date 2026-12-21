import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// The network of the device, as its system tells it: on Android, through
/// `MainActivity`; on macOS, through `MainFlutterWindow`; on Windows,
/// through `wininet`.
final class DeviceNetwork implements NetworkStatus {
  /// The network of this device.
  const new();

  static const _channel = MethodChannel('org.screenone.app/device');

  @override
  Future<bool?> hasInternet() async {
    if (Platform.isAndroid || Platform.isMacOS) {
      return await _channel.invokeMethod<bool>('hasInternet');
    }
    if (Platform.isWindows) return _windowsConnected();
    return null;
  }

  @override
  Future<void> openSettings() async {
    if (Platform.isAndroid || Platform.isMacOS) {
      await _channel.invokeMethod<void>('openNetworkSettings');
    } else if (Platform.isWindows) {
      await Process.start('explorer.exe', const ['ms-settings:network']);
    }
  }
}

/// Whether Windows has a connection: to a network, not checked further.
bool _windowsConnected() {
  // Loaded, its functions are found in the process.
  DynamicLibrary.open('wininet.dll');
  final flags = Uint32List(1);
  return _internetGetConnectedState(flags.address, 0) != 0;
}

@Native<Int32 Function(Pointer<Uint32>, Uint32)>(
  symbol: 'InternetGetConnectedState',
  isLeaf: true,
)
external int _internetGetConnectedState(Pointer<Uint32> flags, int reserved);
