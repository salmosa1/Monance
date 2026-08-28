import SwiftUI
import SwiftData

struct IncomeFormView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let profile: Profile

    @State private var amountText: String = ""
    @State private var selectedIncomeCategory: IncomeCategory?
    @State private var selectedAccount: Account?
    @State private var date: Date = .now
    @State private var note: String = ""
    @State private var currencyCode: String = ""
    @State private var exchangeRate: Decimal = 1
    @State private var showingMoreOptions = false
    @State private var errorMessage: String?

    private var activeAccounts: [Account] { profile.accounts.filter { $0.status == .active } }
    private var activeIncomeCategories: [IncomeCategory] { profile.incomeCategories.filter { $0.status == .active } }
    private var amount: Decimal? { Decimal(string: amountText.replacingOccurrences(of: ",", with: ".")) }

    var body: some View {
        Form {
            Section {
                TextField("0,00", text: $amountText)
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.center)
            }
            .listRowBackground(Color.clear)

            Section {
                Picker("Categoría de ingreso", selection: $selectedIncomeCategory) {
                    Text("Selecciona").tag(IncomeCategory?.none)
                    ForEach(activeIncomeCategories) { Text($0.name).tag(IncomeCategory?.some($0)) }
                }
                Picker("Cuenta receptora", selection: $selectedAccount) {
                    Text("Selecciona").tag(Account?.none)
                    ForEach(activeAccounts) { Text($0.name).tag(Account?.some($0)) }
                }
                DatePicker("Fecha", selection: $date)
                TextField("Concepto (opcional)", text: $note)
            }

            DisclosureGroup("Más opciones", isExpanded: $showingMoreOptions) {
                Picker("Divisa", selection: $currencyCode) {
                    ForEach(SupportedCurrency.common, id: \.self) { Text($0).tag($0) }
                }
                if currencyCode != profile.baseCurrencyCode {
                    TextField("Tipo de cambio a \(profile.baseCurrencyCode)", value: $exchangeRate, format: .number)
                        .keyboardType(.decimalPad)
                }
            }

            if let errorMessage {
                Text(errorMessage).foregroundStyle(.red).font(.footnote)
            }
        }
        .navigationTitle("Nuevo ingreso")
        .onAppear(perform: applyDefaults)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Guardar") { save() }
            }
        }
    }

    private func applyDefaults() {
        if let defaultID = profile.defaultIncomeAccountID,
           let match = activeAccounts.first(where: { $0.id == defaultID }) {
            selectedAccount = match
        } else {
            selectedAccount = activeAccounts.first
        }
        currencyCode = selectedAccount?.currencyCode ?? profile.baseCurrencyCode
    }

    private func save() {
        errorMessage = nil
        guard let amount, amount > 0 else {
            errorMessage = "El importe es obligatorio y debe ser mayor que cero."
            return
        }
        guard let account = selectedAccount else {
            errorMessage = "Selecciona una cuenta."
            return
        }
        guard let category = selectedIncomeCategory else {
            errorMessage = "Selecciona una categoría de ingreso."
            return
        }

        var baseAmount = amount
        if currencyCode != profile.baseCurrencyCode {
            guard exchangeRate > 0 else {
                errorMessage = "Falta el tipo de cambio a \(profile.baseCurrencyCode)."
                return
            }
            baseAmount = amount * exchangeRate
        }

        let transaction = Transaction.income(
            amount: amount, currencyCode: currencyCode, baseAmount: baseAmount, date: date,
            account: account, incomeCategory: category, note: note, profile: profile
        )
        if currencyCode != profile.baseCurrencyCode { transaction.exchangeRate = exchangeRate }

        context.insert(transaction)
        do {
            try context.save()
            dismiss()
        } catch {
            errorMessage = "No se pudo guardar. Inténtalo de nuevo."
        }
    }
}
