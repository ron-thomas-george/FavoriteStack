import SwiftUI

struct PhotoCardView: View {
    let photo: FavoritePhoto

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack(alignment: .bottomLeading) {
                photo.asImage
                    .resizable()
                    .scaledToFill()
                    .frame(width: size.width, height: size.height)
                    .clipped()

                LinearGradient(colors: [.clear, .black.opacity(0.7)], startPoint: .center, endPoint: .bottom)
                    .frame(width: size.width, height: size.height)

                VStack(alignment: .leading, spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundStyle(.yellow)
                        .imageScale(.small)
                    Text("Favorite")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.white)
                }
                .padding(20)
            }
            .frame(width: size.width, height: size.height)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        }
        .aspectRatio(3 / 4, contentMode: .fit)
    }
}

#Preview {
    PhotoCardView(photo: FavoritePhoto(image: UIImage(named: "Sample") ?? UIImage()))
        .frame(width: 300, height: 420)
        .padding()
        .background(Color.black)
}


