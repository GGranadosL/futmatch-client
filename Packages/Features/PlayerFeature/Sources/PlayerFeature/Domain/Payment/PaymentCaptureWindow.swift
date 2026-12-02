import Foundation

// MARK: - Payment Capture Window

/// The hours before kick-off at which the held amount is actually charged.
///
/// Outside the window the player's card is only authorized (a hold) and leaving
/// releases it. Inside it the charge is real and the player can no longer leave:
/// their money comes back only if the match is cancelled. The backend owns the
/// number (`MATCH_PAYMENT_CAPTURE_WINDOW_HOURS`); this type is the single place
/// the app decides which side of it a match is on.
struct PaymentCaptureWindow: Equatable {
    /// Used when the backend response doesn't carry the window yet.
    static let fallbackHours = 6

    let hours: Int

    /// `hours` from the backend; `nil` or a non-positive value falls back.
    init(hours: Int?) {
        if let hours, hours > 0 {
            self.hours = hours
        } else {
            self.hours = Self.fallbackHours
        }
    }

    /// When the hold turns into a real charge.
    func chargeDate(matchStart: Date) -> Date {
        matchStart.addingTimeInterval(-TimeInterval(hours) * 3600)
    }

    /// `true` once the charge time has been reached (inclusive), i.e. leaving is closed.
    func isClosed(now: Date, matchStart: Date) -> Bool {
        now >= chargeDate(matchStart: matchStart)
    }
}
