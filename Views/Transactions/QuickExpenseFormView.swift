import SwiftUI
import SwiftData

struct QuickExpenseFormView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let profile: Profile
    var prefill: (amount: Decimal?, subcategory: Subcategory?, note: String)? = nil

    // Orden de campos exacto según sección 9.3: Importe, Subcategoría, Categoría derivada,
    // Cuenta, Fecha, Concepto, Guardar. "Más opciones": divisa, tipo de cambio, etiquetas, periodificación.
    @State private var amountText: String = ""
    @State private var selectedSubcategory: Subcategory?
    @State private var selectedAccount: Account?
    @State private var date: Date = .now
    @State private var note: String = ""

    @State private var showingMoreOptions = false
    @State private var currencyCode: String = ""
    @State private var exchangeRate: Decimal = 1
    @State private var selectedTags: Set<Tag> = []

    @State private var showingNewAccountPrompt = false
    @State private var errorMessage: String?

    @FocusState private var amountFocused: Bool

    private var activeAccounts: [Account] { profile.accounts.filter { $0.status == .active } }
    private var activeSubcategories: [Subcategory] { profile.subcategories.filter { $0.status == .active } }

    private var amount: Decimal? {
        Decimal(string: amountText.replacingOccurrences(of: ",", with: "."))
    }

    private var derivedCategory: ExpenseCategory? { selectedSubcategory?.category }

    var body: some View {
        Form {
            Section {
                TextField("0,00", text: $amountText)
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .keyboardType(.decimalPad)
                    .focused($amountFocused)
                    .multilineTextAlignment(.center)
            }
            .listRowBackground(Color.clear)

            Section {
                Picker("Subcategoría", selection: $selectedSubcategory) {
                    Text("Selecciona").tag(Subcategory?.none)
                    ForEach(ExpenseCategory.defaultOrder) { category in
                        let subs = activeSubcategories.filter { $0.category == category }
                        if !subs.isEmpty {
                            Section(category.rawValue) {
                                ForEach(subs) { Text($0.name).tag(Subcategory?.some($0)) }
                            }
                        }
                    }
                }

                if let derivedCategory {
                    HStack {
                        Text("Categoría")
                        Spacer()
                        Label(derivedCategory.rawValue, systemImage: derivedCategory.systemImage)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Section {
                Picker("Cuenta", selection: $selectedAccount) {
                    Text("Selecciona").tag(Account?.none)
                    ForEach(activeAccounts) { Text($0.name).tag(Account?.some($0)) }
                }
                DatePicker("Fecha", selection: $date)
            }

            Section {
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
                Text("Etiquetas y periodificación — próximamente")
                    .foregroundStyle(.secondary)
            }

            if let errorMessage {
                Text(errorMessage).foregroundStyle(.red).font(.footnote)
            }
        }
        .navigationTitle("Nuevo gasto")
        .onAppear(perform: applyDefaults)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Guardar") { save() }
            }
        }
        .alert("No hay cuentas", isPresented: $showingNewAccountPrompt) {
            Button("OK") {}
        } message: {
            Text("Crea primero una cuenta desde Más > Cuentas para poder registrar movimientos.")
        }
    }

    /// Valores predeterminados (sección 9.3 "Valores predeterminados"):
    /// perfil actual, fecha/hora actuales, cuenta predeterminada o última usada,
    /// divisa de la cuenta o del perfil.
    private func applyDefaults() {
        amountFocused = true
        date = .now

        if activeAccounts.isEmpty {
            showingNewAccountPrompt = true
        } else if let defaultID = profile.defaultExpenseAccountID,
                  let match = activeAccounts.first(where: { $0.id == defaultID }) {
            selectedAccount = match
        } else {
            selectedAccount = activeAccounts.first
        }

        currencyCode = selectedAccount?.currencyCode ?? profile.baseCurrencyCode

        if let prefill {
            if let a = prefill.amount { amountText = "\(a)" }
            if let s = prefill.subcategory { selectedSubcategory = s }
            note = prefill.note
        }
    }

    /// Validaciones de la sección 9.3.
    private func save() {
        errorMessage = nil

        guard let amount, amount > 0 else {
            errorMessage = "El importe es obligatorio y debe ser mayor que cero."
            return
        }
        guard let account = selectedAccount, account.status == .active else {
            errorMessage = "Selecciona una cuenta activa."
            return
        }
        guard let subcategory = selectedSubcategory, subcategory.status == .active else {
            errorMessage = "Selecciona una subcategoría."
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

        let transaction = Transaction.expense(
            amount: amount, currencyCode: currencyCode, baseAmount: baseAmount, date: date,
            account: account, subcategory: subcategory, note: note, profile: profile
        )
        if currencyCode != profile.baseCurrencyCode { transaction.exchangeRate = exchangeRate }
        transaction.tags = Array(selectedTags)

        context.insert(transaction)
        do {
            try context.save()
            dismiss()
        } catch {
            errorMessage = "No se pudo guardar. Inténtalo de nuevo."
        }
    }
}
