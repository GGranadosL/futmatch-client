import SwiftUI
import CoreData
import FMDesignSystem

// MARK: - MatchTemplatesView

/// "Crear partido" entry for admins: create from scratch, or reuse a saved
/// match configuration grouped by field.
struct MatchTemplatesView: View {
    @StateObject private var viewModel: MatchTemplatesViewModel
    @Environment(\.managedObjectContext) private var context

    private let factory: AdminDependencyFactory
    private let onCreated: (() -> Void)?

    @State private var showForm = false
    @State private var formTemplate: MatchTemplate?

    @State private var showDeletedToast = false
    @State private var showErrorToast = false
    @State private var errorToastMessage = ""

    init(
        viewModel: @autoclosure @escaping () -> MatchTemplatesViewModel,
        factory: AdminDependencyFactory,
        onCreated: (() -> Void)? = nil
    ) {
        _viewModel = StateObject(wrappedValue: viewModel())
        self.factory = factory
        self.onCreated = onCreated
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    createFromScratchButton
                    content
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 24)
            }
            .refreshable { await viewModel.load() }

            if let template = viewModel.pendingDeletion {
                FMConfirmationAlert(
                    icon: "trash.fill",
                    iconColor: FMColors.error,
                    iconBackgroundColor: FMColors.error.opacity(0.15),
                    title: L10n.MatchTemplates.deleteTitle,
                    message: L10n.MatchTemplates.deleteMessage(
                        fieldName: template.fieldName,
                        schedule: schedule(for: template)
                    ),
                    primaryButtonTitle: L10n.MatchTemplates.deleteConfirm,
                    primaryButtonColor: FMColors.error,
                    secondaryButtonTitle: L10n.Common.cancel,
                    isLoading: viewModel.isDeleting,
                    onPrimaryAction: { Task { await viewModel.confirmDeletion() } },
                    onSecondaryAction: { viewModel.cancelDeletion() }
                )
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: viewModel.pendingDeletion)
        .background(FMColors.background.ignoresSafeArea())
        .toolbar {
            ToolbarItem(placement: .principal) {
                AdminNavTitle(title: L10n.MatchTemplates.title)
            }
        }
        .navigationDestination(isPresented: $showForm) {
            NewMatchView(
                viewModel: factory.makeNewMatchViewModel(context: context, template: formTemplate),
                onCreated: onCreated
            )
        }
        .task { await viewModel.load() }
        .onChange(of: showForm) { isShowing in
            // Back from the form without publishing: pick up templates that may
            // have changed meanwhile, silently.
            if !isShowing { Task { await viewModel.load() } }
        }
        .onChange(of: viewModel.didDelete) { deleted in
            guard deleted else { return }
            viewModel.didDelete = false
            showDeletedToast = true
        }
        .onChange(of: viewModel.deleteErrorMessage) { error in
            guard let error else { return }
            errorToastMessage = error
            showErrorToast = true
        }
        .fmToast(L10n.MatchTemplates.deleted, isPresented: $showDeletedToast, style: .success)
        .fmToast(errorToastMessage, isPresented: $showErrorToast, style: .error)
    }

    // MARK: - Create from scratch

    private var createFromScratchButton: some View {
        Button {
            open(nil)
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .semibold))
                Text(L10n.MatchTemplates.createFromScratch)
                    .font(FMTypography.button)
            }
            .foregroundColor(FMColors.onPrimary)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(Capsule().fill(FMColors.primary))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Content

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            MatchTemplatesSkeleton()
        case .failed(let message):
            VStack(spacing: 12) {
                Text(L10n.MatchTemplates.loadError)
                    .font(FMTypography.titleMedium)
                    .foregroundColor(FMColors.onSurface)
                    .multilineTextAlignment(.center)
                Text(message)
                    .font(FMTypography.bodySmall)
                    .foregroundColor(FMColors.onSurfaceVariant)
                    .multilineTextAlignment(.center)
                Button(L10n.Common.retry) {
                    Task { await viewModel.load() }
                }
                .font(FMTypography.labelLarge)
                .foregroundColor(FMColors.primary)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 24)
        case .loaded(let templates) where templates.isEmpty:
            FMEmptyStateCard(
                icon: "soccerball",
                message: L10n.MatchTemplates.emptyMessage
            )
        case .loaded:
            savedList
        }
    }

    private var savedList: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(L10n.MatchTemplates.savedHeading)
                .font(FMTypography.titleMedium)
                .foregroundColor(FMColors.onBackground)
                .accessibilityAddTraits(.isHeader)
                .padding(.bottom, 12)

            ForEach(viewModel.groups) { group in
                divider
                groupHeader(group)
                if viewModel.isExpanded(group.fieldId) {
                    ForEach(group.templates) { template in
                        templateRow(template)
                    }
                }
            }
            divider
        }
    }

    // MARK: - Group header

    private func groupHeader(_ group: MatchTemplateFieldGroup) -> some View {
        let expanded = viewModel.isExpanded(group.fieldId)
        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                viewModel.toggle(fieldId: group.fieldId)
            }
        } label: {
            HStack(spacing: 12) {
                Text(group.fieldName)
                    .font(FMTypography.titleMedium)
                    .foregroundColor(FMColors.onSurface)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(L10n.MatchTemplates.count(group.templates.count))
                    .font(FMTypography.labelMedium)
                    .foregroundColor(FMColors.onSurfaceVariant)
                Image(systemName: "chevron.down")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(expanded ? FMColors.primary : FMColors.onSurfaceVariant)
                    .rotationEffect(.degrees(expanded ? 180 : 0))
            }
            .padding(.horizontal, 16)
            .frame(minHeight: 64)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(.isHeader)
        .accessibilityValue(expanded ? L10n.MatchTemplates.groupExpanded : L10n.MatchTemplates.groupCollapsed)
    }

    // MARK: - Template row

    private func templateRow(_ template: MatchTemplate) -> some View {
        let schedule = schedule(for: template)
        return VStack(spacing: 0) {
            divider
            HStack(spacing: 4) {
                Button {
                    open(template)
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(schedule)
                            .font(FMTypography.bodyLarge)
                            .foregroundColor(FMColors.onSurface)
                        HStack(spacing: 16) {
                            Text(L10n.MatchTemplates.slots(template.settings.maxPlayers))
                            Text(L10n.MatchTemplates.pricePerPlayer(
                                MatchTemplateFormatter.price(cents: template.settings.priceInCents)
                            ))
                        }
                        .font(FMTypography.bodySmall)
                        .foregroundColor(FMColors.onSurfaceVariant)
                    }
                    .padding(.vertical, 14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(L10n.MatchTemplates.reviewHint)

                Menu {
                    Button(role: .destructive) {
                        viewModel.requestDeletion(template)
                    } label: {
                        Label(L10n.MatchTemplates.deleteAction, systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .rotationEffect(.degrees(90))
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(FMColors.onSurfaceVariant)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(L10n.MatchTemplates.actions(schedule))
            }
        }
        .padding(.leading, 24)
    }

    // MARK: - Helpers

    private var divider: some View {
        Rectangle()
            .fill(FMColors.outlineVariant)
            .frame(height: 1)
    }

    private func schedule(for template: MatchTemplate) -> String {
        L10n.MatchTemplates.schedule(
            day: MatchTemplateFormatter.weekday(template.settings.start),
            start: MatchTemplateFormatter.time(template.settings.start),
            end: MatchTemplateFormatter.time(template.settings.end)
        )
    }

    private func open(_ template: MatchTemplate?) {
        formTemplate = template
        showForm = true
    }
}
