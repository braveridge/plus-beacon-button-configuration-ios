import Foundation

protocol NFCCommand {
    var commandName: String { get }
    var payload: String { get }
}
