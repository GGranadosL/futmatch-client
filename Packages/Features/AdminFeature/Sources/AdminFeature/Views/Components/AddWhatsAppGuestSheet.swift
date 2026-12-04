import SwiftUI
import FMDesignSystem

// MARK: - AddWhatsAppGuestSheet

/// Compact sheet to reserve a spot for a WhatsApp guest on one team.
/// The name is optional: a blank field is stored as the localized default.
struct AddWhatsAppGuestSheet: View {
    let teamName: String
    let teamColorHex: String?
    @Binding var name: String
    let isLoading: Bool
    let errorMessage: String?
    let onConfirm: () -> Void
    let onCancel: () -> Void

    @State private var contentHeight: CGFloat = 0
    @State private var showErrorToast = false

    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(FMColors.outlineVariant)
                .frame(width: 36, height: 4)
                .padding(.top, 12)

            Circle()
                .fill(FMColors.primaryContainer)
                .frame(width: 56, height: 56)
                .overlay(
                    Image(systemName: "person.fill.badge.plus")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(FMColors.primary)
                )
                .accessibilityHidden(true)
                .padding(.top, 20)

            Text(L10n.AdminMatchDetail.addGuestTitle)
                .font(FMTypography.titleLarge)
                .foregroundColor(FMColors.onSurface)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 20)
                .padding(.top, 16)

            VStack(alignment: .leading, spacing: 16) {
                FMTeamIdentityLabel(name: teamName, colorHex: teamColorHex, font: FMTypography.labelLarge)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(RoundedRectangle(cornerRadius: 10).fill(FMColors.surfaceContainerHigh))

                VStack(alignment: .leading, spacing: 6) {
                    FMTextField(
                        label: L10n.AdminMatchDetail.guestNameLabel,
                        text: $name,
                        autocapitalization: .words
                    )
                    .submitLabel(.done)
                    .onSubmit { if !isLoading { onConfirm() } }
                    .disabled(isLoading)

                    Text(L10n.AdminMatchDetail.guestNameHint(L10n.AdminMatchDetail.guestDefaultName))
                        .font(FMTypography.bodySmall)
                        .foregroundColor(FMColors.onSurfaceVariant)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 4)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 20)

            confirmButton
                .padding(.horizontal, 20)
                .padding(.top, 24)

            Button(action: onCancel) {
                Text(L10n.Common.cancel)
                    .font(FMTypography.labelLarge)
                    .foregroundColor(FMColors.primary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(isLoading)
            .padding(.vertical, 8)
        }
        .background(
            GeometryReader { geo in
                Color.clear.preference(key: GuestSheetHeightKey.self, value: geo.size.height)
            }
        )
        .onPreferenceChange(GuestSheetHeightKey.self) { contentHeight = $0 }
        .frame(maxHeight: .infinity, alignment: .top)
        .background(FMColors.surfaceContainerLowest.ignoresSafeArea())
        .presentationDetents(contentHeight > 0 ? [.height(contentHeight)] : [.medium])
        .presentationDragIndicator(.hidden)
        .interactiveDismissDisabled(isLoading)
        // The sheet covers the detail screen, so its error toast lives here.
        .onChange(of: errorMessage) { message in
            showErrorToast = message != nil
        }
        .fmToast(errorMessage ?? "", isPresented: $showErrorToast, style: .error)
    }

    private var confirmButton: some View {
        Button(action: onConfirm) {
            ZStack {
                if isLoading {
                    ProgressView().tint(FMColors.onPrimary)
                } else {
                    Text(L10n.AdminMatchDetail.reserveGuest)
                        .font(FMTypography.labelLarge)
                        .foregroundColor(FMColors.onPrimary)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(Capsule().fill(FMColors.primary))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .disabled(isLoading)
    }
}

// MARK: - GuestSheetHeightKey

private struct GuestSheetHeightKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

// MARK: - Preview

#Preview {
    AddWhatsAppGuestSheet(
        teamName: "Les Bleus",
        teamColorHex: "#0066FF",
        name: .constant(""),
        isLoading: false,
        errorMessage: nil,
        onConfirm: {},
        onCancel: {}
    )
}
