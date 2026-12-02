import XCTest
@testable import PlayerFeature

final class PaymentCaptureWindowTests: XCTestCase {

    private let kickoff = Date(timeIntervalSince1970: 1_800_000_000)

    func test_init_usesBackendHours() {
        XCTAssertEqual(PaymentCaptureWindow(hours: 8).hours, 8)
    }

    func test_init_missingOrInvalidHours_fallsBack() {
        XCTAssertEqual(PaymentCaptureWindow(hours: nil).hours, PaymentCaptureWindow.fallbackHours)
        XCTAssertEqual(PaymentCaptureWindow(hours: 0).hours, PaymentCaptureWindow.fallbackHours)
        XCTAssertEqual(PaymentCaptureWindow(hours: -3).hours, PaymentCaptureWindow.fallbackHours)
    }

    func test_chargeDate_isHoursBeforeKickoff() {
        let window = PaymentCaptureWindow(hours: 6)
        XCTAssertEqual(window.chargeDate(matchStart: kickoff), kickoff.addingTimeInterval(-6 * 3600))
    }

    func test_isClosed_beforeChargeTime_isOpen() {
        let window = PaymentCaptureWindow(hours: 6)
        let now = kickoff.addingTimeInterval(-6 * 3600 - 1)
        XCTAssertFalse(window.isClosed(now: now, matchStart: kickoff))
    }

    func test_isClosed_exactlyAtChargeTime_isClosed() {
        let window = PaymentCaptureWindow(hours: 6)
        let now = kickoff.addingTimeInterval(-6 * 3600)
        XCTAssertTrue(window.isClosed(now: now, matchStart: kickoff))
    }

    func test_isClosed_honoursBackendHours() {
        let window = PaymentCaptureWindow(hours: 8)
        let sevenHoursBefore = kickoff.addingTimeInterval(-7 * 3600)
        XCTAssertTrue(window.isClosed(now: sevenHoursBefore, matchStart: kickoff))
    }
}
