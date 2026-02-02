import SwiftUI

struct SettingsView: View {
    @ObservedObject var monitor: PortMonitor

    var body: some View {
        Form {
            Section("Refresh") {
                HStack {
                    Text("Interval: \(Int(monitor.refreshInterval))s")
                        .monospacedDigit()
                    Slider(value: $monitor.refreshInterval, in: 1...30, step: 1) {
                        Text("Refresh Interval")
                    }
                    .onChange(of: monitor.refreshInterval) { _ in
                        monitor.restartTimer()
                    }
                }
            }

            Section("Filters") {
                Toggle("Show UDP ports", isOn: $monitor.showUDP)
                Toggle("Show system ports (< 1024)", isOn: $monitor.showSystemPorts)
            }

            Section("About") {
                LabeledContent("Version", value: "1.0.0")
                LabeledContent("Author", value: "isIbra")
                Link("GitHub", destination: URL(string: "https://github.com/isIbra/PortWatch")!)
            }
        }
        .formStyle(.grouped)
        .frame(width: 360, height: 280)
        .navigationTitle("PortWatch Settings")
    }
}
