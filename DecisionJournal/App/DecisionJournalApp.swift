import SwiftUI

@main
struct DecisionJournalApp: App {
    let persistenceController = PersistenceController.shared

    init() {
        configureAppearance()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(
                    \.managedObjectContext,
                    persistenceController.container.viewContext
                )
                .onAppear {
                    requestNotificationPermission()
                }
        }
    }

    private func configureAppearance() {
        // Set the global tint to the app's primary color
        UIView.appearance(whenContainedInInstancesOf: [UITabBar.self]).tintColor =
            UIColor(AppConstants.Colors.primary)
    }

    private func requestNotificationPermission() {
        Task {
            _ = await NotificationService.shared.requestAuthorization()
        }
    }
}

// MARK: - Root Content View with Tab Navigation

struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Decisions", systemImage: "list.bullet.clipboard")
                }
                .tag(0)

            InsightsView()
                .tabItem {
                    Label("Insights", systemImage: "chart.bar.xaxis")
                }
                .tag(1)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
                .tag(2)
        }
        .tint(AppConstants.Colors.primary)
    }
}

#Preview {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
