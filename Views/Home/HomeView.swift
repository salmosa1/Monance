import SwiftUI
import SwiftData

struct HomeView: View {
    let profile: Profile
    var onSwitchProfile: (Profile) -> Void

    @Query private var allProfiles: [Profile]
    @State private var showingProfileSwitcher = false
    @State private var hideAmounts = false

    private var accounts: [Account] {
        (profile.accounts).filter { $0.status == .active && $0.includeInNetWorth }
    }

    private var monthTransactions: [Transaction] {
        let calendar = Calendar.current
        let now = Date()
        return profile.transactions.filter {
            calendar.isDate($0.date, equalTo: now, toGranularity: .month)
        }
    }

    private var monthIncome: Decimal {
        monthTransactions.filter { $0.type == .income }.reduce(0) { $0 + $1.baseAmount }
    }

    private var monthExpense: Decimal {
        monthTransactions.filter { $0.type == .expense }.reduce(0) { $0 + $1.baseAmount }
    }

    private var totalBalance: Decimal {
        accounts.reduce(0) { $0 + $1.currentBalance(in: profile.transactions) }
    }

    var body: some View {
        List {
            Section {
                Button {
                    showingProfileSwitcher = true
                } label: {
                    HStack {
                        Circle().fill(Color(hex: profile.colorHex)).frame(width: 12, height: 12)
                        Text(profile.name).font(.headline)
                        Spacer()
                        Image(systemName: "chevron.up.chevron.down")
                    }
                }
                .foregroundStyle(.primary)
            }

            Section("Este mes") {
                amountRow("Saldo total", totalBalance)
                amountRow("Ingresos", monthIncome)
                amountRow("Gastos", monthExpense)
                amountRow("Ahorro", monthIncome - monthExpense)
            }

            Section("Distribución por categoría") {
                ForEach(ExpenseCategory.defaultOrder) { category in
                    let total = monthTransactions
                        .filter { $0.type == .expense && $0.derivedCategory == category }
                        .reduce(Decimal(0)) { $0 + $1.baseAmount }
                    HStack {
                        Label(category.rawValue, systemImage: category.systemImage)
                        Spacer()
                        Text(hideAmounts ? "•••" : CurrencyFormatter.format(total, currencyCode: profile.baseCurrencyCode))
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Section("Planificación") {
                Text("Presupuesto activo — próximamente")
                Text("Próximos movimientos previstos — próximamente")
                Text("Progreso de objetivos — próximamente")
            }
        }
        .navigationTitle("Inicio")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    hideAmounts.toggle()
                } label: {
                    Image(systemName: hideAmounts ? "eye.slash" : "eye")
                }
            }
        }
        .sheet(isPresented: $showingProfileSwitcher) {
            ProfileSwitcherSheet(profiles: allProfiles.filter { $0.status == .active },
                                  current: profile, onSelect: onSwitchProfile)
        }
    }

    @ViewBuilder
    private func amountRow(_ label: String, _ amount: Decimal) -> some View {
        HStack {
            Text(label)
            Spacer()
            Text(hideAmounts ? "•••" : CurrencyFormatter.format(amount, currencyCode: profile.baseCurrencyCode))
                .foregroundStyle(.secondary)
        }
    }
}

struct ProfileSwitcherSheet: View {
    @Environment(\.dismiss) private var dismiss
    let profiles: [Profile]
    let current: Profile
    var onSelect: (Profile) -> Void

    var body: some View {
        NavigationStack {
            List(profiles) { p in
                Button {
                    onSelect(p)
                    dismiss()
                } label: {
                    HStack {
                        Circle().fill(Color(hex: p.colorHex)).frame(width: 10, height: 10)
                        Text(p.name)
                        Spacer()
                        if p.id == current.id { Image(systemName: "checkmark") }
                    }
                }
                .foregroundStyle(.primary)
            }
            .navigationTitle("Cambiar perfil")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cerrar") { dismiss() } }
            }
        }
    }
}

extension Profile: Identifiable {}

extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex.trimmingCharacters(in: CharacterSet(charactersIn: "#")))
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        let r = Double((rgb >> 16) & 0xFF) / 255
        let g = Double((rgb >> 8) & 0xFF) / 255
        let b = Double(rgb & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}
