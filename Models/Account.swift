import Foundation
import SwiftData

/// Ubicación en la que se mantiene dinero o deuda (sección 5.2 y 8.2).
@Model
final class Account {
    var id: UUID = UUID()
    var name: String = ""
    var typeRaw: String = AccountType.checking.rawValue
    var currencyCode: String = "EUR"
    var initialBalance: Decimal = 0
    var initialBalanceDate: Date = Date.now
    var icon: String? = nil
    var colorHex: String? = nil
    var includeInNetWorth: Bool = true
    var isDefaultForExpenses: Bool = false
    var isDefaultForIncome: Bool = false
    var displayOrder: Int = 0
    var statusRaw: String = EntityStatus.active.rawValue

    var profile: Profile?

    var type: AccountType {
        get { AccountType(rawValue: typeRaw) ?? .checking }
        set { typeRaw = newValue.rawValue }
    }

    var status: EntityStatus {
        get { EntityStatus(rawValue: statusRaw) ?? .active }
        set { statusRaw = newValue.rawValue }
    }

    init(name: String, type: AccountType, currencyCode: String, initialBalance: Decimal = 0,
         initialBalanceDate: Date = .now, profile: Profile? = nil) {
        self.id = UUID()
        self.name = name
        self.typeRaw = type.rawValue
        self.currencyCode = currencyCode
        self.initialBalance = initialBalance
        self.initialBalanceDate = initialBalanceDate
        self.profile = profile
        self.statusRaw = EntityStatus.active.rawValue
    }

    /// Cálculo de saldo (sección 8.3):
    /// saldo actual = saldo inicial + ingresos + transferencias recibidas - gastos - transferencias enviadas
    /// Nota: en cuentas de deuda (tarjeta de crédito / préstamo) el signo interno se mantiene
    /// coherente y se presenta como "Pendiente" en positivo en la UI (ver AccountBalanceFormatter).
    func currentBalance(in transactions: [Transaction]) -> Decimal {
        var balance = initialBalance
        for t in transactions {
            switch t.type {
            case .income where t.account?.id == id:
                balance += t.baseAmount
            case .expense where t.account?.id == id:
                balance -= t.baseAmount
            case .transfer:
                if t.fromAccount?.id == id { balance -= t.sentAmount ?? t.baseAmount }
                if t.toAccount?.id == id { balance += t.receivedAmount ?? t.baseAmount }
            default:
                break
            }
        }
        return balance
    }
}
