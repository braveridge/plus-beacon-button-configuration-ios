import Foundation

struct BeaconIdentity: Equatable, Hashable, Codable, Identifiable {
    let uuid: UUID32
    let major: BeaconMajorValue
    let minor: BeaconMinorValue

    var id: String {
        "\(uuid.rawValue)-\(major.hexString)-\(minor.hexString)"
    }
}
