import SwiftUI
import SwiftData

struct PhotoGridView: View {
    @Query(sort: \PhotoItem.createdAt, order: .reverse) private var photos: [PhotoItem]
    @State private var showAddSheet = false
    @State private var showFavoritesOnly = false

    private var filteredPhotos: [PhotoItem] {
        showFavoritesOnly ? photos.filter { $0.isFavorite } : photos
    }

    private var groupedPhotos: [(String, [PhotoItem])] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        var groups: [(String, [PhotoItem])] = []
        var currentGroup: (String, [PhotoItem])?

        for photo in filteredPhotos {
            let date = calendar.startOfDay(for: photo.createdAt)
            let daysDiff = calendar.dateComponents([.day], from: date, to: today).day ?? 0
            let section: String

            if daysDiff == 0 {
                section = "今天"
            } else if daysDiff == 1 {
                section = "昨天"
            } else if daysDiff < 7 {
                section = "本周"
            } else {
                let dateFormatter = DateFormatter()
                if calendar.component(.year, from: photo.createdAt) == calendar.component(.year, from: Date()) {
                    dateFormatter.dateFormat = "M月"
                } else {
                    dateFormatter.dateFormat = "yyyy年M月"
                }
                section = dateFormatter.string(from: photo.createdAt)
            }

            if currentGroup?.0 == section {
                currentGroup?.1.append(photo)
            } else {
                if let group = currentGroup {
                    groups.append(group)
                }
                currentGroup = (section, [photo])
            }
        }

        if let group = currentGroup {
            groups.append(group)
        }

        return groups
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
                        VStack(alignment: .leading, spacing: 20) {
                            ForEach(groupedPhotos, id: \.0) { section, items in
                                VStack(alignment: .leading, spacing: 8) {
                                    Text(section)
                                        .font(.title3)
                                        .fontWeight(.bold)
                                        .padding(.horizontal, 16)

                                    LazyVGrid(columns: columns, spacing: 8) {
                                        ForEach(items) { photo in
                                            NavigationLink {
                                                PhotoDetailView(photo: photo)
                                            } label: {
                                                PhotoCardView(photo: photo)
                                                    .contentShape(Rectangle())
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                }
                            }
                        }
                        .padding(.vertical, 8)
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
