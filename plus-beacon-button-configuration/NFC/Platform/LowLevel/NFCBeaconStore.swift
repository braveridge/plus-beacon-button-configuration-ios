import Foundation
import SwiftUI
import Combine


struct NFCBeaconInfo:Equatable,Codable{
    var uuid: UUID?
    var uuidString: String = ""
    var major: String = ""
    var minor: String = ""
}

struct NFCBasicInfo:Equatable,Codable{
    var interval: String = ""
    var mode: String = ""
    var time: String = ""
    var power: String = ""
}

struct NFCBeaconState:Equatable, Codable{
    var deviceId: String = ""
    var version: String = ""
    var initMainState: String = ""
    var setting : NFCBasicInfo = .init()
    var beacon0 : NFCBeaconInfo = .init()
    var beacon1 : NFCBeaconInfo = .init()
    var beacon2 : NFCBeaconInfo = .init()
}


@MainActor
final class NFCBeaconStore: ObservableObject {
    static let shared = NFCBeaconStore()

    @Published var state: NFCBeaconState = .init()

    private init() {}

    enum Slot { case setting, beacon0, beacon1, beacon2 }

    func update(transform: (inout NFCBeaconState) -> Void?) {
        var updated = state
        transform(&updated)
        state = updated
    }
}
