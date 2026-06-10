import Foundation
import Testing
@testable import plus_beacon_button_configuration

struct plus_beacon_button_configurationTests {

    @Test func trrResponseSuccessRemovesNullPadding() {
        let response = TRRResponse(rawValue: "0\u{0000}\u{0000}")

        #expect(response.rawValue == "0")
        #expect(response.isSuccess)
        #expect(response.result == .success)
    }

    @Test func trrResponseFailureCodesAreTyped() {
        #expect(TRRResponse(rawValue: "1").result == .unknownCommandError)
        #expect(TRRResponse(rawValue: "2").result == .pincodeOrSettingfailError)
        #expect(TRRResponse(rawValue: "9").result == .unknown("9"))
    }

    @MainActor
    @Test func tabResponseContainsDecodedConfiguration() {
        var uuidList: [UUID] = []
        let rawTAB = [
            "00000000001",
            "bb1924409e4f497d8ace7b2ba67cc2fe", "2D91", "7A3F",
            "581e31d6e7ba407ab12e949ace475485", "1C7A", "8F2C",
            "aa82ce42bfc74182b7601cca10116876", "32AF", "41B7",
            "1000", "1", "60", "2",
            "010101", "1"
        ].joined(separator: ",")

        let result = NFCResponseInterpreter().interpret(
            records: [ParsedNDEFRecord(kind: .text, value: "TAB=\(rawTAB)")],
            uuidList: &uuidList
        )

        guard case .tab(let tab) = result.commandResponse else {
            Issue.record("Expected TABResponse")
            return
        }

        #expect(tab.rawValue == rawTAB)
        #expect(tab.configuration.deviceId == "00000000001")
        #expect(tab.configuration.initStateText == "停止中")
        #expect(tab.configuration.txPower == TxPowerOption.zero)
        #expect(tab.configuration.slots[0].identity.uuid.rawValue == "bb1924409e4f497d8ace7b2ba67cc2fe")
        #expect(tab.beaconUUIDs.count == 3)
    }

}
