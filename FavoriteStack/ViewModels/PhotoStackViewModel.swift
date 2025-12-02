import Photos
import SwiftUI

final class PhotoStackViewModel: ObservableObject {
    enum LoadState: Equatable {
        case idle
        case loading
        case denied
        case empty
        case loaded
        case error(String)
    }

    @Published private(set) var photos: [FavoritePhoto] = []
    @Published private(set) var state: LoadState = .idle

    private var isLoading = false

    func loadFavoritesIfNeeded() {
        guard photos.isEmpty else { return }
        loadFavorites()
    }

    func loadFavorites() {
        guard !isLoading else { return }
        state = .loading
        isLoading = true

        Task {
            let status = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
            guard status == .authorized || status == .limited else {
                await updateOnMain {
                    self.state = .denied
                    self.photos = []
                }
                return
            }

            let fetchResult = PHAsset.fetchAssets(with: .image, options: favoriteOnlyOptions())
            let manager = PHCachingImageManager()
            var captured: [UIImage] = []

            let requestOptions = PHImageRequestOptions()
            requestOptions.deliveryMode = .highQualityFormat
            requestOptions.resizeMode = .fast
            requestOptions.isSynchronous = true

            fetchResult.enumerateObjects { asset, _, stop in
                guard captured.count < 30 else {
                    stop.pointee = true
                    return
                }
                manager.requestImage(for: asset,
                                      targetSize: CGSize(width: 1600, height: 1600),
                                      contentMode: .aspectFill,
                                      options: requestOptions) { image, _ in
                    if let image { captured.append(image) }
                }
            }

            await updateOnMain {
                if captured.isEmpty {
                    self.photos = []
                    self.state = .empty
                } else {
                    self.photos = captured.map { FavoritePhoto(image: $0) }
                    self.state = .loaded
                }
            }
        }
    }

    func recycleTopPhoto() {
        guard !photos.isEmpty else { return }
        var updated = photos
        let first = updated.removeFirst()
        updated.append(first.recycledCopy())
        photos = updated
    }

    private func favoriteOnlyOptions() -> PHFetchOptions {
        let options = PHFetchOptions()
        options.predicate = NSPredicate(format: "favorite == YES")
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        return options
    }

    @MainActor
    private func updateOnMain(_ update: () -> Void) {
        update()
        isLoading = false
    }
}
