import SwiftUI
import SwiftData

struct RootView: View {
    @Query(filter: #Predicate<Profile> { $0.statusRaw == "Activa" })
    private var activeProfiles: [Profile]

    @AppStorage("lastUsedProfileID") private var lastUsedProfileIDString: String = ""

    var body: some View {
        Group {
            if activeProfiles.isEmpty {
                OnboardingView()
            } else {
                MainTabView(currentProfile: resolveCurrentProfile())
            }
        }
    }

    /// La app recuerda el último perfil utilizado (sección 7.2).
    private func resolveCurrentProfile() -> Profile {
        if let uuid = UUID(uuidString: lastUsedProfileIDString),
           let match = activeProfiles.first(where: { $0.id == uuid }) {
            return match
        }
        return activeProfiles.first!
    }
}
