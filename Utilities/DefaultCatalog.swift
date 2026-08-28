import Foundation
import SwiftData

/// Catálogo inicial propuesto en la primera apertura (sección 6.2).
/// El perfil puede aceptar, modificar, ampliar o sustituir estas subcategorías;
/// las 5 categorías en sí son fijas y no se generan como datos (son el enum ExpenseCategory).
enum DefaultCatalog {

    static let subcategoriesByCategory: [ExpenseCategory: [String]] = [
        .basicos: [
            "Vivienda", "Alimentación básica", "Suministros", "Transporte necesario",
            "Salud", "Seguros", "Comunicaciones esenciales", "Impuestos y tasas"
        ],
        .educacion: [
            "Matrículas y cuotas", "Libros y material", "Cursos y formación",
            "Idiomas", "Actividades educativas"
        ],
        .lujos: [
            "Viajes", "Restauración especial", "Tecnología no esencial",
            "Moda y complementos", "Ocio de alto importe"
        ],
        .hormiga: [
            "Café y tentempiés", "Compras impulsivas de pequeño importe",
            "Suscripciones menores", "Comisiones evitables", "Pequeño ocio cotidiano"
        ],
        .ahorroInversion: [
            "Aportación a cuenta de ahorro", "Fondo de emergencia", "Aportación a objetivo",
            "Compra o aportación de inversión", "Plan de pensiones"
        ]
    ]

    static let defaultIncomeCategories = ["Nómina", "Otros ingresos", "Rendimientos de inversión"]

    /// Crea el catálogo inicial de subcategorías e ingresos para un perfil recién creado.
    /// Se invoca opcionalmente en el paso 26 del flujo de primera apertura.
    @MainActor
    static func seed(for profile: Profile, in context: ModelContext) {
        var order = 0
        for category in ExpenseCategory.defaultOrder {
            for name in subcategoriesByCategory[category] ?? [] {
                let sub = Subcategory(name: name, category: category, profile: profile)
                sub.displayOrder = order
                context.insert(sub)
                order += 1
            }
        }
        for (index, name) in defaultIncomeCategories.enumerated() {
            let income = IncomeCategory(name: name, profile: profile)
            context.insert(income)
            _ = index
        }
    }
}
