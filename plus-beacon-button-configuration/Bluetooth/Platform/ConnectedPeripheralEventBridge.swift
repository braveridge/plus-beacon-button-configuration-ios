import Foundation
import CoreBluetooth
import Combine

@MainActor
final class ConnectedPeripheralEventBridge: ObservableObject {
    static let shared = ConnectedPeripheralEventBridge()
    private let cbManager: BluetoothCentralManager = .shared
    private let connectedDevice: ConnectedPeripheralStore = .shared
    
    var pincode: String { cbManager.pincode }
    func setPincode(newPincode: String) { cbManager.setPincode(newPincode: newPincode) }
    func inputPincode(pin: String) { cbManager.inputPincode(pin: pin) }
    
    private var cancellabl = Set<AnyCancellable>()
    var cbState: BluetoothState { cbManager.cbState }
    var isCurrentPeripheralConnected: Bool {
        connectedDevice.config.cbPeripheral?.state == .connected || cbManager.cbState == .connected
    }
    @Published var errorMessage: String?
    
    init(){
        didUpdateValueForBeaconService()
        didUpdateValueForInfoService()
    }
    
    func writeValue(data:Data, uuid:CBUUID) { cbManager.writeValue(data: data, uuid: uuid) }
    
    func register() { cbManager.register() }
    
    func startScan() { cbManager.startScan() }
    
    func readAllCconfig() { cbManager.readAllCconfig() }
    
    func disconnect() { cbManager.disconnect() }
}

extension ConnectedPeripheralEventBridge{
    func didUpdateValueForBeaconService(){
        cbManager.didUpdateValueForBeaconService
            .sink{ peripheral, characteristic, error in
                guard let data = characteristic.value else { return }
                let dataString = data.littleEndianHexString()
                switch characteristic.uuid{
                case CharacteristicUUID.beacon0uuid.uuid:
                    self.connectedDevice.update{$0.beaconServicece.beacon0uuid = data.hexString}
                case CharacteristicUUID.beacon0major.uuid:
                    self.connectedDevice.update{$0.beaconServicece.beacon0major = data.hexString}
                case CharacteristicUUID.beacon0minor.uuid:
                    self.connectedDevice.update{$0.beaconServicece.beacon0minor = data.hexString}
                case CharacteristicUUID.beacon1uuid.uuid:
                    self.connectedDevice.update{$0.beaconServicece.beacon1uuid = data.hexString}
                case CharacteristicUUID.beacon1major.uuid:
                    self.connectedDevice.update{$0.beaconServicece.beacon1major = data.hexString}
                case CharacteristicUUID.beacon1minor.uuid:
                    self.connectedDevice.update{$0.beaconServicece.beacon1minor = data.hexString}
                case CharacteristicUUID.beacon2uuid.uuid:
                    self.connectedDevice.update{$0.beaconServicece.beacon2uuid = data.hexString}
                case CharacteristicUUID.beacon2major.uuid:
                    self.connectedDevice.update{$0.beaconServicece.beacon2major = data.hexString}
                case CharacteristicUUID.beacon2minor.uuid:
                    self.connectedDevice.update{$0.beaconServicece.beacon2minor = data.hexString}
                case CharacteristicUUID.adInterval.uuid:
                    self.connectedDevice.update{$0.beaconServicece.adInterval = data.hexString.hexToDecimalString()}
                case CharacteristicUUID.bleMode.uuid:
                    self.connectedDevice.update {
                        $0.beaconServicece.bleMode = dataString == "01" ? "ボタン検知モード" : "不明"
                    }
                case CharacteristicUUID.adSendTime.uuid:
                    self.connectedDevice.update{$0.beaconServicece.adSendTime = data.hexString.hexToDecimalString()}
                case CharacteristicUUID.txPower.uuid:
                    self.connectedDevice.update {
                        $0.beaconServicece.txPower = Self.txPowerDisplayText(fromBLEHex: dataString)
                    }
                case CharacteristicUUID.measuredPower.uuid:
                    self.connectedDevice.update{$0.beaconServicece.measuredPower = dataString.hexToDecimalString()}
                case CharacteristicUUID.batteryThreshold.uuid:
                    self.connectedDevice.update{$0.beaconServicece.batteryThreshold = data.hexString.hexToDecimalString()}
                default:
                    break
                }
            }
            .store(in: &cancellabl)
    }

    private static func txPowerDisplayText(fromBLEHex rawValue: String) -> String {
        switch rawValue {
        case "00": return "+8dBm"
        case "01": return "+4dBm"
        case "02": return "0dBm"
        case "03": return "-4dBm"
        case "04": return "-8dBm"
        case "05": return "-20dBm"
        case "06": return "-30dBm"
        default: return "不明"
        }
    }
    
    
    func didUpdateValueForInfoService(){
        cbManager.didUpdateValueForInfoService
            .sink{ peripheral, characteristic, error in
                guard let data = characteristic.value else { return }
                switch characteristic.uuid{
                case CharacteristicUUID.fwVersion.uuid:
                    self.connectedDevice.update{$0.infoService.fwVersion = data.hexString}
                case CharacteristicUUID.bvDeviceId.uuid:
                    self.connectedDevice.update{$0.infoService.bvDeviceId = data.hexString}
                default:
                    break
                }
            }
            .store(in: &cancellabl)
    }
}
