import Foundation
import SwiftUI
import CoreBluetooth
import Combine

@MainActor
final class ConnectedPeripheralStore: ObservableObject{
    static let shared = ConnectedPeripheralStore()
    @Published var config: ConnectedPeripheral = .init()
    
    func update(transform: (inout ConnectedPeripheral) -> Void){
        var updated = config
        transform(&updated)
        config = updated
    }
    func resetConfig(){
        var updated = config
        updated.beaconServicece = .init()
        updated.infoService = .init()
        config = updated
    }
}

struct ConnectedPeripheral: Identifiable, Equatable{
    var cbPeripheral: CBPeripheral?
    var id: UUID = UUID()
    var name: String?
    var beaconServicece: BeaconService = BeaconService()
    var infoService: InfoService = InfoService()
}

struct BeaconService: Equatable {
    var beacon0uuid: String = ""
    var beacon0major: String = ""
    var beacon0minor: String = ""
    var beacon1uuid: String = ""
    var beacon1major: String = ""
    var beacon1minor: String = ""
    var beacon2uuid: String = ""
    var beacon2major: String = ""
    var beacon2minor: String = ""
    
    var adInterval: String = ""
    var bleMode: String = ""
    var adSendTime: String = ""
    var txPower: String = ""
    var measuredPower: String = ""
    var batteryThreshold: String = ""
}

struct InfoService: Equatable {
    var fwVersion: String = ""
    var bvDeviceId: String = ""
}
