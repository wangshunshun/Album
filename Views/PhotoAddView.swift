import SwiftUI
import SwiftData
import PhotosUI

struct PhotoAddView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?
    @State private var note = ""
    @State private var isSaving = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                PhotosPicker(selection: $selectedItem, matching: .images) {
                    if let image = selectedImage {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(maxHeight: 300)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    } else {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [8]))
                                .foregroundColor(.gray.opacity(0.4))
                                .frame(height: 200)

                            VStack(spacing: 8) {
                                Image(systemName: "photo.badge.plus")
                                    .font(.largeTitle)
                                    .foregroundColor(.pink)
                                Text("选择照片")
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
                .onChange(of: selectedItem) { _, newItem in
                    Task {
                        if let data = try? await newItem?.loadTransferable(type: Data.self),
                           let image = UIImage(data: data) {
                            selectedImage = image
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("备注")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    TextEditor(text: $note)
                        .frame(height: 100)
                        .padding(8)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.gray.opacity(0.3))
                        )
                }
                .padding(.horizontal)

                Spacer()
            }
            .padding()
            .navigationTitle("添加照片")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { savePhoto() }
                        .fontWeight(.semibold)
                        .disabled(selectedImage == nil || isSaving)
                }
            }
        }
    }

    private func savePhoto() {
        guard let image = selectedImage else { return }
        isSaving = true
        let filename = ImageStorageService.shared.saveImage(image)
        let photo = PhotoItem(imageFilename: filename, note: note)
        modelContext.insert(photo)
        try? modelContext.save()
        isSaving = false
        dismiss()
    }
}
