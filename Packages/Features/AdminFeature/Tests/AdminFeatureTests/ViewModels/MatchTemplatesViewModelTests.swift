import XCTest
@testable import AdminFeature

@MainActor
final class MatchTemplatesViewModelTests: XCTestCase {
    private var fetch: MockFetchMatchTemplatesUseCase!
    private var delete: MockDeleteMatchTemplateUseCase!
    private var sut: MatchTemplatesViewModel!

    override func setUp() async throws {
        fetch = MockFetchMatchTemplatesUseCase()
        delete = MockDeleteMatchTemplateUseCase()
        sut = MatchTemplatesViewModel(fetchTemplatesUseCase: fetch, deleteTemplateUseCase: delete)
    }

    private let templates: [MatchTemplate] = [
        .stub(id: "1", fieldId: "A", fieldName: "Alfa"),
        .stub(id: "2", fieldId: "B", fieldName: "Beta"),
        .stub(id: "3", fieldId: "A", fieldName: "Alfa"),
    ]

    func test_load_success_expandsMostRecentField() async {
        fetch.result = .success(templates)

        await sut.load()

        XCTAssertEqual(sut.state, .loaded(templates))
        XCTAssertEqual(sut.groups.map(\.fieldId), ["A", "B"])
        XCTAssertEqual(sut.expandedFieldId, "A")
    }

    func test_load_empty() async {
        await sut.load()

        XCTAssertEqual(sut.state, .loaded([]))
        XCTAssertNil(sut.expandedFieldId)
    }

    func test_load_failure_withoutData_showsFailed() async {
        fetch.result = .failure(TestError.boom)

        await sut.load()

        guard case .failed = sut.state else { return XCTFail("Expected failed, got \(sut.state)") }
    }

    func test_reload_failure_keepsLoadedList() async {
        fetch.result = .success(templates)
        await sut.load()
        fetch.result = .failure(TestError.boom)

        await sut.load()

        XCTAssertEqual(sut.state, .loaded(templates))
    }

    func test_toggle_keepsOnlyOneGroupOpen() async {
        fetch.result = .success(templates)
        await sut.load()

        sut.toggle(fieldId: "B")
        XCTAssertTrue(sut.isExpanded("B"))
        XCTAssertFalse(sut.isExpanded("A"))

        sut.toggle(fieldId: "B")
        XCTAssertNil(sut.expandedFieldId)
    }

    func test_confirmDeletion_removesRowAndKeepsGroup() async {
        fetch.result = .success(templates)
        await sut.load()

        sut.requestDeletion(templates[0])
        await sut.confirmDeletion()

        XCTAssertEqual(delete.deletedIds, ["1"])
        XCTAssertEqual(sut.templates.map(\.id), ["2", "3"])
        XCTAssertEqual(sut.expandedFieldId, "A")
        XCTAssertNil(sut.pendingDeletion)
        XCTAssertTrue(sut.didDelete)
        XCTAssertFalse(sut.isDeleting)
    }

    func test_confirmDeletion_ofLastInExpandedGroup_expandsNextGroup() async {
        fetch.result = .success([.stub(id: "1", fieldId: "A"), .stub(id: "2", fieldId: "B")])
        await sut.load()

        sut.requestDeletion(sut.templates[0])
        await sut.confirmDeletion()

        XCTAssertEqual(sut.groups.map(\.fieldId), ["B"])
        XCTAssertEqual(sut.expandedFieldId, "B")
    }

    func test_confirmDeletion_whenServerHadNoRow_stillRemovesIt() async {
        fetch.result = .success(templates)
        await sut.load()
        delete.result = .success(false)

        sut.requestDeletion(templates[1])
        await sut.confirmDeletion()

        XCTAssertFalse(sut.templates.contains { $0.id == "2" })
    }

    func test_confirmDeletion_failure_keepsStateForRetry() async {
        fetch.result = .success(templates)
        await sut.load()
        delete.result = .failure(TestError.boom)

        sut.requestDeletion(templates[0])
        await sut.confirmDeletion()

        XCTAssertEqual(sut.templates, templates)
        XCTAssertEqual(sut.pendingDeletion, templates[0])
        XCTAssertNotNil(sut.deleteErrorMessage)
        XCTAssertFalse(sut.didDelete)
    }

    func test_cancelDeletion_clearsPending() async {
        fetch.result = .success(templates)
        await sut.load()

        sut.requestDeletion(templates[0])
        sut.cancelDeletion()

        XCTAssertNil(sut.pendingDeletion)
        XCTAssertTrue(delete.deletedIds.isEmpty)
    }
}
