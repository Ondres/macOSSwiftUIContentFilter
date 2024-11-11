import os

struct Logger {
    static let logUI = OSLog(subsystem: "com.apriorit.NetworkExtension.app", category: "default")
    static let logNE = OSLog(subsystem: "com.apriorit.networkextension.sysext", category: "default")

    static func logUI(_ message: String, type: OSLogType = .default) {
        os_log("%{public}@", log: logUI, type: type, message)
    }
    
    static func logNE(_ message: String, type: OSLogType = .default) {
        os_log("%{public}@", log: logNE, type: type, message)
    }
}
