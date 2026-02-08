# Decision Journal

An iOS app that helps you track important decisions, record your reasoning, and systematically follow up on outcomes to learn your cognitive patterns over time.

## Features (MVP)

- **Quick Decision Logging** — Capture decisions with minimal friction
- **Reasoning & Confidence** — Record why you decided and how confident you are (1-10)
- **Automatic Reminders** — Local notifications remind you to review outcomes
- **Outcome Tracking** — Log what actually happened and compare to expectations
- **Calibration Score** — See how well your confidence matches reality
- **Category Filtering** — Organize by Career, Financial, Health, Relationships, Business, Personal
- **iCloud Sync** — Data syncs across devices via CloudKit

## Tech Stack

- **SwiftUI** — Declarative UI framework
- **Core Data** — Local persistence (programmatic model)
- **CloudKit** — Cross-device sync
- **Local Notifications** — Review reminders
- **iOS 17+** — Minimum deployment target

## Project Setup

### Prerequisites

- Xcode 15.0+
- iOS 17.0+ deployment target
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (recommended for project generation)

### Getting Started

1. **Clone the repository**
   ```bash
   git clone <repo-url>
   cd decision-journal
   ```

2. **Generate the Xcode project** (using XcodeGen)
   ```bash
   brew install xcodegen  # if not already installed
   xcodegen generate
   ```

3. **Open in Xcode**
   ```bash
   open DecisionJournal.xcodeproj
   ```

4. **Configure signing** — Select your development team in Xcode project settings

5. **Build and run** on simulator or device

### Alternative: Manual Xcode Setup

If not using XcodeGen, create a new iOS App project in Xcode with:
- Product Name: `DecisionJournal`
- Interface: SwiftUI
- Language: Swift
- Add all files from the `DecisionJournal/` directory
- Enable CloudKit capability
- Set deployment target to iOS 17.0

## Architecture

```
DecisionJournal/
├── App/                          # App entry point + tab navigation
├── Models/
│   ├── Decision+Enums.swift      # Category, Status, EmotionalState enums
│   └── CoreData/                 # Programmatic Core Data model + managed objects
├── Views/
│   ├── Home/                     # Decision list + card views
│   ├── NewDecision/              # New decision form
│   ├── Detail/                   # Decision detail + log outcome
│   ├── Insights/                 # Calibration dashboard
│   ├── Settings/                 # App settings
│   └── Components/               # Reusable UI components
├── ViewModels/                   # MVVM view models
├── Services/
│   ├── PersistenceController.swift  # Core Data stack + CRUD
│   ├── NotificationService.swift    # Local notification management
│   └── CalibrationService.swift     # Calibration score computation
└── Utilities/                    # Constants + extensions
```

## Screens

| Screen | Description |
|--------|-------------|
| **Home** | Decision list with Pending/Reviewed/All filter tabs, search, and FAB |
| **New Decision** | Multi-section form: basics, context, thinking, follow-up |
| **Decision Detail** | Full decision view with outcome section |
| **Log Outcome** | Record what happened, satisfaction, and lessons learned |
| **Insights** | Calibration score, confidence analysis, category breakdown |
| **Settings** | Notification preferences, data export, data management |
