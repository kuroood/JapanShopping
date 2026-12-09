import SwiftUI

struct SummaryView: View {
    @EnvironmentObject private var store: ShoppingStore
    @EnvironmentObject private var settings: SettingsStore

    private struct GroupSummary: Identifiable {
        let id: String
        let name: String
        let amount: Int
        let batchIDs: [UUID]
        let pieces: Int
    }

    private var totalBase: Int { store.batches.reduce(0) { $0 + $1.baseTotal } }
    private var totalDiscount: Int { store.batches.reduce(0) { $0 + $1.discountTotal } }
    private var totalPaid: Int { store.batches.reduce(0) { $0 + $1.total } }
    private var totalPieces: Int { store.batches.reduce(0) { $0 + $1.pieceCount } }
    private var appliedCount: Int { store.batches.filter(\.refundApplied).count }
    private var receivedCount: Int { store.batches.filter(\.refundReceived).count }

    private var storeGroups: [GroupSummary] {
        grouped { $0.storeName.isEmpty ? "未命名店铺" : $0.storeName }
    }

    private var paymentGroups: [GroupSummary] {
        grouped { $0.paymentMethod.isEmpty ? "未选支付" : $0.paymentMethod }
    }

    private func grouped(by key: (ShoppingBatch) -> String) -> [GroupSummary] {
        var order: [String] = []
        var dict: [String: GroupSummary] = [:]
        for batch in store.batches {
            let name = key(batch)
            if let existing = dict[name] {
                dict[name] = GroupSummary(id: existing.id,
                                          name: existing.name,
                                          amount: existing.amount + batch.total,
                                          batchIDs: existing.batchIDs + [batch.id],
                                          pieces: existing.pieces + batch.pieceCount)
            } else {
                order.append(name)
                dict[name] = GroupSummary(id: name,
                                          name: name,
                                          amount: batch.total,
                                          batchIDs: [batch.id],
                                          pieces: batch.pieceCount)
            }
        }
        return order.compactMap { dict[$0] }.sorted { $0.amount > $1.amount }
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
                        row("原价合计", Money.yen(totalBase))
                        row("折扣合计", "−" + Money.yen(totalDiscount))
                        row("实付合计", Money.yen(totalPaid), bold: true)
                        row("约人民币", Money.rmb(Double(totalPaid) * settings.exchangeRate))
                        row("已申请退税", "\(appliedCount)/\(store.batches.count)")
                        row("退税已到账", "\(receivedCount)/\(store.batches.count)")
                    }

                    Section("按店铺") {
                        ForEach(storeGroups) { group in
                            NavigationLink {
                                GroupedBatchesView(title: group.name, batchIDs: group.batchIDs)
                            } label: {
                                groupRow(group)
                            }
                        }
                    }

                    Section("按支付方式") {
                        ForEach(paymentGroups) { group in
                            NavigationLink {
                                GroupedBatchesView(title: group.name, batchIDs: group.batchIDs)
                            } label: {
                                groupRow(group)
                            }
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

    private func groupRow(_ group: GroupSummary) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(group.name)
                Text("\(group.batchIDs.count) 个批次 · \(group.pieces) 件")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text(Money.yen(group.amount))
                .font(.footnote.weight(.medium))
        }
    }
}

/// 某个分组下的批次列表，可继续点进批次详情
struct GroupedBatchesView: View {
    let title: String
    let batchIDs: [UUID]

    @EnvironmentObject private var store: ShoppingStore

    var body: some View {
        List {
            ForEach(batchIDs, id: \.self) { id in
                if let index = store.batches.firstIndex(where: { $0.id == id }) {
                    NavigationLink {
                        BatchDetailView(batch: $store.batches[index])
                    } label: {
                        BatchRow(batch: store.batches[index])
                    }
                }
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
