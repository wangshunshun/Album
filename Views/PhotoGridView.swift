import SwiftUI
import SwiftData

struct PhotoGridView: View {
    @Query(sort: \PhotoItem.createdAt, order: .reverse) private var photos: [PhotoItem]
    @State private var showAddSheet = false
    @State private var showFavoritesOnly = false

    private var filteredPhotos: [PhotoItem] {
        showFavoritesOnly ? photos.filter { $0.isFavorite } : photos
    }

    private let columns = [
        GridItem(.adaptive(minimum: 120), spacing: 8)
    ]

    var body: some View {
        NavigationStack {
            Group {
                if filteredPhotos.isEmpty {
                    EmptyStateView()
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 8) {
                            ForEach(filteredPhotos) { photo in
                                NavigationLink(destination: PhotoDetailView(photo: photo)) {
                                    PhotoCardView(photo: photo)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(8)
                    }
                }
            }
            .navigationTitle("我们的相册")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showFavoritesOnly.toggle()
                    } label: {
                        Image(systemName: showFavoritesOnly ? "heart.fill" : "heart")
                            .foregroundColor(.pink)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                PhotoAddView()
            }
        }
    }
}
