import Foundation

/// Registration flow helper built on top of the `RAB` use case.
/// The flow is:
/// 1. Execute `RAB=<pincode>`
/// 2. Wait for `TAB=<deviceid>,<uuid0>,<major0>,<minor0>,<uuid1>,<major1>,<minor1>,<uuid2>,<major2>,<minor2>,<interval>,<mode>,<time>,<power>,<version>,<initial main state>
@MainActor
final class RegisterBeaconsFromNFCUseCase {
    private let repository: NFCRepository
    private let registrationStore: RegisteredBeaconStore

    init(repository: NFCRepository, registrationStore: RegisteredBeaconStore) {
        self.repository = repository
        self.registrationStore = registrationStore
    }

    func beginRead(pincode: String) {
        repository.execute(RABCommand(pincode: pincode))
    }

    func commitLatestReadToRegistrations() {
        let slots = repository.currentConfiguration().slots
        registrationStore.replace(with: slots)
    }
}
