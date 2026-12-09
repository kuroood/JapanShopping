import SwiftUI

struct BatchDetailView: View {
    @Binding var batch: ShoppingBatch

    @EnvironmentObject private var store: ShoppingStore
    @EnvironmentObject private var settings: SettingsStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Form {
            Section("店铺") {
                TextField("店铺名称", text: $batch.storeName)
                DatePicker("时间", selection: $batch.createdAt)
            }

            Section("商品") {
                ForEach($batch.items) { $item in
                    NavigationLink {
                        ItemEditorView(item: $item)
                    } label: {
                        ItemRow(item: item)
                    }
                }
                .onDelete { batch.items.remove(atOffsets: $0) }

                Button {
                    batch.items.append(ShoppingItem())
                } label: {
                    Label("添加商品", systemImage: "plus.circle")
                }
            }

            Section("支付") {
                Picker("支付方式", selection: $batch.paymentMethod) {
                    Text("未选择").tag("")
                    ForEach(settings.paymentMethods, id: \.self) { method in
                        Text(method).tag(method)
                    }
                }
            }

            Section("退税") {
                Toggle("已申请退税", isOn: $batch.refundApplied)
                if batch.refundApplied {
                    Picker("退税平台", selection: $batch.refundPlatform) {
                        Text("未选择").tag("")
                        ForEach(settings.refundPlatforms, id: \.self) { platform in
                            Text(platform).tag(platform)
                        }
                    }
                }

                Toggle("退税已到账", isOn: $batch.refundReceived)
                if batch.refundReceived {
                    Picker("退税方式", selection: $batch.refundMethod) {
                        Text("未选择").tag("")
                        ForEach(settings.refundMethods, id: \.self) { method in
                            Text(method).tag(method)
                        }
                    }
                }
            }
            .onChange(of: batch.refundReceived) { received in
                if received { batch.refundApplied = true }
            }

            Section("合计") {
                totalRow("原价合计", value: batch.baseTotal, negative: false)
                totalRow("折扣合计", value: batch.discountTotal, negative: true)
                totalRow("实付合计", value: batch.total, negative: false, bold: true)
                HStack {
                    Text("约人民币")
                    Spacer()
                    Text(Money.rmb(Double(batch.total) * settings.exchangeRate))
                        .foregroundStyle(.secondary)
                }
                .font(.footnote)
            }

            Section {
                Button("删除本批次", role: .destructive) {
                    store.deleteBatch(id: batch.id)
                    dismiss()
                }
            }
        }
        .navigationTitle(batch.storeName.isEmpty ? "未命名店铺" : batch.storeName)
        .navigationBarTitleDisplayMode(.inline)
        .scrollDismissesKeyboard(.interactively)
        .keyboardDoneButton()
    }

    private func totalRow(_ title: String,
                          value: Int,
                          negative: Bool,
                          bold: Bool = false) -> some View {
        HStack {
            Text(title)
                .fontWeight(bold ? .semibold : .regular)
            Spacer()
            Text((negative && value > 0 ? "−" : "") + Money.yen(value))
                .fontWeight(bold ? .semibold : .regular)
                .foregroundStyle(negative && value > 0 ? Color.red : Color.primary)
        }
    }
}
