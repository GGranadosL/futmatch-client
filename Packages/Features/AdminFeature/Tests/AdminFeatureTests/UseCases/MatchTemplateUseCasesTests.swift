import XCTest
@testable import AdminFeature

final class MatchTemplateUseCasesTests: XCTestCase {
    func test_fetch_returnsRepositoryTemplates() async throws {
        let repo = MockAdminMatchRepository()
        repo.fetchMatchTemplatesResult = .success([.stub(id: "1"), .stub(id: "2")])

        let result = try await FetchMatchTemplatesUseCase(repository: repo).execute()

        XCTAssertEqual(result.map(\.id), ["1", "2"])
        XCTAssertEqual(repo.fetchMatchTemplatesCallCount, 1)
    }

    func test_fetch_propagatesErrors() async {
        let repo = MockAdminMatchRepository()
        repo.fetchMatchTemplatesResult = .failure(TestError.boom)

        do {
            _ = try await FetchMatchTemplatesUseCase(repository: repo).execute()
            XCTFail("Expected error")
        } catch {
            XCTAssertEqual(error as? TestError, .boom)
        }
    }

    func test_delete_forwardsIdAndResult() async throws {
        let repo = MockAdminMatchRepository()
        repo.deleteMatchTemplateResult = .success(false)

        let deleted = try await DeleteMatchTemplateUseCase(repository: repo).execute(templateId: "template-9")

        XCTAssertFalse(deleted)
        XCTAssertEqual(repo.deletedTemplateIds, ["template-9"])
    }
}
