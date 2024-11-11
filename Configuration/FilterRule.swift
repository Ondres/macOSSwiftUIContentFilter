import Foundation

struct FilterRule: Codable {
    var bundleIdentifier: String
    var hostname: String
    var ip: String
    var port: String
    
    init(bundleIdentifier: String = "", hostname: String = "", ip: String = "", port: String = "") {
        self.bundleIdentifier = bundleIdentifier
        self.hostname = hostname
        self.ip = ip
        self.port = port
    }
}
