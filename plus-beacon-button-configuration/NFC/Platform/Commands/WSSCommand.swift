import Foundation

/// Spec command: WSS=<pin code>
/// Request example: WSS=83C2CE4F
/// Response example: TRR=0 / TRR=1 / TRR= 2
struct WSSCommand: NFCCommand {
    let pincode: String

    var commandName: String { "WSS" }

    var payload: String {
        "\(commandName)=\(pincode)"
    }
}
