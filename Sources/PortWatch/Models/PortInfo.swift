import Foundation

struct PortInfo: Identifiable, Hashable {
    let id = UUID()
    let proto: String       // TCP or UDP
    let port: Int
    let pid: Int
    let processName: String
    let address: String     // 127.0.0.1, *, ::, etc.

    var commonLabel: String? {
        PortInfo.commonLabels[port]
    }

    var isSystemPort: Bool {
        port < 1024
    }

    // MARK: - Hashable (exclude id so deduplication works on content)

    func hash(into hasher: inout Hasher) {
        hasher.combine(proto)
        hasher.combine(port)
        hasher.combine(pid)
        hasher.combine(processName)
        hasher.combine(address)
    }

    static func == (lhs: PortInfo, rhs: PortInfo) -> Bool {
        lhs.proto == rhs.proto
            && lhs.port == rhs.port
            && lhs.pid == rhs.pid
            && lhs.processName == rhs.processName
            && lhs.address == rhs.address
    }

    // MARK: - Well-known port labels

    static let commonLabels: [Int: String] = [
        22:    "SSH",
        53:    "DNS",
        80:    "HTTP",
        443:   "HTTPS",
        3000:  "Dev Server",
        3306:  "MySQL",
        5432:  "PostgreSQL",
        5433:  "PostgreSQL Alt",
        6379:  "Redis",
        8080:  "HTTP Alt",
        8443:  "HTTPS Alt",
        8888:  "Jupyter",
        9090:  "Prometheus",
        27017: "MongoDB",
    ]
}
