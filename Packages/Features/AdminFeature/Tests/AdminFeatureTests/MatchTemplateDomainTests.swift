import XCTest
@testable import AdminFeature

final class MatchTemplateScheduleTests: XCTestCase {
    private var calendar: Calendar!

    override func setUp() {
        super.setUp()
        calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Mexico_City")!
    }

    private func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 0, _ min: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: h, minute: min))!
    }

    func test_nextOccurrence_keepsWeekdayAndLandsInTheFuture() {
        // Template: Tuesday 2026-11-03 09:00. Now: Monday 2026-11-23 12:00.
        let start = date(2026, 11, 3, 9)
        let now = date(2026, 11, 23, 12)

        let next = MatchTemplateSchedule.nextOccurrence(of: start, now: now, calendar: calendar)

        XCTAssertEqual(next, date(2026, 11, 24))
        XCTAssertEqual(calendar.component(.weekday, from: next), calendar.component(.weekday, from: start))
    }

    func test_nextOccurrence_todayWhenTimeStillAhead() {
        let start = date(2026, 11, 3, 20)       // Tuesday 20:00
        let now = date(2026, 11, 24, 10)        // Tuesday 10:00

        XCTAssertEqual(MatchTemplateSchedule.nextOccurrence(of: start, now: now, calendar: calendar), date(2026, 11, 24))
    }

    func test_nextOccurrence_skipsAWeekWhenTodaysTimeHasPassed() {
        let start = date(2026, 11, 3, 9)        // Tuesday 09:00
        let now = date(2026, 11, 24, 10)        // Tuesday 10:00

        XCTAssertEqual(MatchTemplateSchedule.nextOccurrence(of: start, now: now, calendar: calendar), date(2026, 12, 1))
    }

    func test_nextOccurrence_neverRepeatsTheTemplateDate() {
        // Template is still in the future: suggest the following week, not the same match again.
        let start = date(2026, 12, 8, 9)        // Tuesday
        let now = date(2026, 11, 24, 10)

        XCTAssertEqual(MatchTemplateSchedule.nextOccurrence(of: start, now: now, calendar: calendar), date(2026, 12, 15))
    }
}

final class MatchTemplateGroupingTests: XCTestCase {
    func test_groups_byField_inMostRecentOrder() {
        let templates: [MatchTemplate] = [
            .stub(id: "1", fieldId: "B", fieldName: "Beta"),
            .stub(id: "2", fieldId: "A", fieldName: "Alfa"),
            .stub(id: "3", fieldId: "B", fieldName: "Beta"),
        ]

        let groups = MatchTemplateGrouping.groups(templates)

        XCTAssertEqual(groups.map(\.fieldId), ["B", "A"])
        XCTAssertEqual(groups.first?.fieldName, "Beta")
        XCTAssertEqual(groups.first?.templates.map(\.id), ["1", "3"])
    }

    func test_groups_emptyInput() {
        XCTAssertTrue(MatchTemplateGrouping.groups([]).isEmpty)
    }
}

final class MatchTemplateFormatterTests: XCTestCase {
    func test_weekday_isCapitalizedInSpanish() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let tuesday = calendar.date(from: DateComponents(year: 2026, month: 11, day: 24, hour: 9))!

        XCTAssertEqual(MatchTemplateFormatter.weekday(tuesday, locale: Locale(identifier: "es_MX"), calendar: calendar), "Martes")
        XCTAssertEqual(MatchTemplateFormatter.time(tuesday, calendar: calendar), "09:00")
    }

    func test_price_formatsCents() {
        XCTAssertEqual(MatchTemplateFormatter.price(cents: 2_100), "$21.00")
    }
}

final class MatchTemplateDTOTests: XCTestCase {
    func test_decodesTemplateListFromContract() throws {
        let json = """
        {"status":"success","data":[{"id":"e4b8c7e0-7605-4afd-94a0-4036ea849001","fieldName":"Park Test","settings":{"fieldId":"2f83905f-62c4-4bdf-ae17-6ba5c90a91d7","supervisorId":null,"dateTime":1795370400000,"dateTimeEnd":1795374000000,"maxPlayers":12,"minPlayersRequired":8,"matchPriceInCents":2100,"discountIds":null,"status":"SCHEDULED","genderType":"MIXED","playerLevel":"ANY","teamAId":null,"teamBId":null}}]}
        """

        let response = try JSONDecoder().decode(MatchTemplateListResponseDTO.self, from: Data(json.utf8))
        let template = try XCTUnwrap(response.data.first?.toDomain())

        XCTAssertEqual(template.id, "e4b8c7e0-7605-4afd-94a0-4036ea849001")
        XCTAssertEqual(template.fieldName, "Park Test")
        XCTAssertEqual(template.settings.fieldId, "2f83905f-62c4-4bdf-ae17-6ba5c90a91d7")
        XCTAssertEqual(template.settings.start, Date(timeIntervalSince1970: 1_795_370_400))
        XCTAssertEqual(template.settings.end, Date(timeIntervalSince1970: 1_795_374_000))
        XCTAssertEqual(template.settings.priceInCents, 2_100)
        XCTAssertEqual(template.settings.discountIds, [])
        XCTAssertEqual(template.settings.gender, .mixed)
        XCTAssertEqual(template.settings.playerLevel, .any)
        XCTAssertNil(template.settings.supervisorId)
    }

    func test_createRequest_sendsTemplateIdOnlyWhenReusing() throws {
        let fromScratch = CreateMatchParams.templateTestStub(templateId: nil)
        let reused = CreateMatchParams.templateTestStub(templateId: "template-1", discountIds: ["d-1"])

        let scratchJSON = try JSONSerialization.jsonObject(with: JSONEncoder().encode(CreateMatchRequestDTO.from(fromScratch))) as? [String: Any]
        let reusedJSON = try JSONSerialization.jsonObject(with: JSONEncoder().encode(CreateMatchRequestDTO.from(reused))) as? [String: Any]

        XCTAssertNil(scratchJSON?["templateId"])
        XCTAssertEqual(reusedJSON?["templateId"] as? String, "template-1")
        XCTAssertEqual(reusedJSON?["discountIds"] as? [String], ["d-1"])
        XCTAssertEqual(reusedJSON?["status"] as? String, "SCHEDULED")
    }
}

extension CreateMatchParams {
    static func templateTestStub(templateId: String?, discountIds: [String] = []) -> CreateMatchParams {
        CreateMatchParams(
            fieldId: "field-1", fieldName: "Park Test", organizerId: "organizer-1",
            date: Date(), startTime: Date(), endTime: Date().addingTimeInterval(3_600),
            minPlayers: 8, maxPlayers: 12, priceInCents: 2_100,
            gender: .mixed, playerLevel: .any, teamAId: "a", teamBId: "b",
            templateId: templateId, discountIds: discountIds
        )
    }
}
