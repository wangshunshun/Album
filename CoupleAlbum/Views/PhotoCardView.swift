import SwiftUI

struct PhotoCardView: View {
    let photo: PhotoItem
    @State private var thumbnail: UIImage?

    var body: some View {
        Color.clear
            .aspectRatio(0.75, contentMode: .fill)
            .overlay(alignment: .bottomLeading) {
                Rectangle()
                    .fill(Color.gray.opacity(0.12))

                if let image = thumbnail {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                }

                if !photo.note.isEmpty {
                    Text(photo.note)
                        .font(.caption)
                        .foregroundColor(.white)
                        .lineLimit(2)
                        .padding(6)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [.clear, .black.opacity(0.6)]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }

                if photo.isFavorite {
                    Image(systemName: "heart.fill")
                        .foregroundColor(.red)
                        .font(.caption)
                        .padding(6)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                }
            }
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .shadow(radius: 2)
            .task {
                thumbnail = ImageStorageService.shared.loadImage(filename: photo.imageFilename)
            }
    }
}
