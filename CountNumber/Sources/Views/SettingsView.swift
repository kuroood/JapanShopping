import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var settings: SettingsStore
    @State private var newPayment = ""
    @State private var newRefund = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("汇率") {
                    HStack {
                        Text("1 日元 =")
                        TextField("0.048", value: $settings.exchangeRate, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                        Text("人民币")
                    }
                    Text("仅用于换算展示，不影响日元金额记录")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                Section("支付方式") {
                    ForEach(settings.paymentMethods.indices, id: \.self) { index in
                        HStack {
                            TextField("名称",
                                      text: Binding(get: { settings.paymentMethods[index] },
                                                    set: { settings.paymentMethods[index] = $0 }))
                            Button {
                                dismissKeyboard()
                                settings.paymentMethods.remove(at: index)
                            } label: {
                                Image(systemName: "trash")
                                    .foregroundStyle(.red)
                            }
                            .buttonStyle(.borderless)
                        }
                    }

                    HStack {
                        TextField("新增支付方式", text: $newPayment)
                        Button("添加") {
                            let name = newPayment.trimmingCharacters(in: .whitespacesAndNewlines)
                            if !name.isEmpty, !settings.paymentMethods.contains(name) {
                                settings.paymentMethods.append(name)
                            }
                            newPayment = ""
                        }
                        .buttonStyle(.borderless)
                    }
                }

                Section("退税平台") {
                    ForEach(settings.refundPlatforms.indices, id: \.self) { index in
                        HStack {
                            TextField("名称",
                                      text: Binding(get: { settings.refundPlatforms[index] },
                                                    set: { settings.refundPlatforms[index] = $0 }))
                            Button {
                                dismissKeyboard()
                                settings.refundPlatforms.remove(at: index)
                            } label: {
                                Image(systemName: "trash")
                                    .foregroundStyle(.red)
                            }
                            .buttonStyle(.borderless)
                        }
                    }

                    HStack {
                        TextField("新增退税平台", text: $newRefund)
                        Button("添加") {
                            let name = newRefund.trimmingCharacters(in: .whitespacesAndNewlines)
                            if !name.isEmpty, !settings.refundPlatforms.contains(name) {
                                settings.refundPlatforms.append(name)
                            }
                            newRefund = ""
                        }
                        .buttonStyle(.borderless)
                    }
                }
            }
            .navigationTitle("设置")
            .scrollDismissesKeyboard(.interactively)
            .keyboardDoneButton()
        }
    }
}
