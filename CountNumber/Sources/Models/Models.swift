import Foundation

enum DiscountType: String, Codable, CaseIterable, Identifiable {
    case amount
    case percent

    var id: String { rawValue }

    var label: String {
        switch self {
        case .amount: return "金额"
        case .percent: return "百分比"
        }
    }
}

struct ShoppingItem: Identifiable, Codable, Equatable {
    var id = UUID()
    var name = ""
    var imageFileName: String?
    var unitPrice = 0
    var quantity = 1
    var discountType: DiscountType = .amount
    var discountValue = 0.0
    /// 手动覆盖时，用自定义计算式代替「单价 × 数量 − 折扣」
    var useManualExpression = false
    var expression = ""

    /// 标价 × 数量
    var baseAmount: Int { unitPrice * quantity }

    var discountAmount: Int {
        switch discountType {
        case .amount:
            return Int(discountValue.rounded())
        case .percent:
            return Int((Double(baseAmount) * discountValue / 100).rounded())
        }
    }

    var manualResult: Double? {
        ExpressionEvaluator.evaluate(expression)
    }

    var subtotal: Int {
        if useManualExpression, let value = manualResult {
            return Int(value.rounded())
        }
        return baseAmount - discountAmount
    }

    /// 实际生效的折扣金额（手动计算式时，差额即为折扣）
    var effectiveDiscount: Int {
        if useManualExpression {
            return max(0, baseAmount - subtotal)
        }
        return discountAmount
    }

    var formulaText: String {
        if useManualExpression, !expression.isEmpty {
            return expression
        }
        var text = "\(unitPrice.formatted()) × \(quantity)"
        if discountAmount > 0 {
            text += " − \(discountAmount.formatted())"
        }
        return text
    }
}

struct ShoppingBatch: Identifiable, Codable, Equatable {
    var id = UUID()
    var storeName = ""
    var createdAt = Date()
    var items: [ShoppingItem] = []
    var paymentMethod = ""
    var refundCompleted = false
    var refundPlatform = ""

    var baseTotal: Int { items.reduce(0) { $0 + $1.baseAmount } }
    var discountTotal: Int { items.reduce(0) { $0 + $1.effectiveDiscount } }
    var total: Int { items.reduce(0) { $0 + $1.subtotal } }
    var pieceCount: Int { items.reduce(0) { $0 + $1.quantity } }
}
