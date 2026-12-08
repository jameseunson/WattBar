# Battery menu

Let one menu bar item answer “how much power now, how much charge is left, and what is using it?” Keep the existing compact watt label, followed immediately by an optional fixed-width, color-filled battery. Show the percentage inside it when enabled. Without an internal battery, show just the watts.

Immediately below the graph, list the apps identified by macOS. Keep the estimated per-app watts in their existing section. Show the current power source's energy mode, read-only. Distinguish unavailable data from a successful empty report.

## Approaches

Use the same recent systemstats report as Control Center. Inferring significant energy from WattBar's CPU-based estimates would produce a different list; collecting additional background samples would also cost power. Read Apple's current mode and charge rather than inferring either from watts.
