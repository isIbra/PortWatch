import SwiftUI

struct PortListView: View {
    @ObservedObject var monitor: PortMonitor
    @Binding var showSettings: Bool

    @State private var killTarget: PortInfo?
    @State private var showKillConfirm = false

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            searchBar
            portList
            Divider()
            footer
        }
        .alert("Kill Process?", isPresented: $showKillConfirm, presenting: killTarget) { port in
            Button("Cancel", role: .cancel) {}
            Button("Kill", role: .destructive) {
                monitor.killProcess(pid: port.pid)
            }
        } message: { port in
            Text("Terminate \"\(port.processName)\" (PID \(port.pid)) on port \(port.port)?")
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("🔌 PortWatch")
                .font(.headline)

            Spacer()

            Picker("Sort", selection: $monitor.sortOrder) {
                ForEach(SortOrder.allCases) { order in
                    Text(order.rawValue).tag(order)
                }
            }
            .pickerStyle(.segmented)
            .frame(width: 160)

            Button {
                NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
            } label: {
                Image(systemName: "gear")
            }
            .buttonStyle(.borderless)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    // MARK: - Search

    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            TextField("Filter by name, port, or PID…", text: $monitor.searchText)
                .textFieldStyle(.plain)
            if !monitor.searchText.isEmpty {
                Button {
                    monitor.searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.borderless)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Color(nsColor: .controlBackgroundColor))
    }

    // MARK: - Port list

    private var portList: some View {
        Group {
            if monitor.filteredPorts.isEmpty {
                VStack(spacing: 8) {
                    Spacer()
                    Image(systemName: "network.slash")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    Text(monitor.searchText.isEmpty ? "No listening ports" : "No matches")
                        .foregroundColor(.secondary)
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 2) {
                        ForEach(monitor.filteredPorts) { port in
                            PortRowView(port: port) {
                                killTarget = port
                                showKillConfirm = true
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }

    // MARK: - Footer

    private var footer: some View {
        HStack {
            Text("\(monitor.filteredPorts.count) port\(monitor.filteredPorts.count == 1 ? "" : "s")")
                .font(.caption)
                .foregroundColor(.secondary)

            Spacer()

            Text("Updated \(monitor.lastRefresh, style: .time)")
                .font(.caption)
                .foregroundColor(.secondary)

            Button {
                monitor.refresh()
            } label: {
                Image(systemName: "arrow.clockwise")
                    .font(.caption)
            }
            .buttonStyle(.borderless)
            .help("Refresh now")

            Button {
                NSApp.terminate(nil)
            } label: {
                Image(systemName: "power")
                    .font(.caption)
            }
            .buttonStyle(.borderless)
            .help("Quit PortWatch")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
    }
}
