import Foundation

struct BeaconButtonConfiguration: Equatable, Codable {
    var deviceId: String
    var firmwareVersion: String
    var initStateText: String
    var slots: [BeaconSlotConfiguration]
    var advertisingIntervalMilliseconds: Int
    var bleMode: BeaconButtonBLEMode
    var advertisingTime: AdvertisingTimeOption
    var txPower: TxPowerOption
}
