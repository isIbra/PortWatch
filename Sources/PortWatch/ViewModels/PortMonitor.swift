import Combine
import Foundation
import SwiftUI

enum SortOrder: String, CaseIterable, Identifiable {
    case port = "Port"
    case processName = "Name"
    case pid = "PID"
    var id: String { rawValue }
}

final class PortMonitor: ObservableObject {

    // MARK: - Published state

    @Published var ports: [PortInfo] = []
    @Published var searchText: String = ""
    @Published var sortOrder: SortOrder = .port

    @AppStorage("refreshInterval") var refreshInterval: Double = 5
    @AppStorage("showUDP")        var showUDP: Bool = true
    @AppStorage("showSystemPorts") var showSystemPorts: Bool = true

    @Published private(set) var lastRefresh: Date = .now

    // MARK: - Private

    private var timer: AnyCancellable?

    // MARK: - Init

    init() {
        startTimer()
        refresh()
    }

    // MARK: - Timer

    func startTimer() {
        timer?.cancel()
        timer = Timer.publish(every: refreshInterval, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.refresh() }
    }

    func restartTimer() {
        startTimer()
    }

    // MARK: - Refresh

    func refresh() {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let tcpOutput = ShellCommand.run("lsof -iTCP -sTCP:LISTEN -P -n 2>/dev/null")
            let udpOutput = ShellCommand.run("lsof -iUDP -P -n 2>/dev/null")

            let tcpPorts = Self.parse(output: tcpOutput, proto: "TCP")
            let udpPorts = Self.parse(output: udpOutput, proto: "UDP")

            let all = tcpPorts + udpPorts

            DispatchQueue.main.async {
                self?.ports = all
                self?.lastRefresh = .now
            }
        }
    }

    // MARK: - Parsing

    /// Parse `lsof` output into `[PortInfo]`.
    ///
    /// Typical line:
    /// ```
    /// node    12345 user   5u  IPv4 0x1234  0t0  TCP *:3000 (LISTEN)
    /// ```
    private static func parse(output: String, proto: String) -> [PortInfo] {
        let lines = output.components(separatedBy: "\n").dropFirst() // skip header
        var results: [PortInfo] = []

        for line in lines {
            let cols = line.split(whereSeparator: { $0.isWhitespace })
                          .map(String.init)
            guard cols.count >= 9 else { continue }

            let processName = cols[0]
            guard let pid = Int(cols[1]) else { continue }

            // The name field (col 8) looks like  *:3000  or  127.0.0.1:8080  or [::1]:443
            let nameField = cols[8]
            let (address, portNum) = Self.parseAddress(nameField)
            guard let port = portNum else { continue }

            let info = PortInfo(
                proto: proto,
                port: port,
                pid: pid,
                processName: processName,
                address: address
            )
            results.append(info)
        }

        // Deduplicate (same pid+port+proto can appear multiple times)
        return Array(Set(results))
    }

    /// Split something like `*:3000` or `127.0.0.1:8080` or `[::1]:443` into (address, port).
    private static func parseAddress(_ raw: String) -> (String, Int?) {
        // IPv6 bracket notation: [::1]:443
        if raw.hasPrefix("[") {
            guard let closeBracket = raw.firstIndex(of: "]") else {
                return (raw, nil)
            }
            let addr = String(raw[raw.index(after: raw.startIndex)...raw.index(before: closeBracket)])
            let afterBracket = raw[raw.index(after: closeBracket)...]
            if afterBracket.hasPrefix(":"), let port = Int(afterBracket.dropFirst()) {
                return (addr, port)
            }
            return (addr, nil)
        }

        // Regular  addr:port
        guard let lastColon = raw.lastIndex(of: ":") else { return (raw, nil) }
        let addr = String(raw[raw.startIndex..<lastColon])
        let portStr = String(raw[raw.index(after: lastColon)...])
        return (addr, Int(portStr))
    }

    // MARK: - Filtered & sorted ports

    var filteredPorts: [PortInfo] {
        var list = ports

        if !showUDP {
            list = list.filter { $0.proto == "TCP" }
        }
        if !showSystemPorts {
            list = list.filter { !$0.isSystemPort }
        }

        if !searchText.isEmpty {
            let q = searchText.lowercased()
            list = list.filter {
                $0.processName.lowercased().contains(q)
                    || String($0.port).contains(q)
                    || String($0.pid).contains(q)
                    || ($0.commonLabel?.lowercased().contains(q) ?? false)
            }
        }

        switch sortOrder {
        case .port:
            list.sort { $0.port < $1.port }
        case .processName:
            list.sort { $0.processName.lowercased() < $1.processName.lowercased() }
        case .pid:
            list.sort { $0.pid < $1.pid }
        }

        return list
    }

    // MARK: - Kill process

    func killProcess(pid: Int) {
        // Try SIGTERM first
        let result = ShellCommand.run("kill \(pid) 2>&1; echo $?")
        let exitCode = result.components(separatedBy: "\n").last ?? "1"

        if exitCode.trimmingCharacters(in: .whitespaces) != "0" {
            // Needs escalation — try with admin privileges
            _ = ShellCommand.runWithEscalation("kill -9 \(pid)")
        }

        // Give the OS a moment, then refresh
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.refresh()
        }
    }
}
