import Foundation

// SwiftData genera Identifiable automáticamente, pero los Picker con selección opcional
// requieren Hashable explícito y estable basado en el id persistente.

extension Account: Hashable {
    public static func == (lhs: Account, rhs: Account) -> Bool { lhs.id == rhs.id }
    public func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

extension Subcategory: Hashable {
    public static func == (lhs: Subcategory, rhs: Subcategory) -> Bool { lhs.id == rhs.id }
    public func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

extension IncomeCategory: Hashable {
    public static func == (lhs: IncomeCategory, rhs: IncomeCategory) -> Bool { lhs.id == rhs.id }
    public func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

extension Tag: Hashable {
    public static func == (lhs: Tag, rhs: Tag) -> Bool { lhs.id == rhs.id }
    public func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

extension Profile: Hashable {
    public static func == (lhs: Profile, rhs: Profile) -> Bool { lhs.id == rhs.id }
    public func hash(into hasher: inout Hasher) { hasher.combine(id) }
}
