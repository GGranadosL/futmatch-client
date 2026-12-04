import SwiftUI

/// The single remote-image component in the design system: loads through
/// `FMImageLoader` (memory → disk → network, deduplicated) instead of
/// SwiftUI's uncached `AsyncImage`.
///
/// Callers keep applying their own `.frame` / `.clipShape` / `.overlay` —
/// this view only decides what pixels to show, not how they're framed.
///
/// Three states:
/// - image known (seeded from memory, or loaded) → the image;
/// - loading → a neutral surface, never `placeholder`: the placeholder is
///   usually a *different picture* (the stock field, initials), and showing it
///   for the few frames a disk read takes reads as a flicker (picture A → B);
/// - no URL, or the load failed → `placeholder`.
public struct FMRemoteImage<Placeholder: View>: View {
    private let urlString: String?
    private let placeholder: () -> Placeholder

    // Seeded synchronously from the memory cache so an already-loaded image
    // shows on the first frame, without a fade, when a view re-appears.
    @State private var image: UIImage?
    /// The URL `image` belongs to, so a re-run of `.task(id:)` for the same
    /// URL doesn't reassign it.
    @State private var loadedURL: String?
    @State private var didFail = false

    public init(
        urlString: String?,
        @ViewBuilder placeholder: @escaping () -> Placeholder
    ) {
        self.urlString = urlString
        let seeded = urlString.flatMap { FMImageCache.shared.image(for: $0) }
        self._image = State(initialValue: seeded)
        self._loadedURL = State(initialValue: seeded == nil ? nil : urlString)
        self.placeholder = placeholder
    }

    public var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .transition(.opacity)
            } else if urlString == nil || didFail {
                placeholder()
            } else {
                Rectangle()
                    .fill(FMColors.surfaceContainerHigh)
            }
        }
        .task(id: urlString) {
            await load()
        }
    }

    private func load() async {
        guard let urlString else {
            image = nil
            loadedURL = nil
            didFail = false
            return
        }
        if image != nil, loadedURL == urlString { return }
        didFail = false

        let loaded: UIImage?
        if let cached = await FMImageCache.shared.image(for: urlString) {
            loaded = cached
        } else {
            loaded = await FMImageLoader.shared.load(urlString)
        }
        guard !Task.isCancelled else { return }

        if let loaded {
            withAnimation(.easeOut(duration: 0.2)) { image = loaded }
            loadedURL = urlString
        } else {
            image = nil
            loadedURL = nil
            didFail = true
        }
    }
}
