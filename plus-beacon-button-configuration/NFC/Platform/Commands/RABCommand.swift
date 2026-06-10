import Foundation

/// Spec command: RAB=<pin code>
/// Request example: RAB=83C2CE4F
/// Response example:
/// TAB=<deviceid>,<uuid0>,<major0>,<minor0>,<uuid1>,<major1>,<minor1>,<uuid2>,<major2>,<minor2>,<interval>,<mode>,<time>,<power>,<version>,<initial main state>
struct RABCommand: NFCCommand {
    let pincode: String

    var commandName: String { "RAB" }

    var payload: String {
        "\(commandName)=\(pincode)"
    }
}
