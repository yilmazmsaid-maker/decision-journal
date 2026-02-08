import SwiftUI

/// App settings and data management screen.
struct SettingsView: View {
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    @AppStorage("reminderHour") private var reminderHour = AppConstants.Notifications.defaultReminderHour
    @AppStorage("reminderMinute") private var reminderMinute = AppConstants.Notifications.defaultReminderMinute
    @AppStorage("daysBeforeReview") private var daysBeforeReview = AppConstants.Notifications.defaultDaysBeforeReview

    @State private var showDeleteAlert = false
    @State private var showExportSheet = false
    @State private var exportedJSON: String?
    @State private var notificationStatus: String = "Checking..."

    // Derived binding for a Date from hour/minute
    private var reminderTime: Binding<Date> {
        Binding(
            get: {
                var components = DateComponents()
                components.hour = reminderHour
                components.minute = reminderMinute
                return Calendar.current.date(from: components) ?? Date()
            },
            set: { newDate in
                let components = Calendar.current.dateComponents([.hour, .minute], from: newDate)
                reminderHour = components.hour ?? AppConstants.Notifications.defaultReminderHour
                reminderMinute = components.minute ?? AppConstants.Notifications.defaultReminderMinute
            }
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                // Notifications
                Section {
                    Toggle("Review Reminders", isOn: $notificationsEnabled)
                        .onChange(of: notificationsEnabled) { _, enabled in
                            if enabled {
                                Task {
                                    let granted = await NotificationService.shared.requestAuthorization()
                                    if !granted {
                                        notificationsEnabled = false
                                    }
                                }
                            }
                        }

                    if notificationsEnabled {
                        DatePicker(
                            "Reminder Time",
                            selection: reminderTime,
                            displayedComponents: .hourAndMinute
                        )

                        Stepper(
                            "Remind \(daysBeforeReview) day\(daysBeforeReview == 1 ? "" : "s") before",
                            value: $daysBeforeReview,
                            in: 0...7
                        )
                    }

                    HStack {
                        Text("Notification Status")
                        Spacer()
                        Text(notificationStatus)
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("Notifications")
                }

                // Data
                Section {
                    Button {
                        exportData()
                    } label: {
                        Label("Export All Decisions (JSON)", systemImage: "square.and.arrow.up")
                    }

                    Button(role: .destructive) {
                        showDeleteAlert = true
                    } label: {
                        Label("Delete All Data", systemImage: "trash")
                            .foregroundStyle(.red)
                    }
                } header: {
                    Text("Data")
                }

                // About
                Section {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("About")
                }
            }
            .navigationTitle("Settings")
            .onAppear {
                checkNotificationStatus()
            }
            .alert("Delete All Data?", isPresented: $showDeleteAlert) {
                Button("Delete Everything", role: .destructive) {
                    PersistenceController.shared.deleteAllData()
                    NotificationService.shared.cancelAllNotifications()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will permanently delete all your decisions and outcomes. This action cannot be undone.")
            }
            .sheet(isPresented: $showExportSheet) {
                if let json = exportedJSON {
                    ShareSheet(text: json)
                }
            }
        }
    }

    // MARK: - Notification Status

    private func checkNotificationStatus() {
        Task {
            let status = await NotificationService.shared.checkAuthorizationStatus()
            await MainActor.run {
                switch status {
                case .authorized: notificationStatus = "Enabled"
                case .denied: notificationStatus = "Denied — Enable in Settings"
                case .notDetermined: notificationStatus = "Not Requested"
                case .provisional: notificationStatus = "Provisional"
                case .ephemeral: notificationStatus = "Ephemeral"
                @unknown default: notificationStatus = "Unknown"
                }
            }
        }
    }

    // MARK: - Export

    private func exportData() {
        let context = PersistenceController.shared.container.viewContext
        let request = CDDecision.fetchAllRequest(statusFilter: nil, sortByReviewDate: false)

        do {
            let decisions = try context.fetch(request)
            let exportData = decisions.map { decision -> [String: Any] in
                var dict: [String: Any] = [
                    "id": decision.id.uuidString,
                    "title": decision.title,
                    "chosenOption": decision.chosenOption,
                    "confidenceLevel": decision.confidenceLevel,
                    "expectedOutcome": decision.expectedOutcome,
                    "category": decision.categoryRaw,
                    "status": decision.statusRaw,
                    "reviewDate": ISO8601DateFormatter().string(from: decision.reviewDate),
                    "createdAt": ISO8601DateFormatter().string(from: decision.createdAt),
                ]

                if let ctx = decision.context { dict["context"] = ctx }
                if let reasoning = decision.reasoning { dict["reasoning"] = reasoning }
                if let options = decision.optionsConsidered { dict["optionsConsidered"] = options }

                if let outcome = decision.outcome {
                    dict["outcome"] = [
                        "whatHappened": outcome.whatHappened,
                        "satisfactionRating": outcome.satisfactionRating,
                        "lessonsLearned": outcome.lessonsLearned ?? "",
                        "wasExpectedOutcome": outcome.wasExpectedOutcome,
                        "createdAt": ISO8601DateFormatter().string(from: outcome.createdAt),
                    ]
                }

                return dict
            }

            let jsonData = try JSONSerialization.data(
                withJSONObject: exportData,
                options: [.prettyPrinted, .sortedKeys]
            )
            exportedJSON = String(data: jsonData, encoding: .utf8)
            showExportSheet = true
        } catch {
            print("Export error: \(error.localizedDescription)")
        }
    }
}

// MARK: - Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let text: String

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(
            activityItems: [text],
            applicationActivities: nil
        )
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    SettingsView()
}
