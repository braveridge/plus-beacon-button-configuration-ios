import Foundation

@MainActor
final class WriteBeaconSlotMinorCharacteristicUseCase {
    private let repository: BluetoothRepository

    init(repository: BluetoothRepository) {
        self.repository = repository
    }

    func execute(decimalText: String, field: ConnectedDeviceCharacteristic) throws {
        guard let decimalValue = Int(decimalText) else {
            throw BeaconButtonValidationError.invalidMinorValue
        }
        let minor = try BeaconMinorValue(decimalValue: decimalValue)
        guard let data = minor.hexString.hexToData() else {
            throw BeaconButtonValidationError.invalidMinorValue
        }
        repository.writeCharacteristic(data: data, field: field)
    }
}
