import SwiftUI
import SwiftData

struct PhotoDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Bindable var photo: PhotoItem
    @State private var image: UIImage?
    @State private var note: String = ""
    @State private var showDeleteAlert = false
    @State private var showImageViewer = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let image = image {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .shadow(radius: 4)
                        .onTapGesture {
                            showImageViewer = true
                        }
                        .overlay(alignment: .bottomTrailing) {
                            Image(systemName: "magnifyingglass.circle.fill")
                                .font(.title2)
                                .foregroundColor(.white)
                                .shadow(radius: 2)
                                .padding(8)
                        }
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
        .fullScreenCover(isPresented: $showImageViewer) {
            if let image = image {
                ImageViewer(image: image, isPresented: $showImageViewer)
            }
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

// MARK: - Full-Screen Zoomable Image Viewer
private struct ImageViewer: View {
    let image: UIImage
    @Binding var isPresented: Bool

    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero

    var body: some View {
        Color.black
            .ignoresSafeArea()
            .overlay {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .scaleEffect(scale)
                    .offset(offset)
                    .gesture(
                        MagnificationGesture()
                            .onChanged { value in
                                let delta = value / lastScale
                                lastScale = value
                                scale = min(max(scale * delta, 1), 5)
                            }
                            .onEnded { _ in
                                lastScale = 1.0
                            }
                    )
                    .simultaneousGesture(
                        DragGesture()
                            .onChanged { value in
                                if scale > 1 {
                                    offset = CGSize(
                                        width: lastOffset.width + value.translation.width,
                                        height: lastOffset.height + value.translation.height
                                    )
                                }
                            }
                            .onEnded { _ in
                                lastOffset = offset
                            }
                    )
                    .onTapGesture(count: 2) {
                        withAnimation(.spring(duration: 0.3)) {
                            if scale > 1 {
                                scale = 1
                                offset = .zero
                                lastOffset = .zero
                            } else {
                                scale = 3
                            }
                        }
                    }
                    .ignoresSafeArea()
            }
            .overlay(alignment: .topTrailing) {
                Button {
                    isPresented = false
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title)
                        .foregroundColor(.white.opacity(0.8))
                        .padding()
                }
            }
            .onTapGesture {
                isPresented = false
            }
    }
}
