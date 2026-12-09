import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var settings: SettingsStore
    @State private var newPayment = ""
    @State private var newRefund = ""
    @State private var newRefundMethod = ""
    @FocusState private var focusedField: Field?

    private enum Field: Hashable {
        case rate
        case payment(Int)
        case refund(Int)
        case refundMethod(Int)
        case newPayment
        case newRefund
        case newRefundMethod
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("汇率") {
                    HStack {
                        Text("1 日元 =")
                        TextField("0.048", value: $settings.exchangeRate, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .focused($focusedField, equals: .rate)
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
                                .focused($focusedField, equals: .payment(index))
                            Button {
                                focusedField = nil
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
                            .focused($focusedField, equals: .newPayment)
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
                                .focused($focusedField, equals: .refund(index))
                            Button {
                                focusedField = nil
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
                            .focused($focusedField, equals: .newRefund)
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

                Section("退税方式") {
                    ForEach(settings.refundMethods.indices, id: \.self) { index in
                        HStack {
                            TextField("名称",
                                      text: Binding(get: { settings.refundMethods[index] },
                                                    set: { settings.refundMethods[index] = $0 }))
                                .focused($focusedField, equals: .refundMethod(index))
                            Button {
                                focusedField = nil
                                settings.refundMethods.remove(at: index)
                            } label: {
                                Image(systemName: "trash")
                                    .foregroundStyle(.red)
                            }
                            .buttonStyle(.borderless)
                        }
                    }

                    HStack {
                        TextField("新增退税方式", text: $newRefundMethod)
                            .focused($focusedField, equals: .newRefundMethod)
                        Button("添加") {
                            let name = newRefundMethod.trimmingCharacters(in: .whitespacesAndNewlines)
                            if !name.isEmpty, !settings.refundMethods.contains(name) {
                                settings.refundMethods.append(name)
                            }
                            newRefundMethod = ""
                        }
                        .buttonStyle(.borderless)
                    }
                }
            }
            .navigationTitle("设置")
            .scrollDismissesKeyboard(.interactively)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("完成") { focusedField = nil }
                }
            }
        }
    }
}
