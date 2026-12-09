import SwiftUI

struct BatchListView: View {
    @EnvironmentObject private var store: ShoppingStore
    @State private var path: [UUID] = []

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if store.batches.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "cart")
                            .font(.largeTitle)
                            .foregroundStyle(.secondary)
                        Text("还没有购物批次")
                            .font(.headline)
                        Text("点右上角 + 新建一次购物记录")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach($store.batches) { $batch in
                            NavigationLink(value: batch.id) {
                                BatchRow(batch: batch)
                            }
                        }
                        .onDelete { store.deleteBatches(at: $0) }
                    }
                }
            }
            .navigationTitle("购物清单")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        path.append(store.addBatch())
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .navigationDestination(for: UUID.self) { id in
                if let index = store.batches.firstIndex(where: { $0.id == id }) {
                    BatchDetailView(batch: $store.batches[index])
                } else {
                    Text("批次不存在")
                }
            }
        }
    }
}
