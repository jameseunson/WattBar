import SwiftUI

struct WattBarApp: App {
    @NSApplicationDelegateAdaptor(StatusItemController.self) private var controller

    var body: some Scene {
        Settings { EmptyView() }
    }
}

/// A native status button gives watts the system's menu bar foreground and
/// lets the battery image retain its own colors on any wallpaper.
@MainActor
final class StatusItemController: NSObject, NSApplicationDelegate, NSPopoverDelegate {
    private let monitor = PowerMonitor()
    private var item: NSStatusItem?
    private let popover = NSPopover()
    private var drawnMeter: BatteryMeterImage?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        self.item = item
        item.autosaveName = "Item-0"
        guard let button = item.button else { return }
        button.font = .monospacedDigitSystemFont(ofSize: NSFont.systemFontSize, weight: .regular)
        button.target = self
        button.action = #selector(togglePanel)
        popover.behavior = .transient
        popover.animates = false
        popover.delegate = self
        updateLabel()
    }

    private func updateLabel() {
        guard let button = item?.button else { return }
        withObservationTracking {
            let watts = monitor.menuBarText
            let percent = monitor.showsBatteryMeter ? monitor.batteryPercent : nil
            let compact = percent != nil && monitor.usesCompactView
            let batteryOnLeft = monitor.batteryOnLeft
            let meter = percent.map { level in
                let text = compact ? watts : (monitor.showsBatteryPercentage ? "\(level)%" : nil)
                return BatteryMeterImage(percent: level, text: text)
            }
            button.title = compact ? "" : watts
            if meter != drawnMeter {
                button.image = meter?.makeImage()
                drawnMeter = meter
            }
            button.imagePosition = compact ? .imageOnly : (batteryOnLeft ? .imageLeft : .imageRight)
            let label = percent.map {
                batteryOnLeft && !compact ? "battery \($0)%, \(watts)" : "\(watts), battery \($0)%"
            } ?? watts
            button.setAccessibilityLabel("WattBar, \(label)")
            button.toolTip = label
        } onChange: { [weak self] in
            Task { @MainActor in self?.updateLabel() }
        }
    }

    @objc private func togglePanel() {
        guard let button = item?.button else { return }
        if popover.isShown { popover.close(); return }
        let height = (button.window?.screen?.visibleFrame.height ?? 800) - 32
        let content = ScrollablePowerPanel(monitor: monitor, maximumHeight: height)
        popover.contentViewController = NSHostingController(rootView: content)
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
    }

    func popoverWillShow(_ notification: Notification) {
        monitor.isPanelVisible = true
    }

    func popoverDidClose(_ notification: Notification) {
        popover.contentViewController = nil
        monitor.isPanelVisible = false
    }
}

private struct ScrollablePowerPanel: View {
    let monitor: PowerMonitor
    let maximumHeight: CGFloat
    @State private var contentHeight: CGFloat?

    var body: some View {
        ScrollView {
            PowerPanelView(monitor: monitor)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { contentHeight = $0 }
        }
        .scrollBounceBehavior(.basedOnSize)
        .frame(width: 290, height: min(contentHeight ?? maximumHeight, maximumHeight))
    }
}
