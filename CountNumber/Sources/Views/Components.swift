import SwiftUI

enum Money {
    /// 日元金额，避免和人民币的 ¥ 混淆
    static func yen(_ value: Int) -> String {
        "\(value.formatted()) 日元"
    }

    static func rmb(_ value: Double) -> String {
        String(format: "%.2f 元", value)
    }
}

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

            HStack(spacing: 4) {
                Text(batch.createdAt.formatted(date: .abbreviated, time: .shortened))
                Text("·")
                Text(batch.paymentMethod.isEmpty ? "未选支付" : batch.paymentMethod)
                Text("·")
                Text("\(batch.items.count) 种 / \(batch.pieceCount) 件")
                Spacer(minLength: 4)
                Text(Money.yen(batch.total))
                    .fontWeight(.medium)
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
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
            Text(Money.yen(item.subtotal))
                .font(.caption.weight(.medium))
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
