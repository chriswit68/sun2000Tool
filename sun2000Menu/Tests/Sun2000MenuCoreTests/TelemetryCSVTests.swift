import XCTest
@testable import Sun2000MenuCore

final class TelemetryCSVTests: XCTestCase {
    func testLatestSampleUsesNewestTimestampAndHandlesQuotedFields() throws {
        let csv = """
        timestamp_utc,signal,value,unit
        2026-10-23T08:00:00Z,"model_name","SUN2000, inverter",""
        2026-10-23T08:00:00Z,"active_power","500.000000","W"
        2026-10-23T08:01:00Z,"active_power","600.000000","W"
        2026-10-23T08:01:00Z,"serial_number","NS123""456",""
        """

        let values = try TelemetryCSVParser.latestSample(from: csv)

        XCTAssertEqual(values.map(\.signal), ["active_power", "serial_number"])
        XCTAssertEqual(values[0].value, "600.000000")
        XCTAssertEqual(values[1].value, "NS123\"456")
    }

    func testEmptyCSVWithHeaderReturnsNoValues() throws {
        let values = try TelemetryCSVParser.latestSample(
            from: "timestamp_utc,signal,value,unit\n"
        )
        XCTAssertTrue(values.isEmpty)
    }

    func testHourlyCSVFileUsesUTCAndFindsLatestHour() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )
        defer { try? FileManager.default.removeItem(at: directory) }

        let baseURL = directory.appendingPathComponent("latest.csv")
        let date = ISO8601DateFormatter().date(
            from: "2026-10-24T12:45:00Z"
        )!
        let hourlyURL = TelemetryCSVFile.hourlyURL(baseURL: baseURL, at: date)
        XCTAssertEqual(hourlyURL.lastPathComponent, "latest_2026-10-24T12.csv")
        try Data("timestamp_utc,signal,value,unit\n".utf8).write(to: hourlyURL)

        XCTAssertEqual(
            try TelemetryCSVFile.latestHourlyURL(baseURL: baseURL),
            hourlyURL
        )
        XCTAssertEqual(TelemetryCSVFile.baseURL(from: hourlyURL), baseURL)
        XCTAssertEqual(TelemetryCSVFile.baseURL(from: baseURL), baseURL)
    }

    func testFindsLatestImmutablePollSnapshot() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )
        defer { try? FileManager.default.removeItem(at: directory) }

        let baseURL = directory.appendingPathComponent("sun2000.csv")
        let snapshots = directory.appendingPathComponent(
            "sun2000_snapshots",
            isDirectory: true
        )
        try FileManager.default.createDirectory(
            at: snapshots,
            withIntermediateDirectories: true
        )
        let older = snapshots.appendingPathComponent(
            "2026-10-25T07-59-00Z-100.csv"
        )
        let latest = snapshots.appendingPathComponent(
            "2026-10-25T08-00-00Z-200.csv"
        )
        try Data("old".utf8).write(to: older)
        try Data("new".utf8).write(to: latest)

        XCTAssertEqual(
            try TelemetryCSVFile.latestSnapshotURL(baseURL: baseURL),
            latest
        )
    }

    func testMalformedCSVHasUsefulError() {
        XCTAssertThrowsError(
            try TelemetryCSVParser.latestSample(
                from: "timestamp_utc,signal,value,unit\n2026-10-23Z,\"broken"
            )
        )
    }

    func testLatestSampleSkipsRowsContainingNullBytesAndReportsThem() throws {
        let csv = """
        timestamp_utc,signal,value,unit
        2026-10-23T08:00:00Z,"active_power","500.000000","W"
        \0\0\0"0000","bitfield"2026-10-23T08:01:00Z,"fault_code","0","code"
        2026-10-23T08:02:00Z,"active_power","600.000000","W"
        """

        let sample = try TelemetryCSVParser.latestSampleWithDiagnostics(
            from: csv
        )

        XCTAssertEqual(sample.values.map(\.signal), ["active_power"])
        XCTAssertEqual(sample.values.first?.value, "600.000000")
        XCTAssertEqual(sample.skippedCorruptRows, 1)
    }

    func testStatusBarLabelsStayCompact() {
        XCTAssertEqual(TelemetrySignalCatalog.shortLabel(for: "active_power"), "P")
        XCTAssertEqual(TelemetrySignalCatalog.shortLabel(for: "battery_soc"), "SOC")
        XCTAssertEqual(TelemetrySignalCatalog.shortLabel(for: "pv_12_voltage"), "12V")
        XCTAssertLessThanOrEqual(
            TelemetrySignalCatalog.shortLabel(for: "previous_day_statistics_time").count,
            4
        )
    }

    func testSignalDescriptionsCoverSpecificAndPatternBasedSignals() {
        XCTAssertTrue(
            TelemetrySignalCatalog.description(for: "active_power")
                .contains("Wirkleistung")
        )
        XCTAssertTrue(
            TelemetrySignalCatalog.description(for: "pv_6_current")
                .contains("PV-String")
        )
        XCTAssertTrue(
            TelemetrySignalCatalog.description(for: "battery_unit_2_temperature")
                .contains("Temperatur")
        )
        XCTAssertFalse(
            TelemetrySignalCatalog.description(for: "external_alarm_group_12")
                .isEmpty
        )
    }

    func testCurrentValuesUseOneDecimalOnlyInMenuBar() {
        let pvCurrent = TelemetryValue(
            timestamp: "",
            signal: "pv_1_current",
            value: "0.640000",
            unit: "A"
        )
        let phaseCurrent = TelemetryValue(
            timestamp: "",
            signal: "phase_current_a",
            value: "1.234000",
            unit: "A"
        )
        let power = TelemetryValue(
            timestamp: "",
            signal: "active_power",
            value: "520.000000",
            unit: "W"
        )

        XCTAssertEqual(
            TelemetrySignalCatalog.menuBarValue(for: pvCurrent),
            String(format: "%.1f", locale: Locale.current, 0.64)
        )
        XCTAssertEqual(
            TelemetrySignalCatalog.menuBarValue(for: phaseCurrent),
            String(format: "%.1f", locale: Locale.current, 1.234)
        )
        XCTAssertEqual(TelemetrySignalCatalog.menuBarValue(for: power), "520")
        XCTAssertEqual(pvCurrent.displayValue, "0.640000")
    }

    func testTemperatureValuesUseOneDecimalOnlyInMenuBar() {
        let inverterTemperature = TelemetryValue(
            timestamp: "",
            signal: "internal_temperature",
            value: "37.200000",
            unit: "C"
        )
        let batteryTemperature = TelemetryValue(
            timestamp: "",
            signal: "battery_unit_1_temperature",
            value: "20.350000",
            unit: "C"
        )

        XCTAssertEqual(
            TelemetrySignalCatalog.menuBarValue(for: inverterTemperature),
            String(format: "%.1f", locale: Locale.current, 37.2)
        )
        XCTAssertEqual(
            TelemetrySignalCatalog.menuBarValue(for: batteryTemperature),
            String(format: "%.1f", locale: Locale.current, 20.35)
        )
        XCTAssertEqual(inverterTemperature.displayValue, "37.200000")
    }
}

