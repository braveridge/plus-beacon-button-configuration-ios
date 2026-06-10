import Foundation

/// Use case for the spec command `WAB`.
/// Request:
/// `WAB=<uuid0>,<major0>,<minor0>,<uuid1>,<major1>,<minor1>,<uuid2>,<major2>,<minor2>,<interval>,<mode>,<time>,<power>,<pincode>`
///
/// The command is complete after the app writes `WAB=...`, polls the tag again,
/// reads `TRR=...`, and interprets that TRR value as success or failure.

@MainActor
final class WABUseCase {
    private let repository: NFCRepository

    init(repository: NFCRepository) {
        self.repository = repository
    }

    @discardableResult
    func execute(configuration: BeaconButtonConfiguration, pincode: String) -> String {
        let command = WABCommand(configuration: configuration, pincode: pincode)
        repository.execute(command)
        return command.payload
    }
}
