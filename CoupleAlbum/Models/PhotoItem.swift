import SwiftData
import Foundation

@Model
final class PhotoItem {
    var id: UUID = UUID()
    var imageFilename: String = ""
    var note: String = ""
    var createdAt: Date = Date()
    var isFavorite: Bool = false

    init(imageFilename: String, note: String) {
        self.id = UUID()
        self.imageFilename = imageFilename
        self.note = note
        self.createdAt = Date()
        self.isFavorite = false
    }
}
