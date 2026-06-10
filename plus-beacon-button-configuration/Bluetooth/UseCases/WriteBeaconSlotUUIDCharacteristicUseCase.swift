import Foundation

@MainActor
final class WriteBeaconSlotUUIDCharacteristicUseCase {
    private let repository: BluetoothRepository

    init(repository: BluetoothRepository) {
        self.repository = repository
    }

    func execute(uuid32: String, field: ConnectedDeviceCharacteristic) throws {
        let normalized = try UUID32(uuid32)
        guard let data = normalized.rawValue.hexToData() else {
            throw BeaconButtonValidationError.invalidUUID32
        }
        repository.writeCharacteristic(data: data, field: field)
    }
}
