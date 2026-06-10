import Foundation

/// Use case for the spec command `WPC`.
/// Request: `WPC=<newPincode>,<currentPincode>`
/// Completion: read `TRR=...` after the request write and use it for success/failure.
/// Result: after a successful `TRR=0`, future NFC commands should use the new pincode.
@MainActor
final class WPCUseCase {
    private let repository: NFCRepository

    init(repository: NFCRepository) {
        self.repository = repository
    }

    @discardableResult
    func execute(currentPincode: String, newPincode: String) -> String {
        let command = WPCCommand(currentPincode: currentPincode, newPincode: newPincode)
        repository.execute(command)
        return command.payload
    }
}
