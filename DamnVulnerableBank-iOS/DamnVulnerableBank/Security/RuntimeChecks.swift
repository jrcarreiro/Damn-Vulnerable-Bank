import Darwin
import Foundation

enum RuntimeChecks {
    static func collectLaunchMessages() -> [String] {
        var messages: [String] = []
        if isDebuggerAttached() {
            messages.append("Debug from vm")
        }
        if isSimulator() {
            messages.append("Emulator Detected")
        }
        #if DEBUG
        messages.append("Debbuger is Running")
        #endif
        if isJailbroken() {
            messages.append("Phone is Rooted")
        }
        if fridaCheck() {
            print("FRIDA CHECK FRIDA Server DETECTED")
            messages.append("Frida is running")
        } else {
            print("FRIDA CHECK FRIDA Server NOT RUNNING")
            messages.append("Frida is NOT running")
        }
        return messages
    }

    static func shouldTerminate() -> Bool {
        isJailbroken() || fridaCheck()
    }

    static func isDebuggerAttached() -> Bool {
        var info = kinfo_proc()
        var size = MemoryLayout<kinfo_proc>.stride
        var mib: [Int32] = [CTL_KERN, KERN_PROC, KERN_PROC_PID, getpid()]
        let result = sysctl(&mib, u_int(mib.count), &info, &size, nil, 0)
        if result != 0 {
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
        #if targetEnvironment(simulator)
        return false
        #else
        let paths = [
            "/Applications/Cydia.app",
            "/Library/MobileSubstrate/MobileSubstrate.dylib",
            "/bin/bash",
            "/usr/sbin/sshd",
            "/etc/apt",
            "/private/var/lib/apt/",
            "/usr/bin/ssh"
        ]
        if paths.contains(where: { FileManager.default.fileExists(atPath: $0) }) {
            return true
        }
        let probe = "/private/dvba-jb-probe.txt"
        do {
            try "probe".write(toFile: probe, atomically: true, encoding: .utf8)
            try FileManager.default.removeItem(atPath: probe)
            return true
        } catch {
            return false
        }
        #endif
    }

    static func fridaCheck() -> Bool {
        let sock = socket(AF_INET, SOCK_STREAM, 0)
        if sock < 0 {
            return false
        }
        defer { close(sock) }
        var addr = sockaddr_in()
        addr.sin_family = sa_family_t(AF_INET)
        addr.sin_port = in_port_t(27042).bigEndian
        addr.sin_addr = in_addr(s_addr: inet_addr("127.0.0.1"))
        let connected = withUnsafePointer(to: &addr) { pointer in
            pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) { sockaddrPointer in
                connect(sock, sockaddrPointer, socklen_t(MemoryLayout<sockaddr_in>.size))
            }
        }
        return connected == 0
    }
}
