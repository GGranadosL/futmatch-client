import SwiftUI
import FMDesignSystem

// MARK: - WhatsAppGuestSlot

/// Lineup slot for a WhatsApp guest. Same footprint as a player slot (44pt
/// avatar, flag over its bottom edge, one-line name, 56pt wide); the admin
/// controls are overlays on the avatar so they never shift the name.
struct WhatsAppGuestSlot: View {
    let guest: WhatsAppGuest
    /// Admin-only chat badge.
    let showsAdminBadge: Bool
    /// Admin-only, and only while the match still accepts lineup changes.
    let showsRemoveButton: Bool
    let isRemoveDisabled: Bool
    let onRemove: () -> Void

    private var displayName: String {
        guest.displayName(shortDefault: L10n.AdminMatchDetail.guestShortName)
    }

    var body: some View {
        VStack(spacing: 4) {
            FMAvatar(image: nil, size: 44)
                .frame(width: 44, height: 44)
                .overlay(alignment: .bottom) {
                    if let flag = guest.countryFlag {
                        Text(flag).font(.system(size: 16)).offset(y: 6)
                            .accessibilityHidden(true)
                    }
                }
                .overlay(alignment: .topLeading) {
                    if showsAdminBadge {
                        Circle()
                            .fill(FMColors.primaryContainer)
                            .frame(width: 18, height: 18)
                            .overlay(
                                Image(systemName: "bubble.left")
                                    .font(.system(size: 9, weight: .semibold))
                                    .foregroundColor(FMColors.primary)
                            )
                            .offset(x: -4, y: -4)
                            .accessibilityLabel(L10n.AdminMatchDetail.whatsappGuest)
                    }
                }
                .overlay(alignment: .topTrailing) {
                    if showsRemoveButton {
                        Button(action: onRemove) {
                            Circle()
                                .fill(FMColors.errorContainer)
                                .frame(width: 18, height: 18)
                                .overlay(
                                    Image(systemName: "xmark")
                                        .font(.system(size: 9, weight: .bold))
                                        .foregroundColor(FMColors.error)
                                )
                                // Larger hit area than the 18pt glyph.
                                .frame(width: 32, height: 32)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .disabled(isRemoveDisabled)
                        .offset(x: 11, y: -11)
                        .accessibilityLabel(L10n.AdminMatchDetail.removeGuest(guest.name))
                    }
                }

            Text(displayName)
                .font(FMTypography.labelSmall)
                .foregroundColor(FMColors.onSurface)
                .lineLimit(1)
                .truncationMode(.tail)
                .accessibilityLabel(guest.name)
        }
        .frame(width: 56)
    }
}
