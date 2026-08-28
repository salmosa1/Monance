import Foundation
import SwiftData

/// Movimiento financiero (sección 9.2). Modela gasto, ingreso y transferencia en una única
/// entidad para poder editar una transferencia "como una unidad" (sección 9.6) sin exponer
/// dos registros independientes, tal y como exige el análisis funcional.
@Model
final class Transaction {
    var id: UUID = UUID()
    var typeRaw: String = TransactionType.expense.rawValue
    var date: Date = Date.now

    // Importe en divisa original y equivalente en divisa base del perfil (sección 11).
    var originalAmount: Decimal = 0
    var originalCurrencyCode: String = "EUR"
    var baseAmount: Decimal = 0
    var exchangeRate: Decimal? = nil

    var note: String = ""
    var originRaw: String = TransactionOrigin.manual.rawValue
    var createdAt: Date = Date.now
    var updatedAt: Date = Date.now

    // MARK: - Gasto / Ingreso
    /// Cuenta afectada cuando el tipo es gasto o ingreso.
    var account: Account?
    /// Subcategoría obligatoria para gastos (sección 9.3). La categoría se deriva de ella.
    var subcategory: Subcategory?
    /// Categoría de ingreso (catálogo independiente, sección 9.4).
    var incomeCategory: IncomeCategory?

    // MARK: - Transferencia (sección 9.5)
    var fromAccount: Account?
    var toAccount: Account?
    /// Importe enviado / recibido, para permitir transferencias multidivisa.
    var sentAmount: Decimal? = nil
    var receivedAmount: Decimal? = nil
    /// Gasto de comisión enlazado, generado aparte para no duplicar contabilización (9.5).
    var linkedFeeTransactionID: UUID? = nil

    // MARK: - Relaciones transversales
    var profile: Profile?
    var tags: [Tag] = []

    // MARK: - Periodificación (Hito 2, referenciado en 9.3 "Más opciones")
    var isPeriodified: Bool = false

    var type: TransactionType {
        get { TransactionType(rawValue: typeRaw) ?? .expense }
        set { typeRaw = newValue.rawValue }
    }

    var origin: TransactionOrigin {
        get { TransactionOrigin(rawValue: originRaw) ?? .manual }
        set { originRaw = newValue.rawValue }
    }

    /// Categoría derivada de la subcategoría (regla 10.1: nunca se selecciona directamente).
    var derivedCategory: ExpenseCategory? {
        subcategory?.category
    }

    init(type: TransactionType, date: Date = .now, originalAmount: Decimal, originalCurrencyCode: String,
         baseAmount: Decimal, profile: Profile?) {
        self.id = UUID()
        self.typeRaw = type.rawValue
        self.date = date
        self.originalAmount = originalAmount
        self.originalCurrencyCode = originalCurrencyCode
        self.baseAmount = baseAmount
        self.profile = profile
        self.createdAt = .now
        self.updatedAt = .now
        self.originRaw = TransactionOrigin.manual.rawValue
    }

    // MARK: - Fábricas de conveniencia

    static func expense(amount: Decimal, currencyCode: String, baseAmount: Decimal, date: Date = .now,
                         account: Account, subcategory: Subcategory, note: String = "",
                         profile: Profile) -> Transaction {
        let t = Transaction(type: .expense, date: date, originalAmount: amount,
                             originalCurrencyCode: currencyCode, baseAmount: baseAmount, profile: profile)
        t.account = account
        t.subcategory = subcategory
        t.note = note
        return t
    }

    static func income(amount: Decimal, currencyCode: String, baseAmount: Decimal, date: Date = .now,
                        account: Account, incomeCategory: IncomeCategory, note: String = "",
                        profile: Profile) -> Transaction {
        let t = Transaction(type: .income, date: date, originalAmount: amount,
                             originalCurrencyCode: currencyCode, baseAmount: baseAmount, profile: profile)
        t.account = account
        t.incomeCategory = incomeCategory
        t.note = note
        return t
    }

    static func transfer(sent: Decimal, received: Decimal, currencyCode: String, date: Date = .now,
                          from: Account, to: Account, note: String = "", profile: Profile) -> Transaction {
        let t = Transaction(type: .transfer, date: date, originalAmount: sent,
                             originalCurrencyCode: currencyCode, baseAmount: sent, profile: profile)
        t.fromAccount = from
        t.toAccount = to
        t.sentAmount = sent
        t.receivedAmount = received
        t.note = note
        return t
    }
}
