import SwiftUI

struct PortRowView: View {
    let port: PortInfo
    let onKill: () -> Void

    @State private var isHovering = false

    var body: some View {
        HStack(spacing: 10) {
            // Port number — large & bold
            Text("\(port.port)")
                .font(.system(.title3, design: .monospaced, weight: .bold))
                .foregroundColor(port.commonLabel != nil ? .accentColor : .primary)
                .frame(width: 64, alignment: .trailing)

            // Protocol badge
            Text(port.proto)
                .font(.caption2.weight(.semibold))
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(port.proto == "TCP" ? Color.blue.opacity(0.15) : Color.orange.opacity(0.15))
                .foregroundColor(port.proto == "TCP" ? .blue : .orange)
                .clipShape(Capsule())

            // Process info
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text(port.processName)
                        .font(.system(.body, weight: .medium))
                        .lineLimit(1)
                    if let label = port.commonLabel {
                        Text(label)
                            .font(.caption2)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1)
                            .background(Color.green.opacity(0.15))
                            .foregroundColor(.green)
                            .clipShape(Capsule())
                    }
                }

                HStack(spacing: 8) {
                    Text("PID \(port.pid)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(port.address)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            // Kill button
            Button(action: onKill) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 16))
                    .foregroundColor(isHovering ? .red : .secondary)
            }
            .buttonStyle(.borderless)
            .help("Kill process \(port.pid)")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(isHovering ? Color(nsColor: .controlBackgroundColor) : .clear)
        .clipShape(RoundedRectangle(cornerRadius: 6))
        .onHover { hovering in
            isHovering = hovering
        }
    }
}
