import Foundation
import NetworkExtension

class ConfigurationManager {
    public let filterManager = NEFilterManager.shared()
    
    func setupConfig()  {
        filterManager.loadFromPreferences { error in
            if let error {
                Logger.logUI("Unable to load NEFilterManager from preference: \(error.localizedDescription)")
                return
            }
            let configuration = NEFilterProviderConfiguration()
            configuration.filterSockets = true
            configuration.filterPackets = false
            configuration.filterDataProviderBundleIdentifier = Constants.sysextBundleId
            if let appName = Bundle.main.infoDictionary?["CFBundleName"] as? String {
                self.filterManager.localizedDescription = appName
            }
            
            self.filterManager.providerConfiguration = configuration
            self.filterManager.isEnabled = true
            self.filterManager.saveToPreferences { error in
                if let error {
                    Logger.logUI("Unable to save filter provider to preferences: \(error.localizedDescription)")
                }
            }
        }
        Logger.logUI("Config setup finished successfully")
    }
    
    
    func removeConfig() {
        if filterManager.isEnabled {
            filterManager.loadFromPreferences { error in
                if let error {
                    Logger.logUI("Unable to load NEFilterManager from preference: \(error.localizedDescription)")
                    return
                }
                self.filterManager.isEnabled = false
                self.filterManager.saveToPreferences { error in
                    if let error {
                        Logger.logUI("Unable to save filter provider to preferences: \(error.localizedDescription) \(error)")
                    }
                }
            }
            Logger.logUI("Config removing finished successfully")
        }
    }
}
