import Foundation

@MainActor
final class WriteConnectedPincodeCharacteristicUseCase {
    private let repository: BluetoothRepository

    init(repository: BluetoothRepository) {
        self.repository = repository
    }

    func execute(newPincode: String) throws {
        let trimmed = newPincode.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count == 8, trimmed.allSatisfy(\.isHexDigit) else {
            throw BeaconButtonValidationError.invalidPincode
        }
        repository.writeConnectedPincode(trimmed.uppercased())
    }
}
