import Foundation

@MainActor
final class WriteAdvertisingTimeCharacteristicUseCase {
    private let repository: BluetoothRepository

    init(repository: BluetoothRepository) {
        self.repository = repository
    }

    func execute(option: AdvertisingTimeOption) throws {
        guard let data = option.bleLittleEndianHex.hexToData() else {
            throw BeaconButtonValidationError.invalidAdvertisingInterval
        }
        repository.writeCharacteristic(data: data, field: .advertisingTime)
    }
}
