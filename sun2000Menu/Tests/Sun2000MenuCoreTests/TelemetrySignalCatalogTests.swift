import XCTest
@testable import Sun2000MenuCore

final class TelemetrySignalCatalogTests: XCTestCase {
    func testMeterSignalsUseSmartMeterGroup() {
        XCTAssertEqual(
            TelemetrySignalCatalog.group(for: "meter_active_power"),
            "Smart Meter"
        )
        XCTAssertEqual(
            TelemetrySignalCatalog.group(for: "house_consumption"),
            "Smart Meter"
        )
    }

    func testMeterSignalsHaveReadableLabels() {
        XCTAssertEqual(
            TelemetrySignalCatalog.label(for: "meter_active_power"),
            "Netzleistung (Zaehler)"
        )
        XCTAssertEqual(
            TelemetrySignalCatalog.label(for: "house_consumption"),
            "Hausverbrauch"
        )
        XCTAssertEqual(
            TelemetrySignalCatalog.shortLabel(for: "meter_active_power"),
            "Netz"
        )
        XCTAssertEqual(
            TelemetrySignalCatalog.shortLabel(for: "house_consumption"),
            "Haus"
        )
    }

    func testDescriptionsExplainSignAndDerivation() {
        let meterDescription = TelemetrySignalCatalog.description(
            for: "meter_active_power"
        )
        XCTAssertTrue(meterDescription.contains("Einspeisung"))
        XCTAssertTrue(meterDescription.contains("Bezug"))

        let consumptionDescription = TelemetrySignalCatalog.description(
            for: "house_consumption"
        )
        XCTAssertTrue(consumptionDescription.contains("Wechselrichter"))
        XCTAssertTrue(consumptionDescription.contains("Smart Meter"))
    }
}
