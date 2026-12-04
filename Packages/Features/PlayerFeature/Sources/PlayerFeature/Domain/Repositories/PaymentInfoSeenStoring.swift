import Foundation

/// Remembers whether the player has already seen the "when are you charged"
/// explainer, so it only appears on their first payment.
protocol PaymentInfoSeenStoring {
    var hasSeen: Bool { get }
    func markSeen()
}
