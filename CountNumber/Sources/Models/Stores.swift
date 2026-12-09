import Combine
import Foundation

private let defaultPaymentMethods = ["现金", "信用卡", "银联", "Suica", "支付宝", "微信"]
private let defaultRefundPlatforms = ["店内免税", "Global Blue", "机场退税"]
private let defaultRefundMethods = ["现金", "退回信用卡", "支付宝"]

@MainActor
final class ShoppingStore: ObservableObject {
    @Published var batches: [ShoppingBatch] = [] {
        didSet { save() }
    }

    private let fileURL: URL = {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return dir.appendingPathComponent("batches.json")
    }()

    init() {
        load()
    }

    @discardableResult
    func addBatch() -> UUID {
        let batch = ShoppingBatch()
        batches.insert(batch, at: 0)
        return batch.id
    }

    func deleteBatches(at offsets: IndexSet) {
        for index in offsets where batches.indices.contains(index) {
            batches[index].items.forEach { ImageStore.delete($0.imageFileName) }
        }
        batches.remove(atOffsets: offsets)
    }

    func deleteBatch(id: UUID) {
        guard let batch = batches.first(where: { $0.id == id }) else { return }
        batch.items.forEach { ImageStore.delete($0.imageFileName) }
        batches.removeAll { $0.id == id }
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(batches)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            print("保存购物清单失败：\(error)")
        }
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        guard let decoded = try? JSONDecoder().decode([ShoppingBatch].self, from: data) else { return }
        batches = decoded
    }
}

@MainActor
final class SettingsStore: ObservableObject {
    @Published var paymentMethods: [String] = defaultPaymentMethods {
        didSet { save() }
    }

    @Published var refundPlatforms: [String] = defaultRefundPlatforms {
        didSet { save() }
    }

    @Published var refundMethods: [String] = defaultRefundMethods {
        didSet { save() }
    }

    /// 1 日元 ≈ 多少人民币
    @Published var exchangeRate: Double = 0.048 {
        didSet { save() }
    }

    private let fileURL: URL = {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return dir.appendingPathComponent("settings.json")
    }()

    private struct SettingsData: Codable {
        var paymentMethods: [String]
        var refundPlatforms: [String]
        var refundMethods: [String]
        var exchangeRate: Double

        private enum CodingKeys: String, CodingKey {
            case paymentMethods, refundPlatforms, refundMethods, exchangeRate
        }

        init(paymentMethods: [String], refundPlatforms: [String], refundMethods: [String], exchangeRate: Double) {
            self.paymentMethods = paymentMethods
            self.refundPlatforms = refundPlatforms
            self.refundMethods = refundMethods
            self.exchangeRate = exchangeRate
        }

        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            paymentMethods = try container.decodeIfPresent([String].self, forKey: .paymentMethods) ?? defaultPaymentMethods
            refundPlatforms = try container.decodeIfPresent([String].self, forKey: .refundPlatforms) ?? defaultRefundPlatforms
            refundMethods = try container.decodeIfPresent([String].self, forKey: .refundMethods) ?? defaultRefundMethods
            exchangeRate = try container.decodeIfPresent(Double.self, forKey: .exchangeRate) ?? 0.048
        }
    }

    init() {
        load()
    }

    private func save() {
        let data = SettingsData(paymentMethods: paymentMethods,
                                refundPlatforms: refundPlatforms,
                                refundMethods: refundMethods,
                                exchangeRate: exchangeRate)
        guard let encoded = try? JSONEncoder().encode(data) else { return }
        try? encoded.write(to: fileURL, options: .atomic)
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let decoded = try? JSONDecoder().decode(SettingsData.self, from: data) else { return }
        paymentMethods = decoded.paymentMethods
        refundPlatforms = decoded.refundPlatforms
        refundMethods = decoded.refundMethods
        exchangeRate = decoded.exchangeRate
    }
}
