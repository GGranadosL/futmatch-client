import Foundation
@testable import AdminFeature

extension MatchTemplate {
    static func stub(
        id: String = "template-1",
        fieldId: String = "field-1",
        fieldName: String = "Park Test",
        start: Date = Date(timeIntervalSince1970: 1_795_370_400),
        durationMinutes: Int = 60,
        maxPlayers: Int = 12,
        minPlayersRequired: Int = 8,
        priceInCents: Int = 2_100,
        supervisorId: String? = "organizer-1",
        teamAId: String? = "team-a",
        teamBId: String? = "team-b",
        discountIds: [String] = []
    ) -> MatchTemplate {
        MatchTemplate(
            id: id,
            fieldName: fieldName,
            settings: MatchTemplateSettings(
                fieldId: fieldId,
                supervisorId: supervisorId,
                start: start,
                end: start.addingTimeInterval(TimeInterval(durationMinutes * 60)),
                maxPlayers: maxPlayers,
                minPlayersRequired: minPlayersRequired,
                priceInCents: priceInCents,
                discountIds: discountIds,
                gender: .femaleOnly,
                playerLevel: .advanced,
                teamAId: teamAId,
                teamBId: teamBId
            )
        )
    }
}

extension PricingOption {
    static func stub(priceInCents: Int, minimumPlayersToStart: Int, isViable: Bool = true) -> PricingOption {
        let breakdown = PricingBreakdown(
            players: minimumPlayersToStart, grossRevenueInCents: 0, stripeFixedFeeInCents: 0,
            stripePercentFeeInCents: 0, totalStripeFeesInCents: 0, netRevenueInCents: 0,
            fieldCostInCents: 0, organizerFeeInCents: 0, targetProfitInCents: 0, estimatedProfitInCents: 0
        )
        return PricingOption(
            pricePerPlayerInCents: priceInCents,
            breakEvenPlayersRequired: minimumPlayersToStart,
            minimumPlayersToStart: minimumPlayersToStart,
            estimatedProfitAtMinimumPlayersInCents: 0,
            estimatedProfitAtFullCapacityInCents: 0,
            isViable: isViable,
            isRecommended: false,
            label: .suggested,
            breakdownAtMinimumPlayersToStart: breakdown,
            breakdownAtFullCapacity: breakdown
        )
    }
}

final class MockFetchMatchTemplatesUseCase: FetchMatchTemplatesUseCaseProtocol {
    var result: Result<[MatchTemplate], Error> = .success([])
    private(set) var callCount = 0
    func execute() async throws -> [MatchTemplate] {
        callCount += 1
        return try result.get()
    }
}

final class MockDeleteMatchTemplateUseCase: DeleteMatchTemplateUseCaseProtocol {
    var result: Result<Bool, Error> = .success(true)
    private(set) var deletedIds: [String] = []
    func execute(templateId: String) async throws -> Bool {
        deletedIds.append(templateId)
        return try result.get()
    }
}

final class MockCreateMatchUseCase: CreateMatchUseCaseProtocol {
    var result: Result<AdminMatch, Error> = .success(.stub())
    private(set) var lastParams: CreateMatchParams?
    func execute(_ params: CreateMatchParams) async throws -> AdminMatch {
        lastParams = params
        return try result.get()
    }
}

final class StubFetchFieldIdNamesUseCase: FetchFieldIdNamesUseCaseProtocol {
    var fields: [FieldIdName] = []
    func execute() async throws -> [FieldIdName] { fields }
}

final class StubFetchOrganizersUseCase: FetchOrganizersUseCaseProtocol {
    var organizers: [Organizer] = []
    func execute() async throws -> [Organizer] { organizers }
}

final class StubFetchTeamCatalogUseCase: FetchTeamCatalogUseCaseProtocol {
    var teams: [TeamVisualCatalogItem] = []
    func execute(forceRefresh: Bool) async throws -> [TeamVisualCatalogItem] { teams }
}

final class UnusedFetchPricingEstimateUseCase: FetchPricingEstimateUseCaseProtocol {
    func execute(fieldId: String, maxPlayers: Int) async throws -> PricingEstimate { throw TestError.boom }
}

final class UnusedFetchCustomPricingUseCase: FetchCustomPricingUseCaseProtocol {
    func execute(fieldId: String, maxPlayers: Int, priceInCents: Int) async throws -> PricingOption {
        throw TestError.boom
    }
}
