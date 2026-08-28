import Foundation

enum CurrencyFormatter {
    /// Formatea un importe según el código de divisa y la configuración regional del usuario
    /// (sección 24: formato de moneda según configuración regional).
    static func format(_ amount: Decimal, currencyCode: String) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currencyCode
        formatter.locale = Locale.autoupdatingCurrent
        return formatter.string(from: amount as NSDecimalNumber) ?? "\(amount) \(currencyCode)"
    }

    /// Presenta el saldo de cuentas de deuda (tarjeta de crédito / préstamo) como
    /// "Pendiente" en positivo, manteniendo internamente el signo real (sección 8.3).
    static func debtLabel(balance: Decimal, currencyCode: String) -> String {
        let pending = abs(balance)
        return "Pendiente: \(format(pending, currencyCode: currencyCode))"
    }
}

/// Lista simplificada de divisas más comunes para el selector. Ampliable libremente;
/// no requiere red (regla: sin tipos de cambio automáticos, sección 3.2).
enum SupportedCurrency {
    static let common = ["EUR", "USD", "GBP", "CHF", "JPY", "MXN", "ARS", "COP", "BRL"]
}
