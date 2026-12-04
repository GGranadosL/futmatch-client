import SwiftUI
import FMDesignSystem

/// Three-page explainer of when a match is actually charged: the hold, the real
/// charge X hours before kick-off, and that leaving after it has no refund.
///
/// Shown before the player's first payment and from the (i) buttons in match
/// detail. Closes from the X, a tap on the scrim, or the last page's button.
struct PaymentInfoPopup: View {
    enum Page: Int, CaseIterable {
        case hold, charge, noRefund

        /// Art lives in the app's asset catalog (light + dark), drawn by
        /// `docs/illustrations/payment_info_illustrations.py`.
        var imageName: String {
            switch self {
            case .hold: return "paymentInfoHold"
            case .charge: return "paymentInfoCharge"
            case .noRefund: return "paymentInfoNoRefund"
            }
        }
    }

    let captureWindow: PaymentCaptureWindow
    /// When the hold turns into a charge for this match.
    let chargeDate: Date
    /// `true` when the match is already inside the window, so paying charges at once.
    let isWindowClosed: Bool
    var startPage: Page = .hold
    let onClose: () -> Void

    @State private var page: Page = .hold

    private static let illustrationHeight: CGFloat = 180
    private static let pageHeight: CGFloat = 330

    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture { onClose() }
                .accessibilityHidden(true)

            VStack(spacing: 0) {
                TabView(selection: $page) {
                    ForEach(Page.allCases, id: \.self) { page in
                        pageContent(page).tag(page)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: Self.pageHeight)

                pageDots
                    .padding(.top, 4)

                Button(action: advance) {
                    Text(page == .noRefund ? L10n.PaymentInfo.understood : L10n.PaymentInfo.next)
                        .font(FMTypography.labelLarge)
                        .foregroundColor(FMColors.onPrimary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(FMColors.primary)
                        )
                        .contentShape(Rectangle())
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 20)
            }
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(FMColors.surfaceContainerLowest)
            )
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(alignment: .topTrailing) { closeButton }
            .frame(maxWidth: 420)
            .padding(.horizontal, 24)
        }
        .onAppear { page = startPage }
    }

    // MARK: - Pages

    private func pageContent(_ page: Page) -> some View {
        VStack(spacing: 0) {
            Image(page.imageName, bundle: .main)
                .resizable()
                .scaledToFill()
                .frame(height: Self.illustrationHeight)
                .frame(maxWidth: .infinity)
                .clipped()
                .accessibilityHidden(true)

            Text(title(for: page))
                .font(FMTypography.titleLarge)
                .bold()
                .foregroundColor(FMColors.onSurface)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 24)
                .padding(.top, 12)

            Text(message(for: page))
                .font(FMTypography.bodySmall)
                .foregroundColor(FMColors.onSurfaceVariant)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 24)
                .padding(.top, 8)

            Spacer(minLength: 0)
        }
    }

    private func title(for page: Page) -> String {
        switch page {
        case .hold: return L10n.PaymentInfo.holdTitle
        case .charge: return L10n.PaymentInfo.chargeTitle(captureWindow.hours)
        case .noRefund: return L10n.PaymentInfo.noRefundTitle
        }
    }

    private func message(for page: Page) -> String {
        switch page {
        case .hold:
            return L10n.PaymentInfo.holdMessage
        case .charge:
            return isWindowClosed
                ? L10n.PaymentInfo.chargeMessageImmediate(captureWindow.hours)
                : L10n.PaymentInfo.chargeMessage(captureWindow.hours, formattedChargeDate)
        case .noRefund:
            return L10n.PaymentInfo.noRefundMessage(captureWindow.hours)
        }
    }

    private var formattedChargeDate: String {
        chargeDate.formatted(
            .dateTime.weekday(.abbreviated).day().month(.abbreviated).hour().minute()
        )
    }

    // MARK: - Controls

    private var pageDots: some View {
        HStack(spacing: 6) {
            ForEach(Page.allCases, id: \.self) { dot in
                Capsule()
                    .fill(dot == page ? FMColors.primary : FMColors.outlineVariant)
                    .frame(width: dot == page ? 18 : 6, height: 6)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: page)
        .accessibilityHidden(true)
    }

    private var closeButton: some View {
        Button(action: onClose) {
            Image(systemName: "xmark")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(FMColors.onSurface)
                .frame(width: 30, height: 30)
                .background(Circle().fill(FMColors.surfaceContainerLowest.opacity(0.9)))
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(L10n.PaymentInfo.close)
        .padding(4)
    }

    private func advance() {
        guard let next = Page(rawValue: page.rawValue + 1) else {
            onClose()
            return
        }
        withAnimation(.easeInOut(duration: 0.25)) { page = next }
    }
}

/// Small (i) button that opens `PaymentInfoPopup`. Full 44pt touch area.
struct PaymentInfoButton: View {
    var tint: Color = FMColors.onSurfaceVariant
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "info.circle")
                .font(.system(size: 18))
                .foregroundColor(tint)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(L10n.PaymentInfo.infoButton)
    }
}

#Preview {
    PaymentInfoPopup(
        captureWindow: PaymentCaptureWindow(hours: 6),
        chargeDate: Date().addingTimeInterval(86_400),
        isWindowClosed: false,
        onClose: {}
    )
}
