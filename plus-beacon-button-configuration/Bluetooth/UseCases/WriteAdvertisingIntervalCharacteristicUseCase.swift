import Foundation

@MainActor
final class WriteAdvertisingIntervalCharacteristicUseCase {
    private let repository: BluetoothRepository

    init(repository: BluetoothRepository) {
        self.repository = repository
    }

    func execute(option: AdvertisingIntervalOption) throws {
        guard let data = String(option.milliseconds)
            .decimalToLittleEndianHexString(byteCount: 2)?
            .hexToData() else {
            throw BeaconButtonValidationError.invalidAdvertisingInterval
        }
        repository.writeCharacteristic(data: data, field: .advertisingInterval)
    }
}
