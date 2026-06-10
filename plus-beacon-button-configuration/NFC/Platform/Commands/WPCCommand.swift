import Foundation

/// Spec command: WPC=<pin code>
/// Request example: WPC=83C2CE4F
/// Response example: TRR=0 / TRR=1
struct WPCCommand: NFCCommand {
    let currentPincode: String
    let newPincode: String

    var commandName: String { "WPC" }

    var payload: String {
        "\(commandName)=\(newPincode),\(currentPincode)"
    }
}
