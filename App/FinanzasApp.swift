import SwiftUI
import SwiftData

@main
struct FinanzasApp: App {

    let container: ModelContainer

    init() {
        let schema = Schema([
            Profile.self,
            Account.self,
            Subcategory.self,
            IncomeCategory.self,
            Tag.self,
            Transaction.self
        ])

        // Persistencia local + sincronización con el contenedor privado de iCloud del usuario
        // (sección 22.1). Si iCloud no está disponible, SwiftData sigue funcionando en local
        // (sección 22.3): el estado de sincronización se refleja en SyncStatusMonitor.
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            cloudKitDatabase: .private("iCloud.com.tuempresa.finanzasapp")
        )

        do {
            container = try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("No se pudo crear el ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(container)
    }
}
