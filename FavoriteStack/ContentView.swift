import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = PhotoStackViewModel()
    @State private var dragOffset: CGSize = .zero

    private let dragThreshold: CGFloat = 140

    var body: some View {
        ZStack {
            backgroundGradient
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 28) {
                header

                stackArea
                    .frame(maxHeight: .infinity)

                statusSection
            }
            .padding(24)
        }
        .preferredColorScheme(.dark)
        .onAppear {
            viewModel.loadFavoritesIfNeeded()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("FavoriteStack")
                .font(.system(size: 36, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)

            Text("Pssst… you can drag the photographs")
                .font(.callout)
                .italic()
                .foregroundStyle(.white.opacity(0.8))

            Image(systemName: "scribble.variable")
                .font(.title2)
                .foregroundStyle(.white.opacity(0.5))
                .rotationEffect(.degrees(-18))
                .padding(.leading, 2)
        }
    }

    private var stackArea: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(Array(viewModel.photos.enumerated()), id: \.element.id) { index, photo in
                    let cardWidth = min(geometry.size.width - 40, 360)
                    PhotoCardView(photo: photo)
                        .frame(width: cardWidth, height: cardWidth * 4 / 3)
                        .scaleEffect(scale(for: index))
                        .offset(y: CGFloat(index * 18))
                        .rotationEffect(.degrees(photo.baseAngle))
                        .shadow(color: .black.opacity(0.35), radius: 18, x: 0, y: 24)
                        .zIndex(Double(viewModel.photos.count - index))
                        .offset(index == 0 ? dragOffset : .zero)
                        .gesture(index == 0 ? dragGesture : nil)
                        .animation(.spring(response: 0.45, dampingFraction: 0.85), value: dragOffset)
                }

                if viewModel.photos.isEmpty {
                    placeholderState
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var statusSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            switch viewModel.state {
            case .loading:
                HStack(spacing: 12) {
                    ProgressView()
                        .progressViewStyle(.circular)
                    Text("Fetching your favorite memories…")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.8))
                }
            case .denied:
                statusLabel(title: "We need access", message: "Enable Photo Library access in Settings › FavoriteStack to continue.")
            case .empty:
                statusLabel(title: "No favorites yet", message: "Mark some photos with ★ in your Photos app and pull again.")
            case .error(let message):
                statusLabel(title: "Something went wrong", message: message)
            case .loaded, .idle:
                Text("Drag any photo to peek at the one underneath.")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.9))
            }

            HStack(spacing: 16) {
                Button(action: viewModel.loadFavorites) {
                    Label("Reload Favorites", systemImage: "arrow.clockwise")
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 18)
                        .padding(.vertical, 10)
                        .background(.ultraThinMaterial, in: Capsule())
                        .foregroundStyle(.white)
                }

                Spacer()

                Text("Favorites found: \(viewModel.photos.count)")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.7))
            }
        }
    }

    private func statusLabel(title: String, message: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.headline)
                .foregroundStyle(.white)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.8))
        }
    }

    private var placeholderState: some View {
        VStack(spacing: 16) {
            Image(systemName: "star.circle")
                .font(.system(size: 48))
                .foregroundStyle(.white.opacity(0.3))
            Text(viewModel.state.placeholderMessage)
                .font(.callout)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.7))
                .padding(.horizontal, 32)
        }
    }

    private func scale(for index: Int) -> CGFloat {
        let depth = min(index, 3)
        return 1 - CGFloat(depth) * 0.05
    }

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 2)
            .onChanged { value in
                dragOffset = value.translation
            }
            .onEnded { value in
                let magnitude = hypot(value.translation.width, value.translation.height)
                if magnitude > dragThreshold {
                    flyAway(using: value.translation)
                } else {
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
                        dragOffset = .zero
                    }
                }
            }
    }

    private func flyAway(using translation: CGSize) {
        let vector = CGVector(dx: translation.width, dy: translation.height)
        let distance = max(sqrt(vector.dx * vector.dx + vector.dy * vector.dy), 1)
        let normalized = CGVector(dx: vector.dx / distance, dy: vector.dy / distance)
        let exitDistance: CGFloat = 1200
        let target = CGSize(width: normalized.dx * exitDistance, height: normalized.dy * exitDistance)

        withAnimation(.easeIn(duration: 0.25)) {
            dragOffset = target
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            viewModel.recycleTopPhoto()
            dragOffset = .zero
        }
    }

    private var backgroundGradient: some View {
        LinearGradient(colors: [Color(red: 0.08, green: 0.08, blue: 0.1), Color(red: 0.07, green: 0.07, blue: 0.12)], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

private extension PhotoStackViewModel.LoadState {
    var placeholderMessage: String {
        switch self {
        case .denied:
            return "Allow access to Favorites in Settings."
        case .empty:
            return "Your ★ favorites will appear here as a playful stack."
        case .error:
            return "We couldn't load your photos right now."
        case .loading:
            return "Fetching your favorite photographs…"
        case .idle, .loaded:
            return "Add some favorite shots to get started."
        }
    }
}

#Preview {
    ContentView()
}

