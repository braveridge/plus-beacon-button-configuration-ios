import Foundation
import CoreBluetooth
import Combine

enum BluetoothState: Equatable{
    case idle
    case scanning
    case connecting
    case connected
}

@MainActor
final class BluetoothCentralManager:NSObject, ObservableObject{
    static let shared = BluetoothCentralManager()
    private let connectedDevice: ConnectedPeripheralStore = .shared
    
    @Published private(set) var isPoweredOn: Bool = false
    @Published private(set) var supportsExtendedScanAndConnect: Bool = false
    @Published private(set) var isScanning: Bool = false
    @Published private(set) var devices: [DiscoveredBluetoothPeripheral] = []
    
    private var central: CBCentralManager!
    private var deviceByUUID: [UUID: DiscoveredBluetoothPeripheral] = [:]
    private var peripheralByUUID: [UUID: CBPeripheral] = [:]
    
    @Published var cbState: BluetoothState = .idle
    
    @Published var pincode: String = "83C2CE4F"
    
    var didUpdateValueForBeaconService = PassthroughSubject<(CBPeripheral,CBCharacteristic,Error?), Never>()
    var didUpdateValueForInfoService = PassthroughSubject<(CBPeripheral,CBCharacteristic,Error?), Never>()

    //MARK: -iBeacon
    @Published private(set) var bleIBeaconCandidates: [FoundBLEIBeaconCandidate] = []
    private var bleIBeaconByPeripheralID: [UUID: FoundBLEIBeaconCandidate] = [:]

    //MARK: -
    
    override init() {
        super.init()
        central = CBCentralManager(delegate: self, queue: nil)
    }
    
    func startScan(){
        guard isPoweredOn else { return }
        guard !isScanning else { return }
        resetState()
        let options: [String: Any] = [CBCentralManagerScanOptionAllowDuplicatesKey: true]
        central.scanForPeripherals(withServices: nil, options: options)
        isScanning = true
        cbState = .scanning
    }
    
    func resetState(){
        devices.removeAll()
        deviceByUUID.removeAll()
        peripheralByUUID.removeAll()
        bleIBeaconCandidates.removeAll()
        bleIBeaconByPeripheralID.removeAll()
    }
    
    func stopScan(){
        guard isScanning else { return }
        central.stopScan()
        isScanning = false
    }
    
    func reStartScan(){
        stopScan()
        devices.removeAll()
        startScan()
    }
    
    func connect(to deviceID: UUID, pincode: String){
        guard let peripheral = peripheralByUUID[deviceID] else { return }
        central.connect(peripheral, options: nil)
        self.pincode = pincode
        cbState = .connecting
        self.connectedDevice.update{
            $0.cbPeripheral = peripheral
            $0.name = peripheral.name ?? "Unknown"
            $0.id = peripheral.identifier
        }
    }
    
    func disconnect(){
        guard let peripheral = connectedDevice.config.cbPeripheral else { return }
        central.cancelPeripheralConnection(peripheral)
    }

    func forceDisconnectedState() {
        cbState = .idle
        connectedDevice.resetConfig()
        connectedDevice.update { $0.cbPeripheral = nil }
    }

    func writeValue(data: Data, uuid: CBUUID){
        guard let peripheral = connectedDevice.config.cbPeripheral else { return }
        guard let characteristic = self.uuidToCBCharacteristic(peripheral: peripheral, uuid: uuid) else { return }
        peripheral.writeValue(data, for: characteristic, type: .withResponse)
    }
    
    func uuidToCBCharacteristic(peripheral: CBPeripheral, uuid: CBUUID) -> CBCharacteristic?{
        for service in peripheral.services ?? [] {
            if let characteristic = service.characteristics?.first(where: { $0.uuid == uuid }) {
                return characteristic
            }
        }
        return nil
    }
    
    func register(){
        guard let peripheral = connectedDevice.config.cbPeripheral else { return }
        let value: UInt8 = 0x01
        let uuid = CharacteristicUUID.register.uuid
        guard let characteristic = self.uuidToCBCharacteristic(peripheral: peripheral, uuid: uuid) else { return }
        peripheral.writeValue(value.data, for: characteristic, type: .withResponse)
    }
    
