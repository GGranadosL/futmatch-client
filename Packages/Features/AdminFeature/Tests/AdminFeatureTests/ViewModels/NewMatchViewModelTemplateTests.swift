import XCTest
@testable import AdminFeature

@MainActor
final class NewMatchViewModelTemplateTests: XCTestCase {
    private var createMatch: MockCreateMatchUseCase!
    private var fields: StubFetchFieldIdNamesUseCase!
    private var organizers: StubFetchOrganizersUseCase!
    private var teams: StubFetchTeamCatalogUseCase!
    private var calendar: Calendar!

    override func setUp() async throws {
        createMatch = MockCreateMatchUseCase()
        fields = StubFetchFieldIdNamesUseCase()
        fields.fields = [.stub(id: "other"), .stub(id: "field-1", name: "Park Test", maxPlayersAllowed: 14)]
        organizers = StubFetchOrganizersUseCase()
        organizers.organizers = [
            Organizer(id: "organizer-0", name: "Ana", lastName: "A"),
            Organizer(id: "organizer-1", name: "Beto", lastName: "B"),
        ]
        teams = StubFetchTeamCatalogUseCase()
        teams.teams = [.stub(id: "team-a", name: "A"), .stub(id: "team-b", name: "B"), .stub(id: "team-c", name: "C")]
        calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Mexico_City")!
    }

    private func makeSUT(template: MatchTemplate?, now: Date = Date()) -> NewMatchViewModel {
        NewMatchViewModel(
            template: template,
            now: now,
            calendar: calendar,
            createMatchUseCase: createMatch,
            fetchFieldIdNamesUseCase: fields,
            fetchOrganizersUseCase: organizers,
            fetchTeamCatalogUseCase: teams,
            fetchPricingEstimateUseCase: UnusedFetchPricingEstimateUseCase(),
            fetchCustomPricingUseCase: UnusedFetchCustomPricingUseCase()
        )
    }

    private func loadCatalogs(_ sut: NewMatchViewModel) async {
        await sut.loadFields()
        await sut.loadOrganizers()
        await sut.loadTeams()
    }

    func test_template_prefillsFormWithSuggestedDate() async {
        // Tuesday 2026-11-03 09:00 local, reviewed on Monday 2026-11-23.
        let start = calendar.date(from: DateComponents(year: 2026, month: 11, day: 3, hour: 9))!
        let now = calendar.date(from: DateComponents(year: 2026, month: 11, day: 23, hour: 12))!
        let sut = makeSUT(template: .stub(start: start), now: now)

        await loadCatalogs(sut)

        XCTAssertTrue(sut.isReviewingTemplate)
        XCTAssertEqual(sut.selectedField?.id, "field-1")
        XCTAssertEqual(sut.selectedOrganizer?.id, "organizer-1")
        XCTAssertEqual(sut.selectedTeamA?.id, "team-a")
        XCTAssertEqual(sut.selectedTeamB?.id, "team-b")
        XCTAssertEqual(sut.maxPlayersText, "12")
        XCTAssertEqual(sut.selectedGender, .femaleOnly)
        XCTAssertEqual(sut.selectedLevel, .advanced)
        XCTAssertEqual(sut.date, calendar.date(from: DateComponents(year: 2026, month: 11, day: 24)))
        XCTAssertEqual(sut.startTime, start)
        XCTAssertEqual(sut.preferredPriceInCents, 2_100)
    }

    func test_template_missingField_staysUnselected() async {
        let sut = makeSUT(template: .stub(fieldId: "deleted-field"))

        await sut.loadFields()

        XCTAssertNil(sut.selectedField)
    }

    func test_fromScratch_leavesFormEmpty() async {
        let sut = makeSUT(template: nil)

        await loadCatalogs(sut)

        XCTAssertFalse(sut.isReviewingTemplate)
        XCTAssertNil(sut.selectedField)
        XCTAssertNil(sut.selectedOrganizer)
        XCTAssertEqual(sut.maxPlayersText, "")
        XCTAssertNil(sut.preferredPriceInCents)
    }

    func test_save_sendsTemplateIdAndKeepsSavedMinimum() async {
        let sut = makeSUT(template: .stub(minPlayersRequired: 8, priceInCents: 2_100, discountIds: ["d-1"]))
        await loadCatalogs(sut)
        sut.selectedPricingOption = .stub(priceInCents: 2_100, minimumPlayersToStart: 6)

        await sut.save()

        XCTAssertEqual(createMatch.lastParams?.templateId, "template-1")
        XCTAssertEqual(createMatch.lastParams?.discountIds, ["d-1"])
        XCTAssertEqual(createMatch.lastParams?.minPlayers, 8)
        XCTAssertNotNil(sut.createdMatch)
    }

    func test_minimumPlayers_usesOptionWhenPriceChanged() async {
        let sut = makeSUT(template: .stub(minPlayersRequired: 8, priceInCents: 2_100))
        await loadCatalogs(sut)

        XCTAssertEqual(sut.minimumPlayers(for: .stub(priceInCents: 2_500, minimumPlayersToStart: 6)), 6)
    }

    func test_minimumPlayers_usesOptionWhenSavedMinimumIsBelowIt() async {
        let sut = makeSUT(template: .stub(minPlayersRequired: 8, priceInCents: 2_100))
        await loadCatalogs(sut)

        XCTAssertEqual(sut.minimumPlayers(for: .stub(priceInCents: 2_100, minimumPlayersToStart: 10)), 10)
    }

    func test_minimumPlayers_usesOptionWhenCapacityChanged() async {
        let sut = makeSUT(template: .stub(maxPlayers: 12, minPlayersRequired: 8, priceInCents: 2_100))
        await loadCatalogs(sut)
        sut.maxPlayersText = "14"

        XCTAssertEqual(sut.minimumPlayers(for: .stub(priceInCents: 2_100, minimumPlayersToStart: 6)), 6)
    }

    func test_save_fromScratch_sendsNoTemplateId() async {
        let sut = makeSUT(template: nil)
        await loadCatalogs(sut)
        sut.selectedField = fields.fields[1]
        sut.selectedOrganizer = organizers.organizers[0]
        sut.selectedTeamA = teams.teams[0]
        sut.selectedTeamB = teams.teams[1]
        sut.selectedGender = .mixed
        sut.selectedLevel = .any
        sut.maxPlayersText = "10"
        sut.startTime = Date()
        sut.endTime = Date().addingTimeInterval(3_600)
        sut.selectedPricingOption = .stub(priceInCents: 2_000, minimumPlayersToStart: 6)

        await sut.save()

        XCTAssertNil(createMatch.lastParams?.templateId)
        XCTAssertEqual(createMatch.lastParams?.discountIds, [])
        XCTAssertEqual(createMatch.lastParams?.minPlayers, 6)
    }
}
