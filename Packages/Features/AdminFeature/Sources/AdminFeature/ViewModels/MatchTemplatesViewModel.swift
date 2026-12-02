import Foundation

/// State for the "Crear partido" entry screen: create from scratch or reuse a
/// saved template, grouped by field with a single expanded group.
@MainActor
public final class MatchTemplatesViewModel: ObservableObject {

    public enum State: Equatable {
        case loading
        case failed(String)
        case loaded([MatchTemplate])
    }

    @Published public private(set) var state: State = .loading
    @Published public private(set) var expandedFieldId: String?

    // MARK: Deletion

    @Published public private(set) var pendingDeletion: MatchTemplate?
    @Published public private(set) var isDeleting = false
    @Published public var deleteErrorMessage: String?
    /// Flips to `true` after each successful deletion; the view resets it once
    /// it has shown the toast.
    @Published public var didDelete = false

    private let fetchTemplatesUseCase: FetchMatchTemplatesUseCaseProtocol
    private let deleteTemplateUseCase: DeleteMatchTemplateUseCaseProtocol

    init(
        fetchTemplatesUseCase: FetchMatchTemplatesUseCaseProtocol,
        deleteTemplateUseCase: DeleteMatchTemplateUseCaseProtocol
    ) {
        self.fetchTemplatesUseCase = fetchTemplatesUseCase
        self.deleteTemplateUseCase = deleteTemplateUseCase
    }

    // MARK: - Derived

    public var templates: [MatchTemplate] {
        if case let .loaded(templates) = state { return templates }
        return []
    }

    public var groups: [MatchTemplateFieldGroup] {
        MatchTemplateGrouping.groups(templates)
    }

    public func isExpanded(_ fieldId: String) -> Bool {
        expandedFieldId == fieldId
    }

    // MARK: - Load

    /// Shows the loading state only when nothing is loaded yet; otherwise the
    /// current list stays on screen while it refreshes, and a failed refresh
    /// keeps it.
    public func load() async {
        let hadData = !templates.isEmpty
        if !hadData { state = .loading }
        do {
            let loaded = try await fetchTemplatesUseCase.execute()
            state = .loaded(loaded)
            let fieldIds = Set(loaded.map(\.settings.fieldId))
            if expandedFieldId == nil || !fieldIds.contains(expandedFieldId ?? "") {
                expandedFieldId = MatchTemplateGrouping.groups(loaded).first?.fieldId
            }
        } catch {
            if !hadData { state = .failed(error.localizedDescription) }
        }
    }

    // MARK: - Expansion

    /// Only one field group is open at a time; tapping the open one closes it.
    public func toggle(fieldId: String) {
        expandedFieldId = expandedFieldId == fieldId ? nil : fieldId
    }

    // MARK: - Deletion

    public func requestDeletion(_ template: MatchTemplate) {
        guard !isDeleting else { return }
        deleteErrorMessage = nil
        pendingDeletion = template
    }

    public func cancelDeletion() {
        guard !isDeleting else { return }
        pendingDeletion = nil
    }

    public func confirmDeletion() async {
        guard let template = pendingDeletion, !isDeleting else { return }
        isDeleting = true
        deleteErrorMessage = nil
        do {
            // `false` means the server no longer had it: the row is gone either way.
            try await deleteTemplateUseCase.execute(templateId: template.id)
            remove(template)
            pendingDeletion = nil
            didDelete = true
        } catch {
            deleteErrorMessage = error.localizedDescription
        }
        isDeleting = false
    }

    private func remove(_ template: MatchTemplate) {
        let remaining = templates.filter { $0.id != template.id }
        state = .loaded(remaining)
        if let expanded = expandedFieldId, !remaining.contains(where: { $0.settings.fieldId == expanded }) {
            expandedFieldId = MatchTemplateGrouping.groups(remaining).first?.fieldId
        }
    }
}
