import SwiftUI

struct BatchRow: View {
    let batch: ShoppingBatch

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(batch.storeName.isEmpty ? "未命名店铺" : batch.storeName)
                    .font(.headline)
                Spacer()
                if batch.refundCompleted {
                    Text("已退税")
                        .font(.caption2)
                        .foregroundStyle(.green)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.green.opacity(0.15), in: Capsule())
                }
            }
            HStack(spacing: 6) {
                Text(batch.createdAt.formatted(date: .numeric, time: .shortened))
                Text("·")
                Text("\(batch.items.count) 种 / \(batch.pieceCount) 件")
                Spacer()
                Text("¥\(batch.total.formatted())")
                    .fontWeight(.medium)
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }
}

struct ItemRow: View {
    let item: ShoppingItem

    var body: some View {
        HStack(spacing: 10) {
            ThumbnailView(fileName: item.imageFileName)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name.isEmpty ? "商品" : item.name)
                Text(item.formulaText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text("¥\(item.subtotal.formatted())")
                .font(.footnote.weight(.medium))
        }
    }
}

struct ThumbnailView: View {
    let fileName: String?
    var size: CGFloat = 44

    var body: some View {
        Group {
            if let fileName, let image = ImageStore.load(fileName) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Color.secondary.opacity(0.12)
                    .overlay {
                        Image(systemName: "photo")
                            .foregroundStyle(.secondary)
                    }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}
