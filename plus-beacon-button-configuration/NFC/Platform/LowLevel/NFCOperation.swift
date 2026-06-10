import Foundation

enum NFCOperation: Equatable{
    case idle
    case reading
    case command(payload: String)
    
    var alerttMessage: String{
        switch self{
        case .idle, .reading, .command:
            return "BeaconをiPhoneを近づけてください"
        }
    }
    
    var requiresWriteThenReadback: Bool{
        switch self{
        case .command:
            return true
        case .idle, .reading:
            return false
        }
    }
}
