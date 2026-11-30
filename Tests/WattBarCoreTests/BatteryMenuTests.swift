import Foundation
import Testing
@testable import WattBarCore

@Suite struct BatteryMenuTests {
    @Test func capacityIsScaledAndMissingDataIsNotEmptyBattery() {
        #expect(BatteryMenu.percent(current: 42, maximum: 50) == 84)
        #expect(BatteryMenu.percent(current: 0, maximum: 100) == 0)
        #expect(BatteryMenu.percent(current: 1, maximum: 0) == nil)
        #expect(BatteryMenu.percent(current: -1, maximum: 100) == nil)
        #expect(BatteryMenu.percent(current: 101, maximum: 100) == nil)
    }

    @Test func energyModesIncludeHighAndDoNotGuessUnknown() {
        #expect(EnergyMode(rawValue: 0) == .automatic)
        #expect(EnergyMode(rawValue: 1) == .low)
        #expect(EnergyMode(rawValue: 2) == .high)
        #expect(EnergyMode(rawValue: 7) == nil)
    }

    @Test func resolvesHelpersAndPreservesNativeAppOrder() {
        let report: [String: Any] = [
            "bundle_identifiers": ["app.helper", "app.editor", "app.browser", "daemon", "app.renderer"],
            "responsible_bundle_identifiers": ["app.browser", "", "", "", ""],
            "display_names": ["", "Editor", "", "", ""],
        ]
        let result = BatteryMenu.appNames(report) {
            ["app.browser", "app.renderer"].contains($0) ? ("app.browser", "Browser") : nil
        }
        #expect(result == ["Browser", "Editor"])
    }

    @Test func distinguishesEmptyReportFromInvalidOrMissing() {
        let empty = ["bundle_identifiers": [String](), "responsible_bundle_identifiers": [], "display_names": []]
        #expect(BatteryMenu.appNames(empty) { _ in nil } == [])
        #expect(BatteryMenu.appNames(nil) { _ in nil } == nil)
        #expect(BatteryMenu.appNames(["display_names": ["App"]]) { _ in nil } == nil)
        #expect(BatteryMenu.appNames(empty.merging(["bundle_identifiers": ["app"]]) { $1 }) { _ in nil } == nil)
        let malformed = ["bundle_identifiers": [""], "responsible_bundle_identifiers": [""], "display_names": [""]]
        #expect(BatteryMenu.appNames(malformed) { _ in nil } == nil)
    }

    @Test func nestedHelpersResolveToTheContainingApp() {
        let url = URL(fileURLWithPath: "/Apps/Browser.app/Contents/Frameworks/Helpers/Renderer.app")
        #expect(BatteryMenu.enclosingApplication(url)?.path == "/Apps/Browser.app")
        #expect(BatteryMenu.enclosingApplication(URL(fileURLWithPath: "/bin/worker")) == nil)
    }
}
