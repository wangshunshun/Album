import SwiftUI

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 60))
                .foregroundColor(.pink.opacity(0.6))

            Text("还没有照片")
                .font(.title2)
                .fontWeight(.medium)

            Text("点击右上角的 + 按钮\n开始记录属于你们的甜蜜瞬间")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .lineSpacing(6)
        }
        .padding()
    }
}
