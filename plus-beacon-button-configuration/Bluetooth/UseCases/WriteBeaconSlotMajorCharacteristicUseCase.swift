import Foundation

@MainActor
final class WriteBeaconSlotMajorCharacteristicUseCase {
    private let repository: BluetoothRepository

    init(repository: BluetoothRepository) {
        self.repository = repository
    }

    func execute(decimalText: String, field: ConnectedDeviceCharacteristic) throws {
        guard let decimalValue = Int(decimalText) else {
            throw BeaconButtonValidationError.invalidMajorValue
        }
        let major = try BeaconMajorValue(decimalValue: decimalValue)
        guard let data = major.hexString.hexToData() else {
            throw BeaconButtonValidationError.invalidMajorValue
        }
        repository.writeCharacteristic(data: data, field: field)
    }
}
