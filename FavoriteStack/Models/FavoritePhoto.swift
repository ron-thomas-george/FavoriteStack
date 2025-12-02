import SwiftUI

struct FavoritePhoto: Identifiable, Equatable {
    let id = UUID()
    let image: UIImage
    let baseAngle: Double

    init(image: UIImage, angle: Double = Double.random(in: -6...6)) {
        self.image = image
        self.baseAngle = angle
    }

    var asImage: Image {
        Image(uiImage: image)
    }

    func recycledCopy() -> FavoritePhoto {
        FavoritePhoto(image: image)
    }
}