@MainActor
final class AppSettingsTests: XCTestCase {
    func testSettingsPersistAndDeduplicateSelectedSignals() {
        let suiteName = "sun2000MenuTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let settings = AppSettings(defaults: defaults)
        XCTAssertEqual(settings.selectedSignals, ["active_power", "battery_soc"])

        settings.csvBasePath = "/tmp/sun2000.csv"
        settings.intervalSeconds = 30
        settings.selectedSignals = ["battery_soc", "battery_soc", "active_power"]

        let restored = AppSettings(defaults: defaults)
        XCTAssertEqual(restored.csvBasePath, "/tmp/sun2000.csv")
        XCTAssertEqual(restored.intervalSeconds, 30)
        XCTAssertEqual(restored.selectedSignals, ["battery_soc", "active_power"])
    }
}

@MainActor
final class PollingServiceTests: XCTestCase {
    func testPollingReadsLatestHourlyCSVWithoutRunningTool() async throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )
        defer { try? FileManager.default.removeItem(at: directory) }

        let suiteName = "sun2000MenuTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let baseURL = directory.appendingPathComponent("sun2000.csv")
        let csvURL = TelemetryCSVFile.hourlyURL(baseURL: baseURL, at: Date())
        let csv = """
        timestamp_utc,signal,value,unit
        2026-10-24T06:00:00Z,"active_power","520.000000","W"
        """
        try Data(csv.utf8).write(to: csvURL)

        let settings = AppSettings(defaults: defaults)
        settings.csvBasePath = baseURL.path
        let poller = PollingService(settings: settings)
        await poller.pollNow()

        XCTAssertEqual(poller.values.map(\.signal), ["active_power"])
        XCTAssertEqual(poller.values.first?.value, "520.000000")
        guard case .updated = poller.state else {
            XCTFail("Expected the CSV sample to be loaded.")
            return
        }
    }

    func testPollingPrefersSnapshotToMutableHourlyCSV() async throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )
        defer { try? FileManager.default.removeItem(at: directory) }

        let suiteName = "sun2000MenuTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let baseURL = directory.appendingPathComponent("sun2000.csv")
        let now = Date()
        let hourlyURL = TelemetryCSVFile.hourlyURL(baseURL: baseURL, at: now)
        try Data(
            """
            timestamp_utc,signal,value,unit
            2026-10-24T06:00:00Z,"active_power","100","W"
            """.utf8
        ).write(to: hourlyURL)

        let snapshotDirectory =
            TelemetryCSVFile.snapshotDirectoryURL(baseURL: baseURL)
        try FileManager.default.createDirectory(
            at: snapshotDirectory,
            withIntermediateDirectories: true
        )
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd'T'HH-mm-ss'Z'"
        let snapshotURL = snapshotDirectory.appendingPathComponent(
            "\(formatter.string(from: now))-1.csv"
        )
        try Data(
            """
            timestamp_utc,signal,value,unit
            2026-10-24T06:01:00Z,"active_power","520","W"
            """.utf8
        ).write(to: snapshotURL)

        let settings = AppSettings(defaults: defaults)
        settings.csvBasePath = baseURL.path
        let poller = PollingService(settings: settings)
        await poller.pollNow()

        XCTAssertEqual(poller.values.first?.value, "520")
    }

    func testPollingReportsCorruptCSVRowsOnlyWhenNewRowsAppear() async throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )
        defer { try? FileManager.default.removeItem(at: directory) }

        let suiteName = "sun2000MenuTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let baseURL = directory.appendingPathComponent("sun2000.csv")
        let csvURL = TelemetryCSVFile.hourlyURL(baseURL: baseURL, at: Date())
        let csv = """
        timestamp_utc,signal,value,unit
        2026-10-24T06:00:00Z,"active_power","520.000000","W"
        \0\0damaged row
        """
        try Data(csv.utf8).write(to: csvURL)

        let settings = AppSettings(defaults: defaults)
        settings.csvBasePath = baseURL.path
        let poller = PollingService(settings: settings)
        await poller.pollNow()

        XCTAssertTrue(poller.statusDescription.contains("1 neue CSV-Zeile"))

        await poller.pollNow()

        XCTAssertFalse(poller.statusDescription.contains("NUL-Zeichen"))
    }
}
