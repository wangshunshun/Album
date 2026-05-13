import SwiftUI

struct PhotoCardView: View {
    let photo: PhotoItem
    @State private var thumbnail: UIImage?

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Group {
                if let image = thumbnail {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                }
            }
            .frame(height: 180)
            .clipped()

            if !photo.note.isEmpty {
                Text(photo.note)
                    .font(.caption)
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .padding(6)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [.clear, .black.opacity(0.6)]),
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            if photo.isFavorite {
                VStack {
                    Image(systemName: "heart.fill")
                        .foregroundColor(.red)
                        .font(.caption)
                        .padding(4)
                    Spacer()
                }
                .frame(maxWidth: .infinity, alignment: .topTrailing)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .shadow(radius: 2)
        .task {
            thumbnail = ImageStorageService.shared.loadImage(filename: photo.imageFilename)
        }
    }
}
