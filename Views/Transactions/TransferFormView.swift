import SwiftUI
import SwiftData

struct TransferFormView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let profile: Profile

    @State private var fromAccount: Account?
    @State private var toAccount: Account?
    @State private var sentAmountText: String = ""
    @State private var receivedAmountText: String = ""
    @State private var date: Date = .now
    @State private var note: String = ""
    @State private var feeAmountText: String = ""
    @State private var feeSubcategory: Subcategory?
    @State private var errorMessage: String?

    private var activeAccounts: [Account] { profile.accounts.filter { $0.status == .active } }
    private var activeSubcategories: [Subcategory] { profile.subcategories.filter { $0.status == .active } }
    private var sentAmount: Decimal? { Decimal(string: sentAmountText.replacingOccurrences(of: ",", with: ".")) }
    private var receivedAmount: Decimal? { Decimal(string: receivedAmountText.replacingOccurrences(of: ",", with: ".")) }
    private var feeAmount: Decimal? { Decimal(string: feeAmountText.replacingOccurrences(of: ",", with: ".")) }

    private var isMultiCurrency: Bool {
        guard let fromAccount, let toAccount else { return false }
        return fromAccount.currencyCode != toAccount.currencyCode
    }

    var body: some View {
        Form {
            Section {
                Picker("Cuenta origen", selection: $fromAccount) {
                    Text("Selecciona").tag(Account?.none)
                    ForEach(activeAccounts) { Text($0.name).tag(Account?.some($0)) }
                }
                Picker("Cuenta destino", selection: $toAccount) {
                    Text("Selecciona").tag(Account?.none)
                    ForEach(activeAccounts.filter { $0.id != fromAccount?.id }) {
                        Text($0.name).tag(Account?.some($0))
                    }
                }
            }

            Section {
                TextField("Importe enviado", text: $sentAmountText)
                    .keyboardType(.decimalPad)
                if isMultiCurrency {
                    TextField("Importe recibido (\(toAccount?.currencyCode ?? ""))", text: $receivedAmountText)
                        .keyboardType(.decimalPad)
                }
                DatePicker("Fecha", selection: $date)
                TextField("Concepto (opcional)", text: $note)
            }

            Section("Comisión (opcional)") {
                TextField("Importe de la comisión", text: $feeAmountText)
                    .keyboardType(.decimalPad)
                if feeAmount != nil {
                    Picker("Subcategoría de la comisión", selection: $feeSubcategory) {
                        Text("Selecciona").tag(Subcategory?.none)
                        ForEach(activeSubcategories) { Text($0.name).tag(Subcategory?.some($0)) }
                    }
                }
            }

            if let errorMessage {
                Text(errorMessage).foregroundStyle(.red).font(.footnote)
            }
        }
        .navigationTitle("Nueva transferencia")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Guardar") { save() }
            }
        }
    }

    /// Reglas sección 9.5: origen y destino del mismo perfil, no pueden ser la misma cuenta,
    /// no cuenta como gasto ni ingreso, comisión opcional genera un gasto enlazado aparte.
    private func save() {
        errorMessage = nil

        guard let fromAccount, let toAccount else {
            errorMessage = "Selecciona cuenta origen y destino."
            return
        }
        guard fromAccount.id != toAccount.id else {
            errorMessage = "El origen y el destino no pueden ser la misma cuenta."
            return
        }
        guard let sentAmount, sentAmount > 0 else {
            errorMessage = "El importe enviado es obligatorio y debe ser mayor que cero."
            return
        }

        var received = sentAmount
        if isMultiCurrency {
            guard let receivedAmount, receivedAmount > 0 else {
                errorMessage = "Indica el importe recibido en \(toAccount.currencyCode)."
                return
            }
            received = receivedAmount
        }

        let transfer = Transaction.transfer(
            sent: sentAmount, received: received, currencyCode: fromAccount.currencyCode,
            date: date, from: fromAccount, to: toAccount, note: note, profile: profile
        )
        context.insert(transfer)

        if let feeAmount, feeAmount > 0 {
            guard let feeSubcategory else {
                errorMessage = "Selecciona una subcategoría para la comisión."
                context.delete(transfer)
                return
            }
            let feeTransaction = Transaction.expense(
                amount: feeAmount, currencyCode: fromAccount.currencyCode, baseAmount: feeAmount,
                date: date, account: fromAccount, subcategory: feeSubcategory,
                note: "Comisión de transferencia", profile: profile
            )
            context.insert(feeTransaction)
            transfer.linkedFeeTransactionID = feeTransaction.id
        }

        do {
            try context.save()
            dismiss()
        } catch {
            errorMessage = "No se pudo guardar. Inténtalo de nuevo."
        }
    }
}
