import SwiftUI

struct PhotoDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Bindable var photo: PhotoItem
    @State private var image: UIImage?
    @State private var note: String = ""
    @State private var showDeleteAlert = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let image = image {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .shadow(radius: 4)
                }

                HStack {
                    Button {
                        photo.isFavorite.toggle()
                    } label: {
                        Label(
                            photo.isFavorite ? "已收藏" : "收藏",
                            systemImage: photo.isFavorite ? "heart.fill" : "heart"
                        )
                        .foregroundColor(.pink)
                    }
                    Spacer()
                    Text(photo.createdAt, style: .date)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal, 4)

                VStack(alignment: .leading, spacing: 8) {
                    Text("备注")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    TextField("添加备注...", text: $note, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .onChange(of: note) { _, newValue in
                            photo.note = newValue
                        }
                }
                .padding(.horizontal, 4)
            }
            .padding()
        }
        .navigationTitle("照片详情")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .destructiveAction) {
                Button(role: .destructive) {
                    showDeleteAlert = true
                } label: {
                    Image(systemName: "trash")
                }
            }
        }
        .alert("删除照片", isPresented: $showDeleteAlert) {
            Button("取消", role: .cancel) {}
            Button("删除", role: .destructive) { deletePhoto() }
        } message: {
            Text("确定要删除这张照片吗？此操作不可撤销。")
        }
        .task {
            image = ImageStorageService.shared.loadImage(filename: photo.imageFilename)
            note = photo.note
        }
    }

    private func deletePhoto() {
        ImageStorageService.shared.deleteImage(filename: photo.imageFilename)
        modelContext.delete(photo)
        try? modelContext.save()
        dismiss()
    }
}
