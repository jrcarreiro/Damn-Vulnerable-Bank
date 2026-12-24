import Flutter
import Foundation
import UIKit

enum RuntimeChecks {
  static let channelName = "com.app.damnvulnerablebank.flutter/runtime"

  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: channelName, binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "isDebuggerAttached":
        result(isDebuggerAttached())
      case "isSimulator":
        result(isSimulator())
      case "isJailbroken":
        result(isJailbroken())
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  static func isDebuggerAttached() -> Bool {
    var info = kinfo_proc()
    var size = MemoryLayout<kinfo_proc>.stride
    var mib: [Int32] = [CTL_KERN, KERN_PROC, KERN_PROC_PID, getpid()]
    let status = sysctl(&mib, u_int(mib.count), &info, &size, nil, 0)
    if status != 0 {
      return false
    }
    return (info.kp_proc.p_flag & P_TRACED) != 0
  }

  static func isSimulator() -> Bool {
#if targetEnvironment(simulator)
    return true
#else
    return false
#endif
  }

  static func isJailbroken() -> Bool {
    if isSimulator() {
      return false
    }
    let paths = [
      "/Applications/Cydia.app",
      "/Applications/Sileo.app",
      "/Library/MobileSubstrate/MobileSubstrate.dylib",
      "/bin/bash",
      "/usr/sbin/sshd",
      "/etc/apt",
      "/private/var/lib/apt/",
      "/usr/bin/ssh",
    ]
    for path in paths {
      if FileManager.default.fileExists(atPath: path) {
        return true
      }
    }
    let probe = "/private/" + UUID().uuidString
    do {
      try "jailbreak".write(toFile: probe, atomically: true, encoding: .utf8)
      try FileManager.default.removeItem(atPath: probe)
      return true
    } catch {
      return false
    }
  }
}
