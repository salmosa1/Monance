import SwiftUI
import SwiftData

struct AccountListView: View {
    let profile: Profile
    @State private var showingNewAccount = false
    @State private var showArchived = false

    private var accounts: [Account] {
        profile.accounts
            .filter { showArchived || $0.status == .active }
            .sorted { $0.displayOrder < $1.displayOrder }
    }

    var body: some View {
        List {
            ForEach(accounts) { account in
                NavigationLink {
                    AccountFormView(profile: profile, account: account)
                } label: {
                    HStack {
                        Image(systemName: account.type.systemImage)
                            .foregroundStyle(.tint)
                        VStack(alignment: .leading) {
                            Text(account.name)
                            Text(account.type.rawValue)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        let balance = account.currentBalance(in: profile.transactions)
                        Text(account.type.representsDebt
                             ? CurrencyFormatter.debtLabel(balance: balance, currencyCode: account.currencyCode)
                             : CurrencyFormatter.format(balance, currencyCode: account.currencyCode))
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Toggle("Mostrar archivadas", isOn: $showArchived)
        }
        .navigationTitle("Cuentas")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showingNewAccount = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $showingNewAccount) {
            NavigationStack { AccountFormView(profile: profile, account: nil) }
        }
    }
}

struct AccountFormView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let profile: Profile
    let account: Account?

    @State private var name: String = ""
    @State private var type: AccountType = .checking
    @State private var currencyCode: String
    @State private var initialBalance: Decimal = 0
    @State private var initialBalanceDate: Date = .now
    @State private var includeInNetWorth: Bool = true
    @State private var isDefaultForExpenses: Bool = false
    @State private var isDefaultForIncome: Bool = false

    init(profile: Profile, account: Account?) {
        self.profile = profile
        self.account = account
        _currencyCode = State(initialValue: account?.currencyCode ?? profile.baseCurrencyCode)
        if let account {
            _name = State(initialValue: account.name)
            _type = State(initialValue: account.type)
            _initialBalance = State(initialValue: account.initialBalance)
            _initialBalanceDate = State(initialValue: account.initialBalanceDate)
            _includeInNetWorth = State(initialValue: account.includeInNetWorth)
            _isDefaultForExpenses = State(initialValue: account.isDefaultForExpenses)
            _isDefaultForIncome = State(initialValue: account.isDefaultForIncome)
        }
    }

    var body: some View {
        Form {
            Section {
                TextField("Nombre", text: $name)
                Picker("Tipo", selection: $type) {
                    ForEach(AccountType.allCases) { Text($0.rawValue).tag($0) }
                }
                Picker("Divisa", selection: $currencyCode) {
                    ForEach(SupportedCurrency.common, id: \.self) { Text($0).tag($0) }
                }
            }

            Section("Saldo inicial") {
                TextField("Importe", value: $initialBalance, format: .number)
                    .keyboardType(.decimalPad)
                DatePicker("Fecha", selection: $initialBalanceDate, displayedComponents: .date)
            }

            Section {
                Toggle("Incluir en patrimonio", isOn: $includeInNetWorth)
                Toggle("Predeterminada para gastos", isOn: $isDefaultForExpenses)
                Toggle("Predeterminada para ingresos", isOn: $isDefaultForIncome)
            }

            if account != nil {
                Section {
                    Button("Archivar cuenta", role: .destructive) { archive() }
                }
            }
        }
        .navigationTitle(account == nil ? "Nueva cuenta" : "Editar cuenta")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Guardar") { save() }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
    }

    private func save() {
        let target = account ?? Account(name: name, type: type, currencyCode: currencyCode, profile: profile)
        target.name = name
        target.type = type
        target.currencyCode = currencyCode
        target.initialBalance = initialBalance
        target.initialBalanceDate = initialBalanceDate
        target.includeInNetWorth = includeInNetWorth
        target.isDefaultForExpenses = isDefaultForExpenses
        target.isDefaultForIncome = isDefaultForIncome

        if account == nil {
            context.insert(target)
        }
        if isDefaultForExpenses { profile.defaultExpenseAccountID = target.id }
        if isDefaultForIncome { profile.defaultIncomeAccountID = target.id }

        try? context.save()
        dismiss()
    }

    /// Una cuenta con movimientos no puede eliminarse directamente (sección 8.5): se archiva.
    private func archive() {
        account?.status = .archived
        try? context.save()
        dismiss()
    }
}
