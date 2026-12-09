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
        let base = "\(unitPrice.formatted()) × \(quantity)"
        guard discountAmount > 0 else { return base }
        switch discountType {
        case .percent:
            return "\(base) × (1 − \(discountValue.formatted())%)"
        case .amount:
            return "\(base) − \(Int(discountValue.rounded()).formatted())"
        }
    }
}

struct ShoppingBatch: Identifiable, Codable, Equatable {
    var id = UUID()
    var storeName = ""
    var createdAt = Date()
    var items: [ShoppingItem] = []
    var paymentMethod = ""
    /// 已申请退税
    var refundApplied = false
    var refundPlatform = ""
    /// 退税已到账
    var refundReceived = false
    var refundMethod = ""

    init() {}

    private enum CodingKeys: String, CodingKey {
        case id, storeName, createdAt, items, paymentMethod
        case refundApplied, refundPlatform, refundReceived, refundMethod
        case refundCompleted
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        storeName = try container.decodeIfPresent(String.self, forKey: .storeName) ?? ""
        createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date()
        items = try container.decodeIfPresent([ShoppingItem].self, forKey: .items) ?? []
        paymentMethod = try container.decodeIfPresent(String.self, forKey: .paymentMethod) ?? ""
        // 兼容旧版本只有「退税已完成」的数据
        let legacyCompleted = try container.decodeIfPresent(Bool.self, forKey: .refundCompleted) ?? false
        refundApplied = try container.decodeIfPresent(Bool.self, forKey: .refundApplied) ?? legacyCompleted
        refundPlatform = try container.decodeIfPresent(String.self, forKey: .refundPlatform) ?? ""
        refundReceived = try container.decodeIfPresent(Bool.self, forKey: .refundReceived) ?? legacyCompleted
        refundMethod = try container.decodeIfPresent(String.self, forKey: .refundMethod) ?? ""
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(storeName, forKey: .storeName)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encode(items, forKey: .items)
        try container.encode(paymentMethod, forKey: .paymentMethod)
        try container.encode(refundApplied, forKey: .refundApplied)
        try container.encode(refundPlatform, forKey: .refundPlatform)
        try container.encode(refundReceived, forKey: .refundReceived)
        try container.encode(refundMethod, forKey: .refundMethod)
    }

    var baseTotal: Int { items.reduce(0) { $0 + $1.baseAmount } }
    var discountTotal: Int { items.reduce(0) { $0 + $1.effectiveDiscount } }
    var total: Int { items.reduce(0) { $0 + $1.subtotal } }
    var pieceCount: Int { items.reduce(0) { $0 + $1.quantity } }
}
