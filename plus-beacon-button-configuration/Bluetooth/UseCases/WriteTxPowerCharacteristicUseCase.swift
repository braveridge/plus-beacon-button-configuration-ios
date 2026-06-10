import Foundation

@MainActor
final class WriteTxPowerCharacteristicUseCase {
    private let repository: BluetoothRepository

    init(repository: BluetoothRepository) {
        self.repository = repository
    }

    func execute(option: TxPowerOption) throws {
        guard let data = option.bleHexValue.hexToData() else {
            throw BeaconButtonValidationError.invalidAdvertisingInterval
        }
        repository.writeCharacteristic(data: data, field: .txPower)
    }
}
