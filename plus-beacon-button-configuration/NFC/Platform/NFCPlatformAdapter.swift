import Foundation

@MainActor
final class NFCPlatformAdapter {
    struct RawSlotValue {
        let uuidText: String
        let majorText: String
        let minorText: String
    }

    private let manager = NFCManager.shared
    private let store = NFCBeaconStore.shared

    var successMessage: String? {
        manager.response
    }

    var errorMessage: String? {
        manager.errorMessage
    }

    var lastReadSucceededAt: Date? {
        manager.lastReadSucceededAt
    }

    var latestCommandResponse: NFCCommandResponse? {
        manager.commandResponse
    }

    func currentConfiguration() -> BeaconButtonConfiguration {
        BeaconButtonConfiguration(state: store.state)
    }

    func currentRawSlotValues() -> [RawSlotValue] {
        [
            RawSlotValue(
                uuidText: store.state.beacon0.uuidString.trimmingCharacters(in: .whitespacesAndNewlines),
                majorText: store.state.beacon0.major.trimmingCharacters(in: .whitespacesAndNewlines),
                minorText: store.state.beacon0.minor.trimmingCharacters(in: .whitespacesAndNewlines)
            ),
            RawSlotValue(
                uuidText: store.state.beacon1.uuidString.trimmingCharacters(in: .whitespacesAndNewlines),
                majorText: store.state.beacon1.major.trimmingCharacters(in: .whitespacesAndNewlines),
                minorText: store.state.beacon1.minor.trimmingCharacters(in: .whitespacesAndNewlines)
            ),
            RawSlotValue(
                uuidText: store.state.beacon2.uuidString.trimmingCharacters(in: .whitespacesAndNewlines),
                majorText: store.state.beacon2.major.trimmingCharacters(in: .whitespacesAndNewlines),
                minorText: store.state.beacon2.minor.trimmingCharacters(in: .whitespacesAndNewlines)
            )
        ]
    }

    func execute(_ command: NFCCommand) {
        manager.beginCommand(payload: command.payload)
    }

    func execute(_ command: WABCommand) {
        store.apply(configuration: command.configuration)
        manager.beginWriteAll(payload: command.payload)
    }

    func resetTransientState() {
        manager.resetTransientState()
    }
}
