import Foundation

/// Use case for the spec command `WSE`.
/// Request: `WSE=<pincode>`
/// Completion: read `TRR=...` after the request write and use it for success/failure.
/// Result: the device transitions into its stopped / inactive state.
@MainActor
final class WSEUseCase {
    private let repository: NFCRepository

    init(repository: NFCRepository) {
        self.repository = repository
    }

    @discardableResult
    func execute(pincode: String) -> String {
        let command = WSECommand(pincode: pincode)
        repository.execute(command)
        return command.payload
    }
}
