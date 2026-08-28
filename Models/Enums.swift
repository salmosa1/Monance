import Foundation

/// Tipo de cuenta (sección 8.1 del análisis funcional)
enum AccountType: String, Codable, CaseIterable, Identifiable {
    case checking = "Cuenta corriente"
    case savings = "Cuenta de ahorro"
    case cash = "Efectivo"
    case debitCard = "Tarjeta de débito"
    case creditCard = "Tarjeta de crédito"
    case investment = "Cuenta de inversión"
    case loan = "Préstamo o deuda"
    case other = "Otra"

    var id: String { rawValue }

    /// Las tarjetas de crédito y préstamos se presentan como "pendiente" (deuda)
    var representsDebt: Bool {
        self == .creditCard || self == .loan
    }

    var systemImage: String {
        switch self {
        case .checking: return "building.columns"
        case .savings: return "banknote"
        case .cash: return "dollarsign.circle"
        case .debitCard: return "creditcard"
        case .creditCard: return "creditcard.fill"
        case .investment: return "chart.line.uptrend.xyaxis"
        case .loan: return "exclamationmark.triangle"
        case .other: return "ellipsis.circle"
        }
    }
}

/// Tipo de movimiento (sección 9.1)
enum TransactionType: String, Codable, CaseIterable, Identifiable {
    case expense = "Gasto"
    case income = "Ingreso"
    case transfer = "Transferencia"

    var id: String { rawValue }
}

/// Origen del alta de un movimiento (sección 9.2)
enum TransactionOrigin: String, Codable {
    case manual = "Manual"
    case siri = "Siri"
    case recurrence = "Recurrencia confirmada"
    case importFile = "Importación"
    case investment = "Inversión"
}

/// Las cinco categorías fijas de gasto (sección 6.2 y 10.2).
/// No se pueden crear, renombrar, archivar ni eliminar — son comunes a todos los perfiles.
enum ExpenseCategory: String, Codable, CaseIterable, Identifiable {
    case basicos = "Gastos básicos"
    case educacion = "Educación"
    case lujos = "Lujos"
    case hormiga = "Gastos hormiga"
    case ahorroInversion = "Ahorro e inversión"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .basicos: return "house"
        case .educacion: return "book"
        case .lujos: return "sparkles"
        case .hormiga: return "cup.and.saucer"
        case .ahorroInversion: return "chart.pie"
        }
    }

    /// Orden de presentación por defecto (editable en Configuración, no afecta identidad)
    static var defaultOrder: [ExpenseCategory] {
        [.basicos, .educacion, .lujos, .hormiga, .ahorroInversion]
    }
}

/// Estado genérico activo/archivado (perfiles, cuentas, subcategorías...)
enum EntityStatus: String, Codable {
    case active = "Activa"
    case archived = "Archivada"
}

/// Estado de un presupuesto (sección 12.2) — modelado ya para Hito 2
enum BudgetStatus: String, Codable {
    case draft = "Borrador"
    case active = "Activo"
    case inactive = "Inactivo"
    case archived = "Archivado"
}
