import SwiftUI
import SwiftData

struct MainTabView: View {
    @State var currentProfile: Profile
    @State private var showingAddMenu = false
    @AppStorage("lastUsedProfileID") private var lastUsedProfileIDString: String = ""

    var body: some View {
        TabView {
            NavigationStack {
                HomeView(profile: currentProfile, onSwitchProfile: switchProfile)
            }
            .tabItem { Label("Inicio", systemImage: "house") }

            NavigationStack {
                TransactionListView(profile: currentProfile)
            }
            .tabItem { Label("Movimientos", systemImage: "list.bullet") }

            // Botón central de alta (sección 18.3)
            Color.clear
                .tabItem { Label("Añadir", systemImage: "plus.circle.fill") }

            NavigationStack {
                PlanningPlaceholderView()
            }
            .tabItem { Label("Planificación", systemImage: "calendar") }

            NavigationStack {
                MorePlaceholderView(profile: currentProfile)
            }
            .tabItem { Label("Más", systemImage: "ellipsis.circle") }
        }
        .onChange(of: lastUsedProfileIDString) { _, _ in }
        .sheet(isPresented: $showingAddMenu) {
            AddMenuView(profile: currentProfile)
        }
    }

    private func switchProfile(_ profile: Profile) {
        currentProfile = profile
        lastUsedProfileIDString = profile.id.uuidString
    }
}

/// Menú de alta (sección 18.3): Gasto es la acción principal.
struct AddMenuView: View {
    @Environment(\.dismiss) private var dismiss
    let profile: Profile

    var body: some View {
        NavigationStack {
            List {
                NavigationLink("Gasto") { QuickExpenseFormView(profile: profile) }
                NavigationLink("Ingreso") { IncomeFormView(profile: profile) }
                NavigationLink("Transferencia") { TransferFormView(profile: profile) }
                Label("Compra o aportación de inversión", systemImage: "chart.line.uptrend.xyaxis")
                    .foregroundStyle(.secondary)
                Label("Asignación a objetivo", systemImage: "flag")
                    .foregroundStyle(.secondary)
            }
            .navigationTitle("Nuevo movimiento")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cerrar") { dismiss() }
                }
            }
        }
    }
}

struct PlanningPlaceholderView: View {
    var body: some View {
        List {
            Text("Presupuestos — Hito 2")
            Text("Recurrentes — Hito 2")
            Text("Periodificaciones — Hito 2")
            Text("Objetivos — Hito 3")
        }
        .navigationTitle("Planificación")
    }
}

struct MorePlaceholderView: View {
    let profile: Profile

    var body: some View {
        List {
            NavigationLink("Cuentas") { AccountListView(profile: profile) }
            NavigationLink("Categorías") { CategoryManagementView(profile: profile) }
            NavigationLink("Perfiles") { ProfileListView(currentProfile: profile) }
            Text("Inversiones — Hito 4").foregroundStyle(.secondary)
            Text("Informes — próximamente").foregroundStyle(.secondary)
            Text("Configuración — próximamente").foregroundStyle(.secondary)
        }
        .navigationTitle("Más")
    }
}
