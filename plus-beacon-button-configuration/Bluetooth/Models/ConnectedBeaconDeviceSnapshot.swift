import Foundation

struct ConnectedBeaconDeviceSnapshot: Equatable {
    var name: String
    var deviceId: String
    var firmwareVersion: String
    var slots: [BeaconSlotConfiguration]
    var advertisingIntervalMilliseconds: Int
    var bleModeText: String
    var advertisingTimeText: String
    var txPowerText: String
    var measuredPowerText: String
    var batteryThresholdText: String
}
