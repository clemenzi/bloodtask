<div align="center">

# BloodTask

**A lightweight, native process manager for macOS.**

Built with [Blood](https://github.com/anomalyco/blood) and its official GPU-rendered UI toolkit.

[Features](#features) · [Build from source](#build-from-source) · [Process actions](#process-actions) · [Development](#development)

<img src="assets/processes.png" alt="BloodTask showing an expanded application group and a memory-sorted process list" width="820">

<sub>Process view · demonstration data</sub>

</div>

## Features

- **Live process list** — automatically updates every three seconds, sorted by resident memory by default.
- **Application groups** — processes belonging to the same application bundle share a native icon and a row showing their combined CPU and memory usage. Expand a group to inspect its individual processes.
- **Search and sorting** — find processes by name, executable path, PID, or owner, filter to your own processes, and sort by any displayed column.
- **Process actions** — send signals to a single process or an entire application group with an explicit confirmation.
- **Performance** — three minutes of CPU and physical memory history, with load averages, thread counts, and cumulative network and disk I/O.
- **Native UI** — uses Blood's stock theme, controls, and macOS application icons.

<p align="center">
  <img src="assets/performance.png" alt="BloodTask performance view with CPU and memory area charts" width="820">
  <br>
  <sub>Performance view · demonstration data</sub>
</p>

## Build from source

**Requirements** — Apple Silicon Mac running macOS 15 or later, Xcode Command Line Tools 16.3 or later, and [Blood 0.0.28](https://github.com/anomalyco/blood/releases/tag/v0.0.28). The Blood toolchain version and package revisions are pinned in the manifest and lockfile.

```sh
git clone https://github.com/clemenzi/bloodtask.git
cd bloodtask

blood pkg fetch
./scripts/build.sh
open build/BloodTask.app
```

The build script compiles the release executable and packages it as a Finder-launchable application in the `build/` directory. You can also launch directly from the source checkout with `blood run`.

## Process actions

Click the **⋯** button beside a process or an application group, select an action, and confirm.

| Action | Signal | Effect |
| --- | --- | --- |
| Quit | `SIGTERM` | Request orderly termination |
| Force kill | `SIGKILL` | Terminate immediately |
| Interrupt | `SIGINT` | Send an interrupt, like Ctrl-C |
| Hang up | `SIGHUP` | Request a hangup, which may cause a reload or exit |
| Suspend | `SIGSTOP` | Stop execution while retaining memory |
| Resume | `SIGCONT` | Continue execution of a suspended process |

Actions are available for processes owned by the current user. Before sending a signal, BloodTask checks process identities against a fresh snapshot and scopes group actions to the exact application bundle. Processes belonging to other users are excluded.

## Development

```text
src/
├── main.blood             # Desktop entry point and window loop
├── app.blood              # State, messages, refresh and signal dispatch
├── app_tests.blood
├── system/
│   ├── processes.blood    # Process snapshots, search, sorting and grouping
│   ├── metrics.blood      # System statistics and formatting
│   ├── signals.blood      # Process actions and identity resolution
│   └── *_tests.blood
└── ui/
    ├── view.blood         # Root view and confirmation dialog
    ├── process_table.blood
    ├── performance.blood
    └── components.blood
assets/                    # App metadata and README screenshots
scripts/build.sh           # Release build and app packaging
package.blood              # Package manifest and toolchain pin
package.lock               # Locked dependencies
```

Run the verification suite from the repository root.

```sh
blood test
blood check
blood lint
./scripts/build.sh
```

BloodTask collects live data through Blood's typed `std.sys.Process` service and the built-in macOS `ps` and `top` utilities. Process actions use argument vectors and process identity checks before invoking `kill`.

Per-process CPU usage can exceed 100% on multicore systems. Application memory is the sum of resident memory reported for individual processes, so shared pages may be counted more than once. Network and disk counters are cumulative since boot.
