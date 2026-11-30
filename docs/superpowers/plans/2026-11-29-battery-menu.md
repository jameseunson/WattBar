# Battery Menu Implementation Plan

> **For agentic workers:** Use executing-plans. Steps use checkboxes for tracking.

**Goal:** Show compact charge, the native significant-energy list, and the current Energy Mode.

**Architecture:** Read internal battery capacity with IOPowerSources. Read the native app report and active mode off the UI thread when the panel opens. Use a native status button for trailing full-color artwork and keep the SwiftUI panel.

**Tech Stack:** Swift 6, AppKit, SwiftUI, IOKit, libsystemstats.

**Spec:** `docs/superpowers/specs/2026-11-29-battery-menu-design.md`

## Global Constraints

macOS 15+, no sudo, no new dependency, no changes to system power settings.

## Review Focus

Missing internal battery; unreadable or malformed report; empty report; helper names mapped to the responsible app; unsupported or unknown power mode.

### Task 1: Native battery menu

- [x] In `BatteryMenuTests.swift`, test invalid capacities, source report decoding and app identity, empty versus unavailable, and automatic/low/high/unknown modes. Run `swift test --filter BatteryMenuTests` and confirm failure before implementing in `WattBarCore/BatteryMenu.swift`.
- [x] Add `WattBar/SystemBatteryMenu.swift` for IOPS, optional systemstats lookup, current mode and app names. Use the same read path in `--probe` and the panel.
- [x] Connect the capacity to `SensorSampler` snapshots and add a compact status button with two persisted display options. Show the significant list before Components and the mode alongside it; cap the panel to the screen.
- [x] Verify the focused tests, release build, live probe against `pmset`, menu artwork, and panel. Update README, commit and push the existing compact-menu branch.
