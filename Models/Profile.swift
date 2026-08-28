import Foundation
import SwiftData

/// Contenedor financiero independiente (sección 5.1 y 7.1).
/// Regla de aislamiento (7.4): ningún dato de un perfil se mezcla con otro.
@Model
final class Profile {
    var id: UUID = UUID()
    var name: String = ""
    var icon: String? = nil
    var colorHex: String = "#0A84FF"
    var baseCurrencyCode: String = "EUR"
    var statusRaw: String = EntityStatus.active.rawValue
    var createdAt: Date = Date.now

    /// Cuenta predeterminada para gastos e ingresos (referenciadas por id, no por relación
    /// directa, para evitar ciclos fuertes de borrado).
    var defaultExpenseAccountID: UUID?
    var defaultIncomeAccountID: UUID?

    @Relationship(deleteRule: .cascade, inverse: \Account.profile)
    var accounts: [Account] = []

    @Relationship(deleteRule: .cascade, inverse: \Subcategory.profile)
    var subcategories: [Subcategory] = []

    @Relationship(deleteRule: .cascade, inverse: \IncomeCategory.profile)
    var incomeCategories: [IncomeCategory] = []

    @Relationship(deleteRule: .cascade, inverse: \Transaction.profile)
    var transactions: [Transaction] = []

    @Relationship(deleteRule: .cascade, inverse: \Tag.profile)
    var tags: [Tag] = []

    var status: EntityStatus {
        get { EntityStatus(rawValue: statusRaw) ?? .active }
        set { statusRaw = newValue.rawValue }
    }

    init(name: String, colorHex: String = "#0A84FF", baseCurrencyCode: String = "EUR", icon: String? = nil) {
        self.id = UUID()
        self.name = name
        self.colorHex = colorHex
        self.baseCurrencyCode = baseCurrencyCode
        self.icon = icon
        self.statusRaw = EntityStatus.active.rawValue
        self.createdAt = .now
    }
}
