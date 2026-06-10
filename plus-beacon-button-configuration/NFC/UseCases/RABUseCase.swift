import Foundation

/// Use case for the spec command `RAB`.
///
/// Flow:
/// 1. Build `RAB=<pincode>`
/// 2. Write the request payload as an NDEF text record
/// 3. Poll the same tag again and read the response NDEF
/// 4. Complete the command when TAB=<deviceid>,<uuid0>,<major0>,<minor0>,<uuid1>,<major1>,<minor1>,<uuid2>,<major2>,<minor2>,<interval>,<mode>,<time>,<power>,<version>,<initial main state>`
/// 5. Decode `TABResponse` into the shared `NFCBeaconStore`
@MainActor
final class RABUseCase {
    struct Snapshot {
        let requestPayload: String
        let latestSuccessMessage: String?
        let latestErrorMessage: String?
        let latestCommandResponse: NFCCommandResponse?
        let latestConfiguration: BeaconButtonConfiguration
    }

    private let repository: NFCRepository

    init(repository: NFCRepository) {
        self.repository = repository
    }

    @discardableResult
    func execute(pincode: String) -> String {
        let command = RABCommand(pincode: pincode)
        repository.execute(command)
        return command.payload
    }

    func latestSnapshot(pincode: String) -> Snapshot {
        let command = RABCommand(pincode: pincode)
        return Snapshot(
            requestPayload: command.payload,
            latestSuccessMessage: repository.latestSuccessMessage,
            latestErrorMessage: repository.latestErrorMessage,
            latestCommandResponse: repository.latestCommandResponse,
            latestConfiguration: repository.currentConfiguration()
        )
    }
}
