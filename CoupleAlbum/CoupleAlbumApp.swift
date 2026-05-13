import SwiftUI
import SwiftData

@main
struct CoupleAlbumApp: App {
    var body: some Scene {
        WindowGroup {
            PhotoGridView()
        }
        .modelContainer(for: PhotoItem.self)
    }
}
