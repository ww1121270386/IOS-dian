import SwiftUI

struct ExpensesView: View {
    @EnvironmentObject private var store: Store
    @State private var showForm = false
    @State private var editing: Expense? = nil

    private var totalCost: Double {
        (store.currentVehicle?.purchasePrice ?? 0) + store.overview.totalCost
    }

    private var perDay: Double {
        guard totalCost > 0 else { return 0 }
        let pd = store.currentVehicle?.purchaseDate ?? ""
        guard !pd.isEmpty, let d = Calc.parse(pd) else { return 0 }
        let cal = Calendar.current
        let days = cal.dateComponents([.day], from: cal.startOfDay(for: d), to: cal.startOfDay(for: Date())).day ?? 0
        return totalCost / Double(max(1, days + 1))
    }

    private var perKm: Double {
        let dist = store.overview.totalDistance
        return dist > 0 ? totalCost / dist : 0
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        statBox("元/天", Calc.num(perDay, 2), "总成本÷天数")
                        statBox("元/km", Calc.num(perKm, 2), "总成本÷里程")
                    }
                    HStack {
                        costItem("购车", "¥" + Calc.num(store.currentVehicle?.purchasePrice ?? 0, 0))
                        costItem("充电", "¥" + Calc.num(store.overview.totalChargeCost, 2))
                        costItem("其他费用", "¥" + Calc.num(store.overview.totalOtherCost, 2))
                    }
                } header: {
                    HStack {
                        Text("持有成本")
                        Spacer()
                        Text(totalCost > 0 ? "购车+充电+其他费用" : "暂无成本数据")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }

                Section {
                    if store.expenses.isEmpty {
                        Text("还没有费用记录").font(.footnote).foregroundStyle(.secondary)
                    } else {
                        ForEach(store.expenses) { e in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(e.type).font(.subheadline)
                                    Text(e.notes.isEmpty ? e.date : e.date + " · " + e.notes)
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text("¥" + Calc.num(e.amount, 2)).font(.subheadline).fontWeight(.medium)
                            }
                            .contentShape(Rectangle())
                            .onTapGesture { editing = e }
                        }
                        .onDelete { idx in
                            for i in idx { store.deleteExpense(store.expenses[i].id) }
                        }
                    }
                } header: {
                    HStack {
                        Text("费用明细")
                        Spacer()
                        Text("点击条目可编辑").font(.caption2).foregroundStyle(.secondary)
                    }
                }
            }
            .sheet(item: $editing) { e in ExpenseFormView(editing: e) }
            .navigationTitle("费用")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        editing = nil
                        showForm = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showForm) { ExpenseFormView() }
        }
    }

    private func statBox(_ title: String, _ value: String, _ caption: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value).font(.title3).fontWeight(.bold)
            Text(title).font(.caption2).foregroundStyle(.secondary)
            Text(caption).font(.caption2).foregroundStyle(Theme.green)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func costItem(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.caption2).foregroundStyle(.secondary)
            Text(value).font(.subheadline).fontWeight(.medium)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
