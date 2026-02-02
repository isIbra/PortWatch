# 🔌 PortWatch

> macOS menu bar app that shows listening ports, what processes are using them, and lets you kill them with one click.

![macOS 13+](https://img.shields.io/badge/macOS-13%2B-blue?logo=apple)
![Swift 5.9](https://img.shields.io/badge/Swift-5.9-orange?logo=swift)
![License MIT](https://img.shields.io/badge/license-MIT-green)

<!-- ![Screenshot](screenshot.png) -->

## Features

- **Menu bar icon** — shows number of listening ports (e.g. 🔌 12)
- **Port list** — see every listening port with process name, PID, protocol, and address
- **Search & filter** — instantly find ports by name, number, or PID
- **One-click kill** — terminate any process with confirmation (escalates to admin if needed)
- **Auto-refresh** — configurable interval (1–30 seconds, default 5)
- **Sorting** — by port number, process name, or PID
- **Common port labels** — HTTP, HTTPS, PostgreSQL, Redis, MongoDB, MySQL, SSH, DNS, and more
- **Protocol badges** — TCP and UDP clearly distinguished
- **Lightweight** — menu bar only, no dock icon

## Install

### Download

Grab the latest `.zip` from [Releases](https://github.com/isIbra/PortWatch/releases), unzip, and drag `PortWatch.app` to Applications.

### Build from source

```bash
git clone https://github.com/isIbra/PortWatch.git
cd PortWatch
swift build -c release

# Run directly
.build/release/PortWatch
```

## Requirements

- macOS 13 (Ventura) or later
- Swift 5.9+ (for building from source)

## How It Works

PortWatch periodically runs `lsof` to discover listening TCP and UDP ports, parses the output into structured data, and displays it in a native SwiftUI popover attached to the menu bar. Killing a process sends `SIGTERM` first; if that fails (e.g., system process), it prompts for admin privileges via `osascript`.

## Project Structure

```
Sources/PortWatch/
├── PortWatchApp.swift        # App entry point with MenuBarExtra
├── Models/
│   └── PortInfo.swift        # Port data model
├── ViewModels/
│   └── PortMonitor.swift     # lsof runner, parser, state manager
├── Views/
│   ├── PortListView.swift    # Main popover view
│   ├── PortRowView.swift     # Individual port row
│   └── SettingsView.swift    # Preferences window
└── Utilities/
    └── ShellCommand.swift    # Shell command wrapper
```

## License

[MIT](LICENSE)
