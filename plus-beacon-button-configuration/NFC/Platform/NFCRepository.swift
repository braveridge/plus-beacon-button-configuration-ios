import Foundation

@MainActor
final class NFCRepository {
    private let gateway: NFCPlatformAdapter

    init(gateway: NFCPlatformAdapter) {
        self.gateway = gateway
    }

    var latestSuccessMessage: String? {
        gateway.successMessage
    }

    var latestErrorMessage: String? {
        gateway.errorMessage
    }

    var lastReadSucceededAt: Date? {
        gateway.lastReadSucceededAt
    }

    var latestCommandResponse: NFCCommandResponse? {
        gateway.latestCommandResponse
    }

    func currentConfiguration() -> BeaconButtonConfiguration {
        gateway.currentConfiguration()
    }

    func currentRawSlotValues() -> [NFCPlatformAdapter.RawSlotValue] {
        gateway.currentRawSlotValues()
    }

    func execute(_ command: RABCommand) {
        gateway.execute(command)
    }

    func execute(_ command: WABCommand) {
        gateway.execute(command)
    }

    func execute(_ command: WSSCommand) {
        gateway.execute(command)
    }

    func execute(_ command: WSECommand) {
        gateway.execute(command)
    }

    func execute(_ command: WPCCommand) {
        gateway.execute(command)
    }

    func resetTransientState() {
        gateway.resetTransientState()
    }
}
