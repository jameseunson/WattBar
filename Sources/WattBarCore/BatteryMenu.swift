import Foundation

public enum EnergyMode: Int, Sendable {
    case automatic = 0, low = 1, high = 2

    public var label: String {
        switch self {
        case .automatic: "Automatic"
        case .low: "Low Power"
        case .high: "High Power"
        }
    }
}

public enum BatteryMenu {
    /// Launch Services can return an embedded helper's own .app URL.
    public static func enclosingApplication(_ url: URL) -> URL? {
        guard let index = url.pathComponents.firstIndex(where: { $0.lowercased().hasSuffix(".app") })
        else { return nil }
        return URL(fileURLWithPath: NSString.path(withComponents: Array(url.pathComponents[...index])))
    }

    public static func percent(current: Int, maximum: Int) -> Int? {
        guard maximum > 0, (0...maximum).contains(current) else { return nil }
        return Int((100 * Double(current) / Double(maximum)).rounded())
    }

    /// Three parallel arrays in Apple's systemstats report. A broken or
    /// unrecognized report is not evidence that no apps used energy.
    public static func appNames(
        _ report: [String: Any]?, resolve: (String) -> (id: String, name: String)?
    ) -> [String]? {
        guard let bundles = report?["bundle_identifiers"] as? [String],
              let owners = report?["responsible_bundle_identifiers"] as? [String],
              let names = report?["display_names"] as? [String],
              bundles.count == owners.count, bundles.count == names.count
        else { return nil }
        var seen = Set<String>()
        var result = [String]()
        for i in bundles.indices {
            let id = owners[i].isEmpty ? bundles[i] : owners[i]
            guard !id.isEmpty || !names[i].isEmpty else { return nil }
            let app = resolve(id) ?? (id: id, name: names[i])
            // A valid coalition can belong to a system service with no app.
            guard !app.name.isEmpty, seen.insert(app.id.isEmpty ? app.name : app.id).inserted else { continue }
            result.append(app.name)
        }
        return result
    }
}
