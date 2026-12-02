// MARK: - Match Players Snapshot

struct MatchPlayersSnapshot {
    let teamAPlayers: [MatchPlayer]
    let teamBPlayers: [MatchPlayer]
    /// Maps playerId → reservation expiry date (only for RESERVED players).
    let reservationsByPlayerId: [String: Date]
    /// `whatsappGuests` array. `nil` when the document predates the field
    /// (keep what is shown); `[]` means the confirmed list is empty.
    let whatsappGuests: [MatchWhatsAppGuest]?

    init(
        teamAPlayers: [MatchPlayer],
        teamBPlayers: [MatchPlayer],
        reservationsByPlayerId: [String: Date],
        whatsappGuests: [MatchWhatsAppGuest]? = nil
    ) {
        self.teamAPlayers = teamAPlayers
        self.teamBPlayers = teamBPlayers
        self.reservationsByPlayerId = reservationsByPlayerId
        self.whatsappGuests = whatsappGuests
    }
}

// MARK: - Match Players Listener Protocol

protocol MatchPlayersListenerProtocol {
    func playerStream(matchId: String) -> AsyncThrowingStream<MatchPlayersSnapshot, Error>
}
