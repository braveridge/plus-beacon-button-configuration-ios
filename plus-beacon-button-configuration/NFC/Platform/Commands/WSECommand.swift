import Foundation

/// Spec command: WSE=<pin code>
/// Request example: WSE=83C2CE4F
/// Response example: TRR=0 / TRR=1
struct WSECommand: NFCCommand {
    let pincode: String

    var commandName: String { "WSE" }

    var payload: String {
        "\(commandName)=\(pincode)"
    }
}
