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
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(batch.storeName.isEmpty ? "未命名店铺" : batch.storeName)
                    .font(.headline)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Text(Money.yen(batch.total))
                    .font(.subheadline.weight(.semibold))
                    .layoutPriority(1)
            }

            HStack(spacing: 6) {
                Text(batch.createdAt.formatted(date: .numeric, time: .shortened))
                Text("·")
                Text("\(batch.items.count) 种 / \(batch.pieceCount) 件")
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            HStack(spacing: 6) {
                tag(batch.paymentMethod.isEmpty ? "未选支付" : batch.paymentMethod,
                    color: .blue)

                if batch.refundApplied {
                    tag("已申请退税", color: .orange)
                    if !batch.refundPlatform.isEmpty {
                        tag(batch.refundPlatform, color: .orange)
                    }
                }
                if batch.refundReceived {
                    tag("退税已到账", color: .green)
                    if !batch.refundMethod.isEmpty {
                        tag(batch.refundMethod, color: .green)
                    }
                }
                if !batch.refundApplied && !batch.refundReceived {
                    tag("未退税", color: .gray)
                }
            }
        }
        .padding(.vertical, 4)
    }

    private func tag(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.caption2)
            .foregroundStyle(color)
            .padding(.horizontal, 7)
            .padding(.vertical, 2)
            .background(color.opacity(0.12), in: Capsule())
    }
}

struct ItemRow: View {
    let item: ShoppingItem

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            ThumbnailView(fileName: item.imageFileName)

            VStack(alignment: .leading, spacing: 3) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(item.name.isEmpty ? "商品" : item.name)
                    Spacer(minLength: 6)
                    Text(Money.yen(item.subtotal))
                        .font(.subheadline.weight(.semibold))
                }

                Text("单价 \(Money.yen(item.unitPrice)) × \(item.quantity) 个")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text(discountLine)
                    .font(.caption)
                    .foregroundStyle(item.effectiveDiscount > 0 ? Color.orange : Color.secondary)

                if item.useManualExpression, !item.expression.isEmpty {
                    Text("计算式 \(item.expression)")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                } else if item.effectiveDiscount > 0 {
                    Text(item.formulaText)
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .padding(.vertical, 2)
    }

    private var discountLine: String {
        if item.useManualExpression {
            return "折扣 −\(Money.yen(item.effectiveDiscount))"
        }
        guard item.discountValue > 0 else { return "无折扣" }
        switch item.discountType {
        case .amount:
            return "折扣 −\(Money.yen(item.discountAmount))"
        case .percent:
            return "折扣 \(item.discountValue.formatted())% · −\(Money.yen(item.discountAmount))"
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
