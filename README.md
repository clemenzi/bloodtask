<div align="center">

# BloodTask

**A lightweight, native process manager for macOS.**

Built with [Blood](https://github.com/anomalyco/blood) and its GPU-rendered UI toolkit.

[Download](#install) · [Features](#features) · [System Metrics](#system-metrics) · [Process Actions](#process-actions) · [Build from Source](#build-from-source) · [Development](#development)

<br>

<img src="assets/processes.png" alt="BloodTask process list showing an expanded Safari application group with native icons and ownership badges" width="820">

<sub>Processes view · demonstration data</sub>

</div>

<br>

## Install

Download the latest build from the **[GitHub Releases](https://github.com/clemenzi/bloodtask/releases)** page.

- **Platform:** Apple Silicon Mac running macOS 15 or later.
- **Launch:** Move `BloodTask.app` to `/Applications` and open it.

> If macOS blocks the first launch because the build is not notarized, right-click `BloodTask.app` and choose **Open**, or allow it under **System Settings → Privacy & Security**.

Prefer to compile it yourself? Jump to [Build from Source](#build-from-source).

## Features

- **Live process list** — refreshes every 3 seconds with CPU and RAM totals in the footer. Pause or resume polling anytime from System Metrics.
- **Application groups** — processes belonging to the same `.app` bundle share a native icon, process count, and combined CPU and memory usage. Click a group to expand its helpers.
- **Ownership badges** — processes and application groups owned by your user are marked with a `You` badge so you can spot what you can manage at a glance.
- **Search and sorting** — filter by name, executable path, PID, or owner, and click any column header (`Process`, `Memory`, `CPU`, `PID`) to toggle sort direction.
- **Safe process actions** — a two-step modal lets you pick a signal and confirm before anything is sent, scoped to processes you own.
- **System Metrics dashboard** — real-time KPI cards, CPU and memory charts, network and disk I/O rates, kernel details, and top CPU processes.
- **Native macOS UI** — GPU-rendered dark interface using Blood's stock controls, SF Symbols, tabular numerals, and native application icons.

## System Metrics

Click the chart icon in the top-right corner of the process list to open **System Metrics**. Use the **Live updates** switch in the header to pause or resume sampling across the app (up to 60 samples · 3 minutes of rolling history).

<p align="center">
  <img src="assets/performance.png" alt="BloodTask System Metrics dashboard with KPI cards, CPU and memory charts, network and disk I/O graphs, system details, and top CPU processes" width="820">
  <br>
  <sub>System Metrics view · demonstration data</sub>
</p>

| Card | What it shows |
| --- | --- |
| **Overview KPIs** | Live CPU usage (user / system split), physical memory usage, 1-minute load average (with 5m / 15m), and total / running processes with thread count |
| **CPU Usage** | Dual-series User and System area chart with rolling average and peak |
| **Memory Usage** | Physical memory history plus a breakdown bar for **App**, **Wired**, **Compressed**, and **Free** memory |
| **Network & Disk I/O** | Live transfer rates scaled to the window peak, alongside cumulative bytes and packet / operation counts |
| **System Details** | 1m / 5m / 15m load averages, running vs. sleeping counts, kernel threads, wired / compressed memory, and VM swap events |
| **Top CPU Processes** | The 5 highest-CPU processes with live CPU percentage and resident memory |

## Process Actions

Click **⋯** beside a process or an application group to open the action menu, choose a signal, and confirm on the next step. Press `Esc` or click outside the menu to cancel.

<p align="center">
  <img src="assets/actions.png" alt="BloodTask process actions modal menu for all owned processes of Safari" width="760">
  <br>
  <sub>Process actions menu · demonstration data</sub>
</p>

| Action | Signal | Effect |
| --- | --- | --- |
| **Quit** | `SIGTERM` | Request orderly termination |
| **Force kill** | `SIGKILL` | Terminate immediately (unsaved data may be lost) |
| **Suspend** | `SIGSTOP` | Pause execution while keeping memory intact |
| **Resume** | `SIGCONT` | Continue execution of a suspended process |
| **Interrupt** | `SIGINT` | Send an interrupt signal (like Ctrl-C) |
| **Hang up** | `SIGHUP` | Request a hangup, which may reload or exit the process |

Actions are only enabled for processes owned by the current user (excluding PID 1 and system accounts). Before sending a signal, BloodTask re-checks process identities (`pid`, start time, and executable path) against a fresh snapshot and scopes group actions strictly to the exact `.app` bundle.

## Build from Source

**Requirements**

- Apple Silicon Mac running macOS 15 or later
- Xcode Command Line Tools 16.3 or later
- [Blood 0.0.28](https://github.com/anomalyco/blood/releases/tag/v0.0.28) (toolchain version and dependencies are pinned in `package.blood` and `package.lock`)

```sh
git clone https://github.com/clemenzi/bloodtask.git
cd bloodtask

blood pkg fetch
./scripts/build.sh
open build/BloodTask.app
```

`./scripts/build.sh` compiles the release binary and packages a Finder-launchable `build/BloodTask.app`. To launch directly from the source checkout instead, run `blood run`.

## Development

```text
src/
├── main.blood             # Desktop entry point and window loop
├── app.blood              # State, messages, refresh loop, and signal dispatch
├── app_tests.blood
├── system/
│   ├── processes.blood    # Process snapshots, search, sorting, and grouping
│   ├── metrics.blood      # System metrics parsing, rates, and formatting
│   ├── signals.blood      # Process actions and identity verification
│   └── *_tests.blood
└── ui/
    ├── view.blood         # Root layout and two-step process actions modal
    ├── process_table.blood
    ├── performance.blood  # KPI strip, charts, I/O cards, and details
    └── components.blood
assets/                    # App metadata and README screenshots
scripts/build.sh           # Release build and .app bundle packaging
package.blood              # Package manifest and toolchain pin
package.lock               # Locked dependencies
```

Run the checks from the repository root:

```sh
blood test
blood check
blood lint
./scripts/build.sh
```

<details>
<summary><strong>How it works & measurement notes</strong></summary>

- Live process and system metrics are collected via Blood's typed `std.sys.Process` service using macOS's built-in `/bin/ps` and `/usr/bin/top` utilities.
- Process signals are sent via `/bin/kill` using argument vectors after identity verification against a fresh snapshot.
- Per-process CPU usage can exceed `100%` on multicore systems.
- Application group memory sums the resident memory (RSS) reported for each process, so shared pages may be counted more than once.
- Network and disk byte/packet/operation totals are cumulative since boot; live rates are derived from the delta between samples.

</details>
