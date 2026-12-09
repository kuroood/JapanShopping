import SwiftUI
import UIKit

struct ItemEditorView: View {
    @Binding var item: ShoppingItem

    @State private var image: UIImage?
    @State private var pickerSource: PickerSource?

    private enum PickerSource: String, Identifiable {
        case camera
        case library

        var id: String { rawValue }
    }

    private let calcKeys: [[String]] = [
        ["7", "8", "9", "÷"],
        ["4", "5", "6", "×"],
        ["1", "2", "3", "−"],
        ["0", ".", "(", ")"]
    ]

    var body: some View {
        Form {
            Section("照片") {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 220)
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                HStack {
                    Button("拍照") {
                        if UIImagePickerController.isSourceTypeAvailable(.camera) {
                            pickerSource = .camera
                        }
                    }
                    Button("从相册选择") { pickerSource = .library }
                    Spacer()
                    if item.imageFileName != nil {
                        Button("删除照片", role: .destructive) {
                            ImageStore.delete(item.imageFileName)
                            item.imageFileName = nil
                            image = nil
                        }
                    }
                }
                .buttonStyle(.borderless)
            }

            Section("商品") {
                TextField("名称（可选）", text: $item.name)

                HStack {
                    Text("单价（日元）")
                    Spacer()
                    TextField("0", value: $item.unitPrice, format: .number)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                }

                HStack {
                    Text("数量")
                    Spacer()
                    TextField("1", value: $item.quantity, format: .number)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                }
            }

            Section("金额") {
                HStack {
                    Text("\(item.unitPrice.formatted()) × \(item.quantity)")
                    Spacer()
                    Text("¥\(item.baseAmount.formatted())")
                        .foregroundStyle(.secondary)
                }

                Picker("折扣类型", selection: $item.discountType) {
                    ForEach(DiscountType.allCases) { type in
                        Text(type.label).tag(type)
                    }
                }

                HStack {
                    Text(item.discountType == .amount ? "折扣金额（日元）" : "折扣百分比（%）")
                    Spacer()
                    TextField("0", value: $item.discountValue, format: .number)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                }
                .disabled(item.useManualExpression)

                Toggle("手动覆盖计算式", isOn: $item.useManualExpression)

                if item.useManualExpression {
                    expressionSection
                }

                HStack {
                    Text("小计")
                        .fontWeight(.semibold)
                    Spacer()
                    Text("¥\(item.subtotal.formatted())")
                        .fontWeight(.semibold)
                }
            }
        }
        .navigationTitle(item.name.isEmpty ? "商品" : item.name)
        .navigationBarTitleDisplayMode(.inline)
        .scrollDismissesKeyboard(.interactively)
        .keyboardDoneButton()
        .onAppear {
            if image == nil, let name = item.imageFileName {
                image = ImageStore.load(name)
            }
        }
        .onChange(of: item.useManualExpression) { isOn in
            if isOn, item.expression.isEmpty {
                item.expression = "\(item.unitPrice)*\(item.quantity)"
            }
        }
        .sheet(item: $pickerSource) { source in
            ImagePicker(sourceType: source == .camera ? .camera : .photoLibrary) { picked in
                save(picked)
            }
        }
    }

    private var expressionSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            TextField("例如 1550*2-500", text: $item.expression)
                .keyboardType(.numbersAndPunctuation)
                .textFieldStyle(.roundedBorder)

            HStack {
                Text("计算结果")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                if let result = item.manualResult {
                    Text("¥\(Int(result.rounded()).formatted())")
                        .font(.footnote.weight(.semibold))
                } else {
                    Text("表达式无效")
                        .font(.footnote)
                        .foregroundStyle(.red)
                }
            }

            VStack(spacing: 6) {
                ForEach(calcKeys, id: \.self) { row in
                    HStack(spacing: 6) {
                        ForEach(row, id: \.self) { key in
                            Button(key) {
                                item.expression += insertText(for: key)
                            }
                            .frame(maxWidth: .infinity, minHeight: 36)
                            .buttonStyle(.bordered)
                        }
                    }
                }

                HStack(spacing: 6) {
                    Button("+") { item.expression += "+" }
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .buttonStyle(.bordered)
                    Button("⌫") {
                        if !item.expression.isEmpty {
                            item.expression.removeLast()
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 36)
                    .buttonStyle(.bordered)
                    Button("C") { item.expression = "" }
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .buttonStyle(.bordered)
                }
            }
            .padding(.top, 2)
        }
        .padding(.vertical, 4)
    }

    private func insertText(for key: String) -> String {
        switch key {
        case "×": return "*"
        case "÷": return "/"
        case "−": return "-"
        default: return key
        }
    }

    private func save(_ picked: UIImage) {
        ImageStore.delete(item.imageFileName)
        if let name = ImageStore.save(picked) {
            item.imageFileName = name
            image = picked
        }
    }
}
