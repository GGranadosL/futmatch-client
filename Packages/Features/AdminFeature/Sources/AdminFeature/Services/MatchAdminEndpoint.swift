import Foundation
import NetworkFramework

// MARK: - MatchAdminEndpoint

enum MatchAdminEndpoint: APIEndpoint {
    /// `GET /match/admin/matches`
    case fetchAll
    /// `GET /match/admin/matches/{fieldId}`
    case fetchByField(fieldId: String)
    /// `POST /match/admin/create`
    case create
    /// `PUT /match/admin/update/{matchId}`
    case update(matchId: String)
    /// `PATCH /match/admin/cancel/{matchId}`
    case cancel(matchId: String)
    /// `POST /match/admin/{matchId}/complete`
    case complete(matchId: String)
    /// `GET /match/{matchId}`
    case fetchDetail(matchId: String)
    /// `POST /match/admin/{matchId}/rebalance-teams`
    case rebalanceTeams(matchId: String)
    /// `POST /match/admin/{matchId}/whatsapp-guests`
    case addWhatsAppGuest(matchId: String)
    /// `DELETE /match/admin/{matchId}/whatsapp-guests/{guestId}`
    case removeWhatsAppGuest(matchId: String, guestId: String)
    /// `GET /match/admin/templates`
    case fetchTemplates
    /// `DELETE /match/admin/templates/{templateId}`
    case deleteTemplate(templateId: String)

    var path: String {
        switch self {
        case .fetchAll:
            return "/match/admin/matches"
        case let .fetchByField(fieldId):
            return "/match/admin/matches/\(fieldId)"
        case .create:
            return "/match/admin/create"
        case let .update(matchId):
            return "/match/admin/update/\(matchId)"
        case let .cancel(matchId):
            return "/match/admin/cancel/\(matchId)"
        case let .complete(matchId):
            return "/match/admin/\(matchId)/complete"
        case let .fetchDetail(matchId):
            return "/match/\(matchId)"
        case let .rebalanceTeams(matchId):
            return "/match/admin/\(matchId)/rebalance-teams"
        case let .addWhatsAppGuest(matchId):
            return "/match/admin/\(matchId)/whatsapp-guests"
        case let .removeWhatsAppGuest(matchId, guestId):
            return "/match/admin/\(matchId)/whatsapp-guests/\(guestId)"
        case .fetchTemplates:
            return "/match/admin/templates"
        case let .deleteTemplate(templateId):
            return "/match/admin/templates/\(templateId)"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .fetchAll, .fetchByField, .fetchDetail, .fetchTemplates:
            return .get
        case .create, .complete, .rebalanceTeams, .addWhatsAppGuest:
            return .post
        case .update:
            return .put
        case .cancel:
            return .patch
        case .removeWhatsAppGuest, .deleteTemplate:
            return .delete
        }
    }
}
