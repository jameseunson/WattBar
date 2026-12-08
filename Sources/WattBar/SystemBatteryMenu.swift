import AppKit
import IOKit.ps
import WattBarCore

/// The same tri-state setting pmset prints as "powermode". Passing nil for
/// the source asks IOKit to select the currently active power profile.
@_silgen_name("IOPMCopyPMSetting")
private func copyPMSetting(
    _ key: CFString, _ source: CFString?, _ result: UnsafeMutablePointer<Unmanaged<CFTypeRef>?>
) -> IOReturn

enum SystemBatteryMenu {
    static func chargePercent() -> Int? {
        guard let info = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let sources = IOPSCopyPowerSourcesList(info)?.takeRetainedValue() as? [CFTypeRef]
        else { return nil }
        for source in sources {
            guard let values = IOPSGetPowerSourceDescription(info, source)?.takeUnretainedValue() as? [String: Any],
                  values[kIOPSTypeKey] as? String == kIOPSInternalBatteryType,
                  values[kIOPSIsPresentKey] as? Bool != false,
                  let current = values[kIOPSCurrentCapacityKey] as? Int,
                  let maximum = values[kIOPSMaxCapacityKey] as? Int
            else { continue }
            return BatteryMenu.percent(current: current, maximum: maximum)
        }
        return nil
    }

    static func energyMode() -> EnergyMode? {
        if ProcessInfo.processInfo.isLowPowerModeEnabled { return .low }
        var value: Unmanaged<CFTypeRef>?
        guard copyPMSetting("LowPowerMode" as CFString, nil, &value) == kIOReturnSuccess,
              let raw = value?.takeRetainedValue() as? Int else { return nil }
        return EnergyMode(rawValue: raw)
    }

    /// Control Center queries a 120-second window, at most five coalitions,
    /// with a minimum aggregate energy impact of 500 per second. This SPI
    /// returns an autoreleased dictionary. Resolve it at runtime: missing
    /// SPI should disable this section, not prevent WattBar from launching.
    private typealias Query = @convention(c) (UInt64, UInt32, Double) -> Unmanaged<CFDictionary>?
    private static let query: Query? = {
        guard let library = dlopen("/usr/lib/libsystemstats.dylib", RTLD_LAZY | RTLD_LOCAL),
              let symbol = dlsym(library, "systemstats_get_top_coalitions") else { return nil }
        return unsafeBitCast(symbol, to: Query.self)
    }()

    static func significantApps() -> [String]? {
        let seconds: UInt64 = 120
        let report = query?(seconds, 5, Double(seconds) * 500)?.takeUnretainedValue()
        return BatteryMenu.appNames(report as? [String: Any]) { identifier in
            guard !identifier.isEmpty,
                  let registered = NSWorkspace.shared.urlForApplication(withBundleIdentifier: identifier),
                  let url = BatteryMenu.enclosingApplication(registered) else { return nil }
            let name = FileManager.default.displayName(atPath: url.path)
            return (Bundle(url: url)?.bundleIdentifier ?? identifier,
                    name.hasSuffix(".app") ? String(name.dropLast(4)) : name)
        }
    }
}

/// Independent from the watt sampler so a slow systemstats response
/// cannot delay the menu bar or the first Energy Mode reading.
actor NativeEnergyReport {
    func apps() -> [String]? { SystemBatteryMenu.significantApps() }
    func mode() -> EnergyMode? { SystemBatteryMenu.energyMode() }
}
