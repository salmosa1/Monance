import SwiftUI
import SwiftData

struct ProfileListView: View {
    @Environment(\.modelContext) private var context
    @Query private var allProfiles: [Profile]
    @AppStorage("lastUsedProfileID") private var lastUsedProfileIDString: String = ""

    let currentProfile: Profile
    @State private var showArchived = false
    @State private var showingNewProfile = false

    private var profiles: [Profile] {
        allProfiles.filter { showArchived || $0.status == .active }
    }

    var body: some View {
        List {
            ForEach(profiles) { profile in
                NavigationLink {
                    ProfileFormView(profile: profile, allProfilesCount: allProfiles.filter { $0.status == .active }.count)
                } label: {
                    HStack {
                        Circle().fill(Color(hex: profile.colorHex)).frame(width: 12, height: 12)
                        Text(profile.name)
                        if profile.id == currentProfile.id {
                            Spacer()
                            Text("Actual").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            }
            Toggle("Mostrar archivados", isOn: $showArchived)
        }
        .navigationTitle("Perfiles")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showingNewProfile = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $showingNewProfile) {
            NavigationStack { ProfileFormView(profile: nil, allProfilesCount: allProfiles.count) }
        }
    }
}

struct ProfileFormView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let profile: Profile?
    let allProfilesCount: Int

    @State private var name: String = ""
    @State private var colorHex: String = "#0A84FF"
    @State private var baseCurrencyCode: String = Locale.current.currency?.identifier ?? "EUR"
    @State private var showingDeleteConfirmation = false

    private let paletteHex = ["#0A84FF", "#FF9F0A", "#30D158", "#FF375F", "#BF5AF2", "#64D2FF"]

    var body: some View {
        Form {
            Section {
                TextField("Nombre", text: $name)
                Picker("Divisa predeterminada", selection: $baseCurrencyCode) {
                    ForEach(SupportedCurrency.common, id: \.self) { Text($0).tag($0) }
                }
                Picker("Color", selection: $colorHex) {
                    ForEach(paletteHex, id: \.self) { hex in
                        Circle().fill(Color(hex: hex)).frame(width: 20, height: 20).tag(hex)
                    }
                }
                .pickerStyle(.segmented)
            }

            if let profile {
                Section {
                    Button(profile.status == .active ? "Archivar perfil" : "Reactivar perfil") {
                        toggleArchive(profile)
                    }
                    Button("Eliminar perfil", role: .destructive) {
                        showingDeleteConfirmation = true
                    }
                    .disabled(allProfilesCount <= 1)
                }
            }
        }
        .navigationTitle(profile == nil ? "Nuevo perfil" : "Editar perfil")
        .onAppear {
            if let profile {
                name = profile.name
                colorHex = profile.colorHex
                baseCurrencyCode = profile.baseCurrencyCode
            }
        }
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Guardar") { save() }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .confirmationDialog(
            "Esta acción eliminará el perfil y todos sus datos (cuentas, movimientos, presupuestos, objetivos e inversiones). No se puede deshacer.",
            isPresented: $showingDeleteConfirmation, titleVisibility: .visible
        ) {
            Button("Eliminar definitivamente", role: .destructive) { deleteProfile() }
            Button("Cancelar", role: .cancel) {}
        }
    }

    private func save() {
        let target = profile ?? Profile(name: name, colorHex: colorHex, baseCurrencyCode: baseCurrencyCode)
        target.name = name
        target.colorHex = colorHex
        target.baseCurrencyCode = baseCurrencyCode
        if profile == nil { context.insert(target) }
        try? context.save()
        dismiss()
    }

    private func toggleArchive(_ profile: Profile) {
        profile.status = profile.status == .active ? .archived : .active
        try? context.save()
    }

    /// No se permite eliminar el único perfil activo (sección 7.3).
    private func deleteProfile() {
        guard let profile, allProfilesCount > 1 else { return }
        context.delete(profile)
        try? context.save()
        dismiss()
    }
}
