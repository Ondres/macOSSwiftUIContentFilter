import SwiftUI
import NetworkExtension

struct ContentView: View {
    @State private var filterRules: [FilterRule] = []
    let systemExtensionManager = SystemExtensionManager()
    @State private var buttonText = "Start filter"
    @State private var buttonColor: Color = .green
    @State private var isAttencionMessageShown = false
    
    var body: some View {
        HStack {
            VStack {
                List {
                    ForEach(filterRules.indices, id: \.self) { index in
                        HStack {
                            TextField("BundleID", text: $filterRules[index].bundleIdentifier)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .frame(width: 300)
                            
                            TextField("Hostname", text: $filterRules[index].hostname)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .frame(width: 150)
                            
                            TextField("IP", text: $filterRules[index].ip)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .frame(width: 150)
                            
                            TextField("Port", text: $filterRules[index].port)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .frame(width: 50)
                            
                            Spacer()
                            
                            Button(action: {
                                removeWidget(at: index)
                            }) {
                                Image(systemName: "xmark")
                                    .foregroundColor(.black)
                            }
                        }
                    }
                }
                .scrollContentBackground(.hidden)
                .background(Color(red: 1/255, green: 70/255, blue: 60/255))
                .cornerRadius(5)
            }
            
            VStack {
                Button(action: {
                    filterRules.append(FilterRule())
                    print("Add pressed")
                }) {
                    Text("Add rule")
                        .cornerRadius(0)
                        .padding(0)
                        .frame(width: 100)
                        .frame(height: 30)
                        .foregroundColor(.black)
                }
                .background(Color.yellow)
                .cornerRadius(10)
                
                Button(action: {
                    if buttonText == "Start filter" {
                        buttonText = "Stop"
                        buttonColor = .red
                        startFilter()
                        isAttencionMessageShown = false
                    } else {
                        buttonText = "Start filter"
                        buttonColor = .green
                        stopFilter()
                    }
                }) {
                    Text(buttonText)
                        .padding()
                        .frame(width: 100)
                        .frame(height: 30)
                        .cornerRadius(20)
                        .foregroundColor(.black)
                }
                .background(buttonColor)
                .cornerRadius(10)
                
                Button(action: {
                    updateRules(newRules: filterRules)
                    isAttencionMessageShown = true
                    print("Update Rules")
                }) {
                    Text("Update")
                        .padding()
                        .frame(width: 100)
                        .frame(height: 30)
                        .cornerRadius(20)
                        .foregroundColor(.black)
                }
                .background(Color.blue)
                .cornerRadius(10)
                
                Text(isAttencionMessageShown ? "Restart extension to allow new rules" : "")
                    .frame(width: 130)
                    .frame(height: 130)
                    .cornerRadius(20)
                    .foregroundColor(.red)
            }
        }
        .padding()
        .background(Color(red: 10/255, green: 79/255, blue: 79/255))
    }
    
    private func removeWidget(at index: Int) {
        filterRules.remove(at: index)
    }

    func startFilter() {
        systemExtensionManager.requestExtensionActivation(withRules: filterRules)
    }

    func stopFilter() {
        systemExtensionManager.requestExtensionDeactivation()
    }
    
    func updateRules(newRules: [FilterRule]) {
        systemExtensionManager.updateDefaults(with: newRules)
    }
}
