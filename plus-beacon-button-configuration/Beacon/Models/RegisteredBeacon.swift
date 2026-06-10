import Foundation

struct RegisteredBeacon: Identifiable, Codable, Equatable {
    var id: UUID
    var name: String
    var identity: BeaconIdentity

    init(id: UUID = UUID(), name: String, identity: BeaconIdentity) {
        self.id = id
        self.name = name
        self.identity = identity
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case name
        case identity
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        name = try container.decode(String.self, forKey: .name)
        identity = try container.decode(BeaconIdentity.self, forKey: .identity)
    }
}
