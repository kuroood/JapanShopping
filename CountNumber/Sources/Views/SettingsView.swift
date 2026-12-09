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
                    ForEach(settings.paymentMethods, id: \.self) { method in
                        Text(method)
                    }
                    .onDelete { settings.paymentMethods.remove(atOffsets: $0) }

                    HStack {
                        TextField("新增支付方式", text: $newPayment)
                        Button("添加") {
                            let name = newPayment.trimmingCharacters(in: .whitespacesAndNewlines)
                            if !name.isEmpty, !settings.paymentMethods.contains(name) {
                                settings.paymentMethods.append(name)
                            }
                            newPayment = ""
                        }
                    }
                }

                Section("退税平台") {
                    ForEach(settings.refundPlatforms, id: \.self) { platform in
                        Text(platform)
                    }
                    .onDelete { settings.refundPlatforms.remove(atOffsets: $0) }

                    HStack {
                        TextField("新增退税平台", text: $newRefund)
                        Button("添加") {
                            let name = newRefund.trimmingCharacters(in: .whitespacesAndNewlines)
                            if !name.isEmpty, !settings.refundPlatforms.contains(name) {
                                settings.refundPlatforms.append(name)
                            }
                            newRefund = ""
                        }
                    }
                }
            }
            .navigationTitle("设置")
        }
    }
}
