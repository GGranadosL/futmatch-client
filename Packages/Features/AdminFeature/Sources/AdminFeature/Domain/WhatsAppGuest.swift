import FMDesignSystem
import Foundation
import NetworkFramework

// MARK: - WhatsAppGuest

/// A spot an admin reserved by hand for someone without an Interfut account
/// (typically coordinated over WhatsApp). Guests take a real slot but are not
/// app players: no profile, payment, MVP, goals or stats.
///
/// `id` is the stable identity — two guests may share the same name.
struct WhatsAppGuest: Identifiable, Hashable {
    let id: String
    let name: String
    /// `"A"` or `"B"`.
    let team: String

    /// Country shown on the lineup slot. Guests have no profile, so the
    /// presentation value is fixed (same as Android).
    static let displayCountry = "MX"

    /// Names the add-guest form stores when the field is left blank, in each
    /// supported language. They are shown as the short "Guest" label.
    static let savedDefaultNames: Set<String> = ["Usuario de WhatsApp", "WhatsApp user"]

    static let maxNameLength = 80

    /// Short label for automatic names; custom names are shown as typed.
    func displayName(shortDefault: String) -> String {
        Self.savedDefaultNames.contains(name) ? shortDefault : name
    }

    /// Flag emoji for `displayCountry`.
    var countryFlag: String? { CountryFlag.emoji(for: Self.displayCountry) }
}

// MARK: - Guest change errors

/// User-facing outcome of a failed add/remove, decided from the backend error.
enum WhatsAppGuestChangeError: Equatable {
    /// `409` with `MATCH_FULL` / `MATCH_TEAM_FULL`: someone else took the spot.
    case slotTaken
    /// Any other failure (404, malformed body, network…).
    case generic

    static func from(_ error: Error) -> WhatsAppGuestChangeError {
        guard error.apiStatusCode == 409 else { return .generic }
        switch error.apiErrorCode {
        case "MATCH_FULL", "MATCH_TEAM_FULL": return .slotTaken
        default: return .generic
        }
    }
}
