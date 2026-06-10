import Foundation

@MainActor
final class WriteBLEModeCharacteristicUseCase {
    private let repository: BluetoothRepository

    init(repository: BluetoothRepository) {
        self.repository = repository
    }

    func execute(mode: BeaconButtonBLEMode) throws {
        guard let data = mode.bleHexValue.hexToData() else {
            throw BeaconButtonValidationError.invalidAdvertisingInterval
        }
        repository.writeCharacteristic(data: data, field: .bleMode)
    }
}
