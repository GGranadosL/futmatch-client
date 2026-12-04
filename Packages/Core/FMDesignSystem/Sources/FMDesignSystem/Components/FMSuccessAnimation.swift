import SwiftUI
import Lottie

/// The app's single success checkmark animation, played once and switched to its
/// dark variant in dark mode. The animation files live only in this package, so
/// every feature shows the same one instead of shipping its own copy.
public struct FMSuccessAnimation: View {
    let size: CGFloat
    @Environment(\.colorScheme) private var colorScheme

    public init(size: CGFloat) {
        self.size = size
    }

    private var animationName: String {
        colorScheme == .dark ? "success_dark" : "success"
    }

    public var body: some View {
        LottieView(animation: .named(animationName, bundle: .module))
            .playing(loopMode: .playOnce)
            .resizable()
            .frame(width: size, height: size)
    }
}
