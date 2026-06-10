import Foundation

/// Spec command: WAB
/// Request example:
/// WAB=<uuid0>,<major0>,<minor0>,<uuid1>,<major1>,<minor1>,<uuid2>,<major2>,<minor2>,<interval>,<mode>,<time>,<power>,<pincode>
struct WABCommand: NFCCommand {
    let configuration: BeaconButtonConfiguration
    let pincode: String

    var commandName: String { "WAB" }

    var payload: String {
        let slot0 = configuration.slots[safe: 0]
        let slot1 = configuration.slots[safe: 1]
        let slot2 = configuration.slots[safe: 2]

        return "\(commandName)="
        + "\(slot0?.identity.uuid.rawValue ?? ""),\(slot0?.identity.major.hexString ?? "0000"),\(slot0?.identity.minor.hexString ?? "0000"),"
        + "\(slot1?.identity.uuid.rawValue ?? ""),\(slot1?.identity.major.hexString ?? "0000"),\(slot1?.identity.minor.hexString ?? "0000"),"
        + "\(slot2?.identity.uuid.rawValue ?? ""),\(slot2?.identity.major.hexString ?? "0000"),\(slot2?.identity.minor.hexString ?? "0000"),"
        + "\(configuration.advertisingIntervalMilliseconds),\(configuration.bleMode.rawValue),\(configuration.advertisingTime.rawValue),\(configuration.txPower.rawValue),\(pincode)"
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
