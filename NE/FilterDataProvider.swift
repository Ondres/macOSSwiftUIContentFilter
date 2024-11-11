import Foundation
import NetworkExtension

class FilterDataProvider: NEFilterDataProvider {
    var filterRules: [FilterRule] = []
    var updateTimer: Timer?
    
    override func startFilter(completionHandler: @escaping (Error?) -> Void) {
        Logger.logNE("Start NE filter")
        loadFilterRule()
        completionHandler(nil)
        
        DispatchQueue.global(qos: .background).async {
            while true {
                Darwin.sleep(UInt32(5.0))
                self.loadFilterRule()
            }
        }
    }
    
    override func handleNewFlow(_ flow: NEFilterFlow) -> NEFilterNewFlowVerdict {
        if shouldBlock(flow: flow) {
            return .drop()
        }
        return .allow()
    }
    
    func shouldBlock(flow: NEFilterFlow) -> Bool {
        guard let socketFlow = flow as? NEFilterSocketFlow,
              let appBundleData = socketFlow.sourceAppAuditToken,
              let remoteEndpoint = socketFlow.remoteEndpoint as? NWHostEndpoint else { return false }
        let url = flow.url
        let host = flow.url?.host()
        let appBundle = String(data: appBundleData, encoding: .utf8)
        let ip = remoteEndpoint.hostname
        let port = remoteEndpoint.port
        let remoteHostname = socketFlow.remoteHostname
        
        return filterRules.contains(where: {
            $0.bundleIdentifier == appBundle ||
            $0.hostname == host ||
            $0.ip == ip ||
            $0.port == port
        })
    }
    
    override func stopFilter(with reason: NEProviderStopReason, completionHandler: @escaping () -> Void) {
        updateTimer?.invalidate()
        updateTimer = nil
        Logger.logNE("Stopping NE filter")
        completionHandler()
    }
    
    func loadFilterRule() {        
        guard let data = CFPreferencesCopyValue(Constants.filterRulesKey as CFString,
                                                Constants.appGroupBundleId as CFString,
                                                Constants.username as CFString,
                                                kCFPreferencesAnyHost as CFString) as? Data,
              let rules = try? JSONDecoder().decode([FilterRule].self, from: data) else { return }
        filterRules = rules
    }
}
