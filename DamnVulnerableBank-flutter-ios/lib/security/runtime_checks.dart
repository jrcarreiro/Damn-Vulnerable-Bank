import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class RuntimeChecks {
  static const MethodChannel _channel =
      MethodChannel('com.app.damnvulnerablebank.flutter/runtime');

  static Future<bool> isDebuggerAttached() async {
    try {
      final value = await _channel.invokeMethod<bool>('isDebuggerAttached');
      return value ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> isSimulator() async {
    try {
      final value = await _channel.invokeMethod<bool>('isSimulator');
      if (value != null) {
        return value;
      }
    } catch (_) {}
    try {
      if (Platform.isIOS) {
        final info = await DeviceInfoPlugin().iosInfo;
        return !info.isPhysicalDevice;
      }
    } catch (_) {}
    return false;
  }

  static bool isDebugBuild() => kDebugMode;

  static Future<bool> isJailbroken() async {
    try {
      final value = await _channel.invokeMethod<bool>('isJailbroken');
      if (value != null) {
        return value;
      }
    } catch (_) {}
    return _dartJailbreakFallback();
  }

  static bool _dartJailbreakFallback() {
    if (!Platform.isIOS) {
      return false;
    }
    const paths = [
      '/Applications/Cydia.app',
      '/Applications/Sileo.app',
      '/Library/MobileSubstrate/MobileSubstrate.dylib',
      '/bin/bash',
      '/usr/sbin/sshd',
      '/etc/apt',
    ];
    for (final path in paths) {
      if (File(path).existsSync()) {
        return true;
      }
    }
    return false;
  }

  static Future<bool> isFridaRunning() async {
    try {
      final socket = await Socket.connect(
        '127.0.0.1',
        27042,
        timeout: const Duration(milliseconds: 400),
      );
      socket.destroy();
      return true;
    } catch (_) {
      return false;
    }
  }
}
