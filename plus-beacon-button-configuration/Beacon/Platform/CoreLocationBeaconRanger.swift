import Foundation
import CoreLocation
import SwiftUI
import Combine

@MainActor
final class CoreLocationBeaconRanger: NSObject, ObservableObject{
    static let shared = CoreLocationBeaconRanger()
    
    private let store: NFCBeaconStore = .shared
    
    @Published private(set) var beacons: [DiscoveredIBeacon] = []
    private let manager = CLLocationManager()
    @Published private(set) var authorization: CLAuthorizationStatus = .notDetermined
    private var constraints: [CLBeaconIdentityConstraint] = []
    
    @Published private(set) var isRanning: Bool = false
    
    @Published var advInterval: TimeInterval = 1.0
    let window: TimeInterval = 10.0
    @Published private(set) var receivedInWindow: Int = 0
    @Published private(set) var expectedInWindow: Int = 0
    @Published private(set) var lossRate: Double = 0
    @Published private(set) var getRate: Double = 0
    private var timestamps: [TimeInterval] = []
    
    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        authorization = manager.authorizationStatus
    }
    
    func requestPermissionIfNeeded(){
        let status = manager.authorizationStatus
        authorization = status
        guard status == .notDetermined else { return }
        manager.requestWhenInUseAuthorization()
    }
    
    func refresh(uuids: [UUID]){
        stop()
        beacons.removeAll()
        guard !uuids.isEmpty else { return }
        startRanging(uuids: uuids)
    }
    
    func startRanging(uuids: [UUID]){
        requestPermissionIfNeeded()
        guard !uuids.isEmpty else {
            stop()
            beacons.removeAll()
            return
        }
        constraints = uuids.map { CLBeaconIdentityConstraint(uuid: $0) }
        guard CLLocationManager.isRangingAvailable() else {
            return
        }
        beacons.removeAll()
        for c in constraints {
            manager.startRangingBeacons(satisfying: c)
        }
        isRanning = true
    }
    
    func stop(){
        for c in constraints {
            manager.stopRangingBeacons(satisfying: c)
        }
        isRanning = false
    }
    
    private func upsert(_ newItems: [DiscoveredIBeacon]) {
        var dict = Dictionary(uniqueKeysWithValues: beacons.map { ($0.id, $0) })

        for b in newItems {
            dict[b.id] = b
        }

        beacons = dict.values.sorted {
            if $0.lastSeen != $1.lastSeen { return $0.lastSeen > $1.lastSeen }
            return $0.rssi > $1.rssi
        }
    
    }
    
    private func appendEventNow(){
        let now = CFAbsoluteTimeGetCurrent()
        timestamps.append(now)
        let cutoff = now - window
        if let firstValidIndex = timestamps.firstIndex(where: { $0 >= cutoff }) {
            if firstValidIndex > 0 { timestamps.removeFirst(firstValidIndex) }
        }else{
            timestamps.removeAll()
        }
        recalc()
    }
    
    private func recalc(){
        advInterval = (Double(store.state.setting.interval) ?? 1000) * 0.001
        receivedInWindow = timestamps.count
        expectedInWindow = max(1, Int(floor(window / advInterval)))
        let _lossRate = max(0, 1.0 - Double(receivedInWindow) / Double(expectedInWindow))
        lossRate = _lossRate * 100
        let _getRate = (1.0 - _lossRate) * 100
        getRate = _getRate
    }
    
}



extension CoreLocationBeaconRanger: CLLocationManagerDelegate{
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            self.authorization = manager.authorizationStatus
            guard !self.constraints.isEmpty else { return }
            switch manager.authorizationStatus {
            case .authorizedAlways, .authorizedWhenInUse:
                if !self.isRanning {
                    self.startRanging(uuids: self.constraints.map(\.uuid))
                }
            default:
                self.stop()
            }
        }
    }
    
    
    func locationManager(_ manager: CLLocationManager,
                         didRange beacons: [CLBeacon],
                         satisfying constraint: CLBeaconIdentityConstraint) {
        let now = Date()
        self.appendEventNow()
        
        let mapped: [DiscoveredIBeacon] = beacons.map {
            DiscoveredIBeacon(
                uuid: $0.uuid,
                major: $0.major.uint16Value.binaryString,
                minor: $0.minor.uint16Value.binaryString,
                rssi: $0.rssi,
                proximity: $0.proximity,
                accuracy: $0.accuracy,
                lastSeen: now,
                lossRate: lossRate,
                batteryAlarm: self.battery(major: $0.major.uint16Value.binaryString),
                longPress: self.longPress(major: $0.major.uint16Value.binaryString)
            )
        }
        
        
        Task { @MainActor in
            self.upsert(mapped)
        }
    }
    
    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in
            
        }
    }
    
    
    func battery(major: String) -> Bool {
        let battery = major.char(at: 0)
        switch battery {
        case "0":
            return false
        case "1":
            return true
        default:
            return false
        }
    }

    func longPress(major: String) -> Bool {
        let longPress = major.char(at: 1)
        switch longPress {
        case "0":
            return false
        case "1":
            return true
        default:
            return false
        }
    }
}
