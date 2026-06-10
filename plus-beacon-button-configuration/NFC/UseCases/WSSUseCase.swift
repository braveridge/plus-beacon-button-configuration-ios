import Foundation

/// Use case for the spec command `WSS`.
/// Request: `WSS=<pincode>`
/// Completion: read `TRR=...` after the request write and use it for success/failure.
/// Result: the device transitions into its active / advertising state.
@MainActor
final class WSSUseCase {
    private let repository: NFCRepository

    init(repository: NFCRepository) {
        self.repository = repository
    }

    @discardableResult
    func execute(pincode: String) -> String {
        let command = WSSCommand(pincode: pincode)
        repository.execute(command)
        return command.payload
    }
}
