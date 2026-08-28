import SwiftUI
import SwiftData

struct TransactionListView: View {
    let profile: Profile

    @State private var searchText: String = ""
    @State private var typeFilter: TransactionType?
    @State private var accountFilter: Account?

    private var filtered: [Transaction] {
        profile.transactions
            .filter { typeFilter == nil || $0.type == typeFilter }
            .filter { accountFilter == nil || $0.account?.id == accountFilter?.id
                      || $0.fromAccount?.id == accountFilter?.id || $0.toAccount?.id == accountFilter?.id }
            .filter { searchText.isEmpty || $0.note.localizedCaseInsensitiveContains(searchText) }
            .sorted { $0.date > $1.date }
    }

    private var groupedByDay: [(Date, [Transaction])] {
        let grouped = Dictionary(grouping: filtered) { Calendar.current.startOfDay(for: $0.date) }
        return grouped.sorted { $0.key > $1.key }
    }

    var body: some View {
        List {
            Section {
                Picker("Tipo", selection: $typeFilter) {
                    Text("Todos").tag(TransactionType?.none)
                    ForEach(TransactionType.allCases) { Text($0.rawValue).tag(TransactionType?.some($0)) }
                }
                Picker("Cuenta", selection: $accountFilter) {
                    Text("Todas").tag(Account?.none)
                    ForEach(profile.accounts) { Text($0.name).tag(Account?.some($0)) }
                }
            }

            ForEach(groupedByDay, id: \.0) { day, transactions in
                Section(day.formatted(date: .abbreviated, time: .omitted)) {
                    ForEach(transactions) { transaction in
                        TransactionRow(transaction: transaction, profile: profile)
                    }
                }
            }

            if filtered.isEmpty {
                ContentUnavailableView("Sin movimientos", systemImage: "list.bullet",
                                        description: Text("Registra tu primer gasto, ingreso o transferencia."))
            }
        }
        .searchable(text: $searchText, prompt: "Buscar en concepto")
        .navigationTitle("Movimientos")
    }
}

struct TransactionRow: View {
    let transaction: Transaction
    let profile: Profile

    var body: some View {
        HStack {
            icon
            VStack(alignment: .leading) {
                Text(title)
                if !transaction.note.isEmpty {
                    Text(transaction.note).font(.caption).foregroundStyle(.secondary)
                }
            }
            Spacer()
            Text(amountLabel)
                .foregroundStyle(color)
        }
    }

    private var icon: some View {
        Group {
            switch transaction.type {
            case .expense:
                Image(systemName: transaction.derivedCategory?.systemImage ?? "minus.circle")
            case .income:
                Image(systemName: "plus.circle")
            case .transfer:
                Image(systemName: "arrow.left.arrow.right")
            }
        }
        .foregroundStyle(.tint)
    }

    private var title: String {
        switch transaction.type {
        case .expense: return transaction.subcategory?.name ?? "Gasto"
        case .income: return transaction.incomeCategory?.name ?? "Ingreso"
        case .transfer: return "\(transaction.fromAccount?.name ?? "") → \(transaction.toAccount?.name ?? "")"
        }
    }

    private var amountLabel: String {
        let sign = transaction.type == .expense ? "-" : (transaction.type == .income ? "+" : "")
        return sign + CurrencyFormatter.format(transaction.baseAmount, currencyCode: profile.baseCurrencyCode)
    }

    private var color: Color {
        switch transaction.type {
        case .expense: return .red
        case .income: return .green
        case .transfer: return .secondary
        }
    }
}
