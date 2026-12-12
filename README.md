<div align="center">

# Taskr

**A native macOS task manager that works like the Windows Task Manager.**

Processes, performance graphs, startup apps, services and more, in a SwiftUI app that looks at home on a Mac.

[![CI](https://github.com/arungovindm2001/Taskr/actions/workflows/ci.yml/badge.svg)](https://github.com/arungovindm2001/Taskr/actions/workflows/ci.yml)
![macOS 14+](https://img.shields.io/badge/macOS-14%2B-blue)
![Swift](https://img.shields.io/badge/Swift-SwiftUI-orange)
![Dependencies](https://img.shields.io/badge/dependencies-none-brightgreen)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/processes-dark.png">
  <img alt="Taskr Processes page" src="docs/screenshots/processes-light.png" width="860">
</picture>

</div>

## Why Taskr

Activity Monitor is powerful, but its layout is nothing like the Windows Task Manager many people know. Taskr brings that familiar structure to macOS: one app for "what is using my Mac?", with the same tabs, the same heat-coloured columns and a native look in light and dark mode.

It is pure Swift and SwiftUI. No web view, no third-party packages.

## Features

- **Processes**: apps grouped with their helper processes, with live CPU, memory, disk, network, GPU and energy use. End a task, turn on Efficiency mode, sample a process or reveal it in Finder.
- **Performance**: live graphs for CPU, memory, each disk, network and GPU, with the details Task Manager shows beside them.
- **App history**: cumulative CPU time, network, disk writes and energy per app.
- **Startup apps**: login items and launch agents, with an estimated impact and a switch to disable them.
- **Users**: usage per account, with its apps listed underneath.
- **Details**: every process in one flat table with PID, status, owner and architecture.
- **Services**: launchd jobs, with Start, Stop and Restart.
- **Settings**: start page, theme, refresh speed, menu bar item and more.

## Screenshots

<table>
  <tr>
    <td width="50%"><b>Performance</b><br><picture><source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/performance-dark.png"><img alt="Performance page" src="docs/screenshots/performance-light.png"></picture></td>
    <td width="50%"><b>App history</b><br><picture><source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/app-history-dark.png"><img alt="App history page" src="docs/screenshots/app-history-light.png"></picture></td>
  </tr>
  <tr>
    <td><b>Startup apps</b><br><picture><source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/startup-dark.png"><img alt="Startup apps page" src="docs/screenshots/startup-light.png"></picture></td>
    <td><b>Users</b><br><picture><source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/users-dark.png"><img alt="Users page" src="docs/screenshots/users-light.png"></picture></td>
  </tr>
  <tr>
    <td><b>Details</b><br><picture><source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/details-dark.png"><img alt="Details page" src="docs/screenshots/details-light.png"></picture></td>
    <td><b>Services</b><br><picture><source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/services-dark.png"><img alt="Services page" src="docs/screenshots/services-light.png"></picture></td>
  </tr>
</table>

## Install

1. Download `Taskr-<version>.dmg` from the [latest release](../../releases/latest) and drag **Taskr** into **Applications**.
2. The first time, macOS will say it can't verify the app, because Taskr isn't signed with a paid Apple Developer ID. To open it anyway:
   - Try to open Taskr, then go to **System Settings → Privacy & Security**, scroll down and click **Open Anyway**, or
   - run `xattr -dr com.apple.quarantine /Applications/Taskr.app` in Terminal.

You only need to do this once. Prefer to check the code first? Build it yourself below.

## Build from source

You need macOS 14 or later and Xcode 26 or later.

1. Clone the repo and open `Taskr.xcodeproj`.
2. Select the **Taskr** scheme and **My Mac**.
3. Under **Signing & Capabilities**, pick your own Team (a free Personal Team works).
4. Press **Run** (⌘R).

Taskr runs without the App Sandbox, because a sandboxed app can't read other processes' statistics. The project already has it turned off.

## How it works

Taskr reads the same sources macOS exposes to every app: `libproc` for per-process CPU, memory and disk, `nettop` for per-process network, IOKit and `host_statistics` for the hardware graphs, and `launchctl` for startup items and services. The sampling code lives in a small local Swift package, [`TaskrCore`](Packages/TaskrCore), so a fresh clone builds with no extra setup.

The [technical notes](docs/ARCHITECTURE.md) cover the project layout, data sources and design decisions.

## Limitations

- No CPU clock speed or temperature on Apple silicon (macOS doesn't expose them to apps).
- macOS only lets an unprivileged app see its own user's processes, so the Users page shows one account.
- App history only counts while Taskr is running.
- Startup impact is an estimate from observed CPU use, not a boot-time measurement.

## Roadmap

- Memory composition bar on the Memory graph

## License

[MIT](LICENSE)
