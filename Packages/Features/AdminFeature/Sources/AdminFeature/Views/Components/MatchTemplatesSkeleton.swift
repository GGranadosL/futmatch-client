import SwiftUI
import FMDesignSystem

/// Placeholder matching `MatchTemplatesView`'s saved list: heading, an open
/// field group with two template rows, and a closed group.
struct MatchTemplatesSkeleton: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            FMSkeleton(cornerRadius: 4).frame(width: 150, height: 18)
                .padding(.bottom, 12)
            divider
            groupHeader
            row
            row
            divider
            groupHeader
            divider
        }
        .disabled(true)
        .accessibilityHidden(true)
    }

    private var divider: some View {
        Rectangle().fill(FMColors.outlineVariant).frame(height: 1)
    }

    private var groupHeader: some View {
        HStack {
            FMSkeleton(cornerRadius: 4).frame(width: 120, height: 16)
            Spacer()
            FMSkeleton(cornerRadius: 4).frame(width: 70, height: 12)
        }
        .padding(.horizontal, 16)
        .frame(height: 64)
    }

    private var row: some View {
        VStack(alignment: .leading, spacing: 0) {
            divider
            VStack(alignment: .leading, spacing: 8) {
                FMSkeleton(cornerRadius: 4).frame(width: 180, height: 16)
                FMSkeleton(cornerRadius: 4).frame(width: 160, height: 12)
            }
            .padding(.vertical, 16)
        }
        .padding(.leading, 24)
    }
}
