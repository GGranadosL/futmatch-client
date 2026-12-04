import Foundation

protocol AdminMatchRepositoryProtocol {
    func fetchMatches() async throws -> [AdminMatch]
    func createMatch(_ params: CreateMatchParams) async throws -> AdminMatch
    func updateMatch(_ params: UpdateMatchParams) async throws -> AdminMatch
    func cancelMatch(matchId: String, reason: String) async throws
    func completeMatch(params: CompleteMatchParams) async throws
    func fetchMatchDetail(matchId: String) async throws -> AdminMatchDetailSnapshot
    func rebalanceTeams(matchId: String, assignments: [(userId: String, team: String)]) async throws
    func addWhatsAppGuest(matchId: String, name: String, team: String) async throws
    func removeWhatsAppGuest(matchId: String, guestId: String) async throws
    func fetchMatchTemplates() async throws -> [MatchTemplate]
    /// Returns `false` when no template of the caller had that id.
    func deleteMatchTemplate(templateId: String) async throws -> Bool
}
