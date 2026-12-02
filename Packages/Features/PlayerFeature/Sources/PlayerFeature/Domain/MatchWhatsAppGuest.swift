import Foundation

// MARK: - MatchWhatsAppGuest

/// A spot an admin reserved for someone without an Interfut account. Shown in
/// the lineup like a player, but with no profile, MVP or stats.
/// `id` is the stable identity — names are not unique.
struct MatchWhatsAppGuest: Identifiable, Hashable {
    let id: String
    let name: String
    /// `"A"` or `"B"`.
    let team: String

    /// Presentation country for the flag on the slot (guests have no profile).
    static let displayCountry = "MX"

    /// Names the admin form stores when left blank, in each supported language.
    static let savedDefaultNames: Set<String> = ["Usuario de WhatsApp", "WhatsApp user"]

    /// Short "Guest" label for automatic names; custom names are shown as typed.
    func displayName(shortDefault: String) -> String {
        Self.savedDefaultNames.contains(name) ? shortDefault : name
    }

    /// Parses Firestore / REST entries (`{id, name, team}`), dropping malformed ones.
    static func parse(_ raw: [[String: Any]]) -> [MatchWhatsAppGuest] {
        raw.compactMap { dict in
            guard let id = dict["id"] as? String, !id.isEmpty,
                  let team = (dict["team"] as? String)?.uppercased(),
                  team == "A" || team == "B" else { return nil }
            return MatchWhatsAppGuest(id: id, name: dict["name"] as? String ?? "", team: team)
        }
    }
}

// MARK: - Card avatars

enum MatchCardAvatars {
    /// Up to `maxVisible` avatar URLs for a team on a match card: app players
    /// first, then `nil` (default avatar) for each WhatsApp guest.
    static func urls(players: [MatchPlayer], guestCount: Int, maxVisible: Int = 3) -> [String?] {
        let playerURLs = players.prefix(maxVisible).map { $0.avatarUrl }
        let guestSlots = max(0, min(guestCount, maxVisible - playerURLs.count))
        return playerURLs + Array(repeating: nil, count: guestSlots)
    }
}