    func setPincode(newPincode: String){
        guard let peripheral = connectedDevice.config.cbPeripheral else { return }
        let uuid = CharacteristicUUID.pincodeSetting.uuid
        guard let characteristic = self.uuidToCBCharacteristic(peripheral: peripheral, uuid: uuid) else { return }
        
        guard let pin :UInt32 = newPincode.toUInt32() else { return }
        let pinCode = withUnsafeBytes(of: pin.littleEndian) { Data($0) }
        peripheral.writeValue(pinCode, for: characteristic,type: .withResponse)
    }
    
    func inputPincode(pin: String){
        self.pincode = pin
    }
    
    func readAllCconfig(){
        guard let peripheral = connectedDevice.config.cbPeripheral else { return }
        for service in peripheral.services ?? [] {
            for characteristic in service.characteristics ?? [] {
                let properties = characteristic.properties
                if properties.contains(.read){
                    peripheral.readValue(for: characteristic)
                }
            }
        }
    }

    func readValue(uuid: CBUUID) {
        guard let peripheral = connectedDevice.config.cbPeripheral,
              let characteristic = uuidToCBCharacteristic(peripheral: peripheral, uuid: uuid),
              characteristic.properties.contains(.read) else { return }
        peripheral.readValue(for: characteristic)
    }
}







extension BluetoothCentralManager: CBCentralManagerDelegate{
    nonisolated func centralManagerDidUpdateState(_ central: CBCentralManager) {
        Task { @MainActor in
            self.isPoweredOn = (central.state == .poweredOn)
            if central.state != .poweredOn{
                self.stopScan()
            }
        }
    }
    
    nonisolated func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi RSSI: NSNumber) {
        Task { @MainActor in
            let id = peripheral.identifier
            let now = Date()
            let localName = advertisementData[CBAdvertisementDataLocalNameKey] as? String
            let isConnectable = advertisementData[CBAdvertisementDataIsConnectable] as? Bool
            let manufacturerData = advertisementData[CBAdvertisementDataManufacturerDataKey] as? Data
            let name = localName ?? peripheral.name ?? "Unknown"
            let uppercasedName = name

            if uppercasedName.contains("+BeaconBtn") || uppercasedName.contains("+BeaconBTN") {
                upsertBLEIBeaconCandidate(
                    peripheral: peripheral,
                    peripheralID: id,
                    name: name,
                    localName: localName,
                    rssi: RSSI.intValue,
                    lastSeen: now,
                    isConnectable: isConnectable,
                    manufacturerData: manufacturerData
                )
            }
        }
    }
    
    nonisolated func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        Task { @MainActor in
            cbState = .connected
            self.connectedDevice.update{
                $0.cbPeripheral = peripheral
                $0.name = peripheral.name ?? "Unknown"
                $0.id = peripheral.identifier
            }
            peripheral.delegate = self
            peripheral.discoverServices(nil)
        }
    }
    
    nonisolated func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        Task { @MainActor in
            cbState = .idle
        }
    }
    
    nonisolated func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        Task { @MainActor in
            if let current = self.connectedDevice.config.cbPeripheral {
                guard current.identifier == peripheral.identifier else { return }
                cbState = .idle
                connectedDevice.resetConfig()
                connectedDevice.update { $0.cbPeripheral = nil }
            }
        }
    }
}




