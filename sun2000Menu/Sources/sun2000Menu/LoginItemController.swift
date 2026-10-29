import Combine
import Foundation
import ServiceManagement

/// Verwaltet das Login-Item (SMAppService.mainApp) fuer die App.
///
/// Das Login-Item muss zwingend aus einem signierten App-Bundle laufen.
/// Ein Ad-hoc-Signet reicht fuer die Nutzung auf diesem Mac aus.
@MainActor
final class LoginItemController: ObservableObject {
    @Published private(set) var isEnabled: Bool
    private let service = SMAppService.mainApp

    init() {
        isEnabled = Self.isEnabled(for: service.status)
    }

    /// Status neu ermitteln und die UI aktualisieren.
    func refresh() {
        let enabled = Self.isEnabled(for: service.status)
        if enabled != isEnabled {
            isEnabled = enabled
        }
    }

    /// Login-Item aktivieren oder deaktivieren.
    func setEnabled(_ enabled: Bool) {
        do {
            if enabled {
                try service.register()
            } else {
                try service.unregister()
            }
            refresh()
        } catch {
            NSLog("Login-Item konnte nicht aktualisiert werden: \(error.localizedDescription)")
            refresh()
        }
    }

    private static func isEnabled(for status: SMAppService.Status) -> Bool {
        switch status {
        case .enabled, .requiresApproval:
            return true
        default:
            return false
        }
    }
}
