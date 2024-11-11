import Foundation
import SystemExtensions

class SystemExtensionManager: NSObject, OSSystemExtensionRequestDelegate {
    let configManager = ConfigurationManager()

    func requestExtensionActivation(withRules rules: [FilterRule]) {
        Logger.logUI("Requesting extension activation with rules: \(rules)")
        updateDefaults(with: rules)
        let systemExtensionRequest = OSSystemExtensionRequest.activationRequest(forExtensionWithIdentifier: Constants.sysextBundleId, queue: .main)
        systemExtensionRequest.delegate = self
        OSSystemExtensionManager.shared.submitRequest(systemExtensionRequest)
    }
    
    func requestExtensionActivation() {
        Logger.logUI("requestExtensionActivation")
        let systemExtensionRequest = OSSystemExtensionRequest.activationRequest(forExtensionWithIdentifier: Constants.sysextBundleId, queue: .main)
        systemExtensionRequest.delegate = self
        OSSystemExtensionManager.shared.submitRequest(systemExtensionRequest)
    }
    
    func request(_ request: OSSystemExtensionRequest, actionForReplacingExtension existing: OSSystemExtensionProperties, withExtension ext: OSSystemExtensionProperties) -> OSSystemExtensionRequest.ReplacementAction {
        Logger.logUI("Attempting to replace existing extension: \(existing.bundleIdentifier) with new extension: \(ext.bundleIdentifier)")
        
        if ext.bundleVersion.compare(existing.bundleVersion, options: .numeric) == .orderedDescending {
            Logger.logUI("Replacing extension with new version.")
            return .replace
        } else {
            Logger.logUI("Keeping existing extension, cancelling replacement.")
            return .cancel
        }
    }
    
    func requestExtensionDeactivation() {
        Logger.logUI("requestExtensionDeactivation")
        configManager.removeConfig()
        let deactivationRequest = OSSystemExtensionRequest.deactivationRequest(forExtensionWithIdentifier: Constants.sysextBundleId, queue: .main)
        deactivationRequest.delegate = self
        OSSystemExtensionManager.shared.submitRequest(deactivationRequest)
    }

    func request(_ request: OSSystemExtensionRequest, didFinishWithResult result: OSSystemExtensionRequest.Result) {
        Logger.logUI("System extension request finished with result: \(result.rawValue)")
        guard result == .completed else {
            Logger.logUI("Unexpected error occurred on system extension activation request")
            return
        }
        if request.className == Constants.activationRequestClassName {
            configManager.setupConfig()
        }
    }

    func request(_ request: OSSystemExtensionRequest, didFailWithError error: Error) {
        Logger.logUI("System extension \(request.description) \(request.identifier) request failed with error: \(error.localizedDescription)")
    }

    func requestNeedsUserApproval(_ request: OSSystemExtensionRequest) {
        Logger.logUI("System extension \(request.description) \(request.identifier) needs user approval")
    }
    
    func updateDefaults(with rules: [FilterRule]) {
        let customDefaults = UserDefaults(suiteName: Constants.appGroupBundleId)
        
        customDefaults?.removeObject(forKey: Constants.filterRulesKey)
        
        if let encodedRules = try? JSONEncoder().encode(rules) {
            customDefaults?.set(encodedRules, forKey: Constants.filterRulesKey)
        }

        CFPreferencesAppSynchronize(Constants.appGroupBundleId as CFString)
    }
}