extension BluetoothCentralManager: CBPeripheralDelegate{
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: (any Error)?) {
        Task { @MainActor in
            guard let services = peripheral.services else { return }
            for service in services {
                peripheral.discoverCharacteristics(nil, for: service)
            }
        }
    }
    
    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: (any Error)?) {
        guard let characteristics = service.characteristics else { return }
        for characteristic in characteristics {
            let properties = characteristic.properties
            if properties.contains(.read){
                peripheral.readValue(for: characteristic)
            }
            switch characteristic.uuid{
            case CharacteristicUUID.fwVersion.uuid:
                peripheral.readValue(for: characteristic)
            case CharacteristicUUID.pincodeInput.uuid:
                guard let pin :UInt32 = self.pincode.toUInt32() else { return }
                let pinCode = withUnsafeBytes(of: pin.littleEndian) { Data($0) }
                peripheral.writeValue(pinCode, for: characteristic,type: .withResponse)
            default:
                break
            }
        }
    }
    
    func peripheral(_ peripheral: CBPeripheral, didWriteValueFor characteristic: CBCharacteristic, error: (any Error)?) {
        switch characteristic.uuid{
        case CharacteristicUUID.pincodeInput.uuid:
            break
        case CharacteristicUUID.register.uuid:
            break
        default:
            break
        }
    }
    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: (any Error)?) {
        switch characteristic.uuid{
        case CharacteristicUUID.beacon0uuid.uuid,
            CharacteristicUUID.beacon0major.uuid,
            CharacteristicUUID.beacon0minor.uuid,
            CharacteristicUUID.beacon1uuid.uuid,
            CharacteristicUUID.beacon1major.uuid,
            CharacteristicUUID.beacon1minor.uuid,
            CharacteristicUUID.beacon2uuid.uuid,
            CharacteristicUUID.beacon2major.uuid,
            CharacteristicUUID.beacon2minor.uuid,
            
            CharacteristicUUID.adInterval.uuid,
            CharacteristicUUID.bleMode.uuid,
            CharacteristicUUID.adSendTime.uuid,
            CharacteristicUUID.txPower.uuid,
            CharacteristicUUID.measuredPower.uuid,
            CharacteristicUUID.batteryThreshold.uuid:
            didUpdateValueForBeaconService.send((peripheral, characteristic, error))
        case CharacteristicUUID.bvDeviceId.uuid:
            didUpdateValueForInfoService.send((peripheral, characteristic, error))
        case CharacteristicUUID.fwVersion.uuid:
            guard let data = characteristic.value else { return }
            self.connectedDevice.update{$0.infoService.fwVersion = data.hexString}
            if data.hexString == "000000"{
                self.readAllCconfig()
            }
        default:
            break
        }
    }
}


extension BluetoothCentralManager{
    private func rebuildBLEIBeaconCandidates() {
        bleIBeaconCandidates = bleIBeaconByPeripheralID.values
            .sorted {
                if $0.lastSeen != $1.lastSeen { return $0.lastSeen > $1.lastSeen }
                return $0.rssi > $1.rssi
            }
    }

    private func upsertBLEIBeaconCandidate(
        peripheral: CBPeripheral,
        peripheralID: UUID,
        name: String,
        localName: String?,
        rssi: Int,
        lastSeen: Date,
        isConnectable: Bool?,
        manufacturerData: Data?
    ) {
        let identity = Self.parseIBeaconIdentity(from: manufacturerData)
        if var current = bleIBeaconByPeripheralID[peripheralID] {
            current.localName = localName ?? current.localName
            current.name = name
            current.rssi = rssi
            current.lastSeen = lastSeen
            current.isConnectable = isConnectable ?? current.isConnectable
            current.beaconUUID = identity?.uuid
            current.beaconMajorHex = identity?.majorHex
            current.beaconMinorHex = identity?.minorHex
            bleIBeaconByPeripheralID[peripheralID] = current
        } else {
            bleIBeaconByPeripheralID[peripheralID] = FoundBLEIBeaconCandidate(
                peripheralID: peripheralID,
                localName: localName,
                name: name,
                rssi: rssi,
                lastSeen: lastSeen,
                isConnectable: isConnectable,
                beaconUUID: identity?.uuid,
                beaconMajorHex: identity?.majorHex,
                beaconMinorHex: identity?.minorHex
            )
        }
        peripheralByUUID[peripheralID] = peripheral
        rebuildBLEIBeaconCandidates()
    }

    private static func parseIBeaconIdentity(from manufacturerData: Data?) -> (uuid: String, majorHex: String, minorHex: String)? {
        guard let manufacturerData, manufacturerData.count >= 25 else { return nil }

        let bytes = [UInt8](manufacturerData)
        guard bytes[0] == 0x4C, bytes[1] == 0x00, bytes[2] == 0x02, bytes[3] == 0x15 else {
            return nil
        }

        let uuidBytes = Array(bytes[4..<20])
        let uuidHex = uuidBytes.map { String(format: "%02X", $0) }.joined()
        let uuidPart0 = String(uuidHex.prefix(8))
        let uuidPart1 = String(uuidHex.dropFirst(8).prefix(4))
        let uuidPart2 = String(uuidHex.dropFirst(12).prefix(4))
        let uuidPart3 = String(uuidHex.dropFirst(16).prefix(4))
        let uuidPart4 = String(uuidHex.dropFirst(20).prefix(12))
        let uuid = [uuidPart0, uuidPart1, uuidPart2, uuidPart3, uuidPart4].joined(separator: "-")

        let majorHex = String(format: "%02X%02X", bytes[20], bytes[21])
        let minorHex = String(format: "%02X%02X", bytes[22], bytes[23])

        return (uuid, majorHex, minorHex)
    }
    
}
