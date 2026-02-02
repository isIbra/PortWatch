import SwiftUI

@main
struct PortWatchApp: App {
    @StateObject private var monitor = PortMonitor()
    @State private var showSettings = false

    var body: some Scene {
        MenuBarExtra {
            PortListView(monitor: monitor, showSettings: $showSettings)
                .frame(width: 420, height: 520)
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "network")
                Text("\(monitor.ports.count)")
            }
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView(monitor: monitor)
        }
    }
}
