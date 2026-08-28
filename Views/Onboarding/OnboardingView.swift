import SwiftUI
import SwiftData

struct OnboardingView: View {
    @Environment(\.modelContext) private var context
    @AppStorage("lastUsedProfileID") private var lastUsedProfileIDString: String = ""

    @State private var step: Int = 0
    @State private var profileName: String = ""
    @State private var baseCurrency: String = Locale.current.currency?.identifier ?? "EUR"
    @State private var loadDefaultCatalog: Bool = true
    @State private var enableBiometricLock: Bool = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                switch step {
                case 0: welcomeStep
                case 1: profileNameStep
                case 2: currencyStep
                case 3: catalogStep
                default: securityStep
                }
            }
            .padding()
            .animation(.default, value: step)
        }
    }

    private var welcomeStep: some View {
        VStack(spacing: 16) {
            Image(systemName: "eurosign.circle.fill")
                .font(.system(size: 64))
                .foregroundStyle(.tint)
            Text("Bienvenido")
                .font(.largeTitle.bold())
            Text("Tus datos se registran manualmente y se sincronizan de forma privada mediante iCloud. No se conecta con ningún banco.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Spacer()
            Button("Comenzar") { step = 1 }
                .buttonStyle(.borderedProminent)
        }
    }

    private var profileNameStep: some View {
        VStack(spacing: 16) {
            Text("Crea tu primer perfil").font(.title2.bold())
            Text("Un perfil separa por completo un ámbito financiero, como \"Personal\" o \"Familiar\".")
                .foregroundStyle(.secondary)
            TextField("Nombre del perfil", text: $profileName)
                .textFieldStyle(.roundedBorder)
            Spacer()
            Button("Continuar") { step = 2 }
                .buttonStyle(.borderedProminent)
                .disabled(profileName.trimmingCharacters(in: .whitespaces).isEmpty)
        }
    }

    private var currencyStep: some View {
        VStack(spacing: 16) {
            Text("Divisa predeterminada").font(.title2.bold())
            Picker("Divisa", selection: $baseCurrency) {
                ForEach(SupportedCurrency.common, id: \.self) { Text($0).tag($0) }
            }
            .pickerStyle(.wheel)
            Spacer()
            Button("Continuar") { step = 3 }
                .buttonStyle(.borderedProminent)
        }
    }

    private var catalogStep: some View {
        VStack(spacing: 16) {
            Text("Categorías").font(.title2.bold())
            Toggle("Cargar catálogo inicial de subcategorías", isOn: $loadDefaultCatalog)
            Text("Podrás modificarlo, ampliarlo o sustituirlo cuando quieras.")
                .font(.footnote).foregroundStyle(.secondary)
            Spacer()
            Button("Continuar") { step = 4 }
                .buttonStyle(.borderedProminent)
        }
    }

    private var securityStep: some View {
        VStack(spacing: 16) {
            Text("Bloqueo biométrico").font(.title2.bold())
            Toggle("Activar Face ID / Touch ID / código", isOn: $enableBiometricLock)
            Spacer()
            Button("Finalizar") { finishOnboarding() }
                .buttonStyle(.borderedProminent)
        }
    }

    private func finishOnboarding() {
        let profile = Profile(name: profileName, baseCurrencyCode: baseCurrency)
        context.insert(profile)

        if loadDefaultCatalog {
            DefaultCatalog.seed(for: profile, in: context)
        }

        UserDefaults.standard.set(enableBiometricLock, forKey: "biometricLockEnabled")

        do {
            try context.save()
            lastUsedProfileIDString = profile.id.uuidString
        } catch {
            print("Error al guardar el perfil inicial: \(error)")
        }
    }
}
