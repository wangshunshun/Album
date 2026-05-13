import UIKit

final class ImageStorageService {
    static let shared = ImageStorageService()

    private let fileManager: FileManager
    private let imagesDirectory: URL

    private init() {
        fileManager = FileManager.default
        let documentsDir = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        imagesDirectory = documentsDir.appendingPathComponent("images", isDirectory: true)

        if !fileManager.fileExists(atPath: imagesDirectory.path) {
            try? fileManager.createDirectory(at: imagesDirectory, withIntermediateDirectories: true)
        }
    }

    func saveImage(_ image: UIImage) -> String {
        let filename = "\(UUID().uuidString).jpg"
        let fileURL = imagesDirectory.appendingPathComponent(filename)
        guard let data = image.jpegData(compressionQuality: 0.8) else { return filename }
        try? data.write(to: fileURL)
        return filename
    }

    func loadImage(filename: String) -> UIImage? {
        let fileURL = imagesDirectory.appendingPathComponent(filename)
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return UIImage(data: data)
    }

    func deleteImage(filename: String) {
        let fileURL = imagesDirectory.appendingPathComponent(filename)
        try? fileManager.removeItem(at: fileURL)
    }
}
