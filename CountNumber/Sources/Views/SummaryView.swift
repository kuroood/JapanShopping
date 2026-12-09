import SwiftUI

struct SummaryView: View {
    @EnvironmentObject private var store: ShoppingStore
    @EnvironmentObject private var settings: SettingsStore

    private var totalBase: Int { store.batches.reduce(0) { $0 + $1.baseTotal } }
    private var totalDiscount: Int { store.batches.reduce(0) { $0 + $1.discountTotal } }
    private var totalPaid: Int { store.batches.reduce(0) { $0 + $1.total } }
    private var totalPieces: Int { store.batches.reduce(0) { $0 + $1.pieceCount } }
    private var refundedCount: Int { store.batches.filter(\.refundCompleted).count }

    private struct PaymentTotal: Identifiable {
        let name: String
        let amount: Int
        var id: String { name }
    }

    private var paymentBreakdown: [PaymentTotal] {
        var dict: [String: Int] = [:]
        for batch in store.batches {
            let key = batch.paymentMethod.isEmpty ? "未选择" : batch.paymentMethod
            dict[key, default: 0] += batch.total
        }
        return dict
            .map { PaymentTotal(name: $0.key, amount: $0.value) }
            .sorted { $0.amount > $1.amount }
    }

    var body: some View {
        NavigationStack {
            List {
                if store.batches.isEmpty {
                    Text("还没有记录")
                        .foregroundStyle(.secondary)
                } else {
                    Section("总览") {
                        row("批次", "\(store.batches.count)")
                        row("商品件数", "\(totalPieces)")
                        row("原价合计", "¥\(totalBase.formatted())")
                        row("折扣合计", "−¥\(totalDiscount.formatted())")
                        row("实付合计", "¥\(totalPaid.formatted())", bold: true)
                        row("约人民币", String(format: "≈ ¥%.2f", Double(totalPaid) * settings.exchangeRate))
                        row("已退税批次", "\(refundedCount)/\(store.batches.count)")
                    }

                    Section("按支付方式") {
                        ForEach(paymentBreakdown) { entry in
                            row(entry.name, "¥\(entry.amount.formatted())")
                        }
                    }
                }
            }
            .navigationTitle("汇总")
        }
    }

    private func row(_ title: String, _ value: String, bold: Bool = false) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .fontWeight(bold ? .semibold : .regular)
                .foregroundStyle(bold ? Color.primary : Color.secondary)
        }
    }
}
