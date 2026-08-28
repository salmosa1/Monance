import SwiftUI
import SwiftData

struct CategoryManagementView: View {
    let profile: Profile
    @State private var showArchived = false
    @State private var showingNewSubcategory: ExpenseCategory?

    var body: some View {
        List {
            ForEach(ExpenseCategory.defaultOrder) { category in
                Section {
                    let subs = profile.subcategories
                        .filter { $0.category == category }
                        .filter { showArchived || $0.status == .active }
                        .sorted { $0.displayOrder < $1.displayOrder }

                    ForEach(subs) { sub in
                        NavigationLink {
                            SubcategoryFormView(profile: profile, subcategory: sub, category: category)
                        } label: {
                            Text(sub.name)
                                .foregroundStyle(sub.status == .archived ? .secondary : .primary)
                        }
                    }
                    Button {
                        showingNewSubcategory = category
                    } label: {
                        Label("Añadir subcategoría", systemImage: "plus")
                    }
                } header: {
                    Label(category.rawValue, systemImage: category.systemImage)
                }
            }
            Toggle("Mostrar archivadas", isOn: $showArchived)
        }
        .navigationTitle("Categorías")
        .sheet(item: $showingNewSubcategory) { category in
            NavigationStack {
                SubcategoryFormView(profile: profile, subcategory: nil, category: category)
            }
        }
    }
}

extension ExpenseCategory: Identifiable {}

struct SubcategoryFormView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let profile: Profile
    let subcategory: Subcategory?
    let category: ExpenseCategory

    @State private var name: String = ""
    @State private var errorMessage: String?

    var body: some View {
        Form {
            Section {
                TextField("Nombre", text: $name)
                HStack {
                    Text("Categoría")
                    Spacer()
                    Text(category.rawValue).foregroundStyle(.secondary)
                }
            }

            if let errorMessage {
                Text(errorMessage).foregroundStyle(.red).font(.footnote)
            }

            if let subcategory {
                Section {
                    Button(subcategory.status == .active ? "Archivar" : "Reactivar") {
                        subcategory.status = subcategory.status == .active ? .archived : .active
                        try? context.save()
                    }
                }
            }
        }
        .navigationTitle(subcategory == nil ? "Nueva subcategoría" : "Editar subcategoría")
        .onAppear { name = subcategory?.name ?? "" }
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Guardar") { save() }
            }
        }
    }

    /// Nombre único dentro de (perfil, categoría) — sección 10.3.
    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else {
            errorMessage = "El nombre es obligatorio."
            return
        }
        let duplicate = profile.subcategories.contains {
            $0.category == category && $0.name.caseInsensitiveCompare(trimmed) == .orderedSame
            && $0.id != subcategory?.id
        }
        guard !duplicate else {
            errorMessage = "Ya existe una subcategoría con ese nombre en esta categoría."
            return
        }

        if let subcategory {
            subcategory.name = trimmed
        } else {
            let newSub = Subcategory(name: trimmed, category: category, profile: profile)
            context.insert(newSub)
        }
        try? context.save()
        dismiss()
    }
}
