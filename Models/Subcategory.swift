import Foundation
import SwiftData

/// Concepto operativo seleccionado al registrar un gasto (sección 10.1 y 10.3).
/// Cada subcategoría pertenece a una única de las cinco categorías fijas y a un único perfil.
/// Nombre único dentro de (perfil, categoría).
@Model
final class Subcategory {
    var id: UUID = UUID()
    var name: String = ""
    var categoryRaw: String = ExpenseCategory.basicos.rawValue
    var icon: String? = nil
    var colorHex: String? = nil
    var displayOrder: Int = 0
    var statusRaw: String = EntityStatus.active.rawValue

    /// Relación anterior conservada tras un cambio de categoría (sección 10.4),
    /// para no alterar el análisis histórico de movimientos ya registrados.
    var previousCategoryRaw: String? = nil

    var profile: Profile?

    var category: ExpenseCategory {
        get { ExpenseCategory(rawValue: categoryRaw) ?? .basicos }
        set { categoryRaw = newValue.rawValue }
    }

    var status: EntityStatus {
        get { EntityStatus(rawValue: statusRaw) ?? .active }
        set { statusRaw = newValue.rawValue }
    }

    init(name: String, category: ExpenseCategory, profile: Profile? = nil) {
        self.id = UUID()
        self.name = name
        self.categoryRaw = category.rawValue
        self.profile = profile
        self.statusRaw = EntityStatus.active.rawValue
    }
}

/// Categoría de ingreso (catálogo independiente, sección 10.5): Nómina, Otros ingresos,
/// Rendimientos de inversión, etc. La subcategoría es opcional para ingresos.
@Model
final class IncomeCategory {
    var id: UUID = UUID()
    var name: String = ""
    var icon: String? = nil
    var statusRaw: String = EntityStatus.active.rawValue

    var profile: Profile?

    var status: EntityStatus {
        get { EntityStatus(rawValue: statusRaw) ?? .active }
        set { statusRaw = newValue.rawValue }
    }

    init(name: String, profile: Profile? = nil) {
        self.id = UUID()
        self.name = name
        self.profile = profile
        self.statusRaw = EntityStatus.active.rawValue
    }
}

/// Etiqueta opcional aplicable a cualquier movimiento (sección 3.1 / 9.2).
@Model
final class Tag {
    var id: UUID = UUID()
    var name: String = ""
    var profile: Profile?

    init(name: String, profile: Profile? = nil) {
        self.id = UUID()
        self.name = name
        self.profile = profile
    }
}
