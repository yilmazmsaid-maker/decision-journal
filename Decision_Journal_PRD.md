# Decision Journal - Product Requirements Document

## Overview

**Product Name:** Decision Journal  
**Platform:** iOS (iPhone)  
**Tech Stack:** SwiftUI, Core Data, CloudKit, Local Notifications  
**Target:** iOS 17+  

Decision Journal is an iOS app that helps users track important decisions, record their reasoning, and systematically follow up on outcomes to learn their cognitive patterns over time.

---

## Core User Stories

### MVP User Stories

1. **As a user**, I want to quickly log a decision with minimal friction so that I actually use the app consistently.
2. **As a user**, I want to record my reasoning and confidence level so I can compare against actual outcomes later.
3. **As a user**, I want automatic reminders to review past decisions so I don't forget to follow up.
4. **As a user**, I want to log what actually happened so I can learn from the outcome.
5. **As a user**, I want to see my calibration score so I understand if I'm overconfident or underconfident.
6. **As a user**, I want to browse my decision history so I can reflect on past choices.
7. **As a user**, I want my data synced across devices so I don't lose my history.

---

## Data Models

### Decision

```swift
struct Decision {
    let id: UUID
    var title: String                    // Required, max 100 chars
    var context: String                  // Optional, max 1000 chars - background/situation
    var optionsConsidered: [String]      // Optional array of alternatives considered
    var chosenOption: String             // Required - what was decided
    var reasoning: String                // Optional, max 2000 chars - why this choice
    var confidenceLevel: Int             // Required, 1-10 scale
    var expectedOutcome: String          // Required, max 500 chars - what you expect to happen
    var category: DecisionCategory       // Required enum
    var emotionalState: EmotionalState?  // Optional enum (Phase 2)
    var reviewDate: Date                 // Required - when to follow up
    var createdAt: Date
    var updatedAt: Date
    var outcome: Outcome?                // Nil until reviewed
    var status: DecisionStatus           // pending, reviewed, archived
}

enum DecisionCategory: String, CaseIterable {
    case career = "Career"
    case financial = "Financial"
    case relationships = "Relationships"
    case health = "Health"
    case business = "Business"
    case personal = "Personal"
    case other = "Other"
}

enum DecisionStatus: String {
    case pending = "Pending"
    case reviewed = "Reviewed"
    case archived = "Archived"
}

enum EmotionalState: String, CaseIterable {
    case calm = "Calm"
    case stressed = "Stressed"
    case excited = "Excited"
    case anxious = "Anxious"
    case tired = "Tired"
    case confident = "Confident"
    case uncertain = "Uncertain"
}
```

### Outcome

```swift
struct Outcome {
    let id: UUID
    let decisionId: UUID
    var whatHappened: String             // Required, max 1000 chars
    var satisfactionRating: Int          // Required, 1-10 scale
    var lessonsLearned: String           // Optional, max 1000 chars
    var wasExpectedOutcome: Bool         // Did reality match expectation?
    var createdAt: Date
}
```

---

## Screen Specifications

### 1. Home Screen (Decision List)

**Purpose:** Central hub showing all decisions with quick access to create new ones.

**Layout:**
- Navigation bar with app title "Decision Journal" and settings gear icon
- Segmented control: "Pending" | "Reviewed" | "All"
- Floating action button (bottom right) to create new decision
- List of decision cards sorted by review date (upcoming first for Pending)

**Decision Card Components:**
- Title (bold, primary text)
- Category pill/tag (colored by category)
- Confidence level indicator (1-10 dots or bar)
- Review date with relative time ("Review in 3 days" or "Overdue by 2 days")
- Status indicator (pending = blue, needs review = orange, reviewed = green)

**Interactions:**
- Tap card → Navigate to Decision Detail
- Swipe left → Archive option
- Pull to refresh
- Tap FAB → Navigate to New Decision

**Empty States:**
- No decisions: "Start tracking your decisions to become a better decision-maker. Tap + to log your first decision."
- No pending: "All caught up! No decisions awaiting review."

---

### 2. New Decision Screen

**Purpose:** Capture a new decision with all relevant context.

**Layout:** Scrollable form with sections

**Section 1: The Basics**
- Title (TextField, required, placeholder: "What's the decision?")
- Category (Picker/Segmented, required)

**Section 2: Context**
- Context (TextEditor, optional, placeholder: "What's the situation? What led to this decision?")
- Options Considered (Dynamic list with + button, optional)
  - Each option is a TextField
  - Can add/remove options
- Chosen Option (TextField, required, placeholder: "What did you decide?")

**Section 3: Your Thinking**
- Reasoning (TextEditor, optional, placeholder: "Why did you make this choice?")
- Confidence Level (Slider 1-10 with labels: "Very Uncertain" to "Very Certain")
- Expected Outcome (TextEditor, required, placeholder: "What do you expect to happen?")

**Section 4: Follow-up**
- Review Date (DatePicker, required, default: 30 days from now)
- Quick select buttons: "30 days" | "90 days" | "6 months" | "1 year"

**Navigation:**
- Cancel button (top left) - confirms if data entered
- Save button (top right) - validates required fields

**Validation:**
- Title: required, 1-100 chars
- Chosen Option: required
- Expected Outcome: required
- Confidence: required (default 5)
- Review Date: required, must be in future

---

### 3. Decision Detail Screen

**Purpose:** View full decision details and log outcomes.

**Layout:** Scrollable detail view

**Header Section:**
- Title (large)
- Category pill
- Created date
- Status badge

**Decision Section:**
- "What I Decided" card with chosen option
- Confidence meter visual (1-10)
- "My Reasoning" expandable section
- "Options I Considered" list (if any)
- "Context" expandable section

**Expectation Section:**
- "What I Expected" card
- Review date with countdown/overdue indicator

**Outcome Section (if reviewed):**
- "What Actually Happened" card
- Satisfaction rating visual
- "Lessons Learned" expandable section
- Match indicator (expectation vs reality)

**Actions:**
- If pending and review date passed: prominent "Log Outcome" button
- If pending: "Edit Decision" option in menu
- "Archive" option in menu
- "Share" option (text summary)

---

### 4. Log Outcome Screen

**Purpose:** Record what actually happened after a decision.

**Layout:** Form view

**Fields:**
- "What Actually Happened?" (TextEditor, required)
- "How satisfied are you with how it turned out?" (Slider 1-10)
- "Did the outcome match your expectation?" (Yes/No toggle)
- "What did you learn?" (TextEditor, optional)

**Navigation:**
- Cancel (top left)
- Save (top right)

---

### 5. Insights/Calibration Screen

**Purpose:** Show calibration score and patterns.

**Layout:** Dashboard with cards

**Calibration Score Card:**
- Large number showing calibration percentage
- Explanation text: "Your confidence levels match outcomes X% of the time"
- Trend arrow (improving/declining)

**Breakdown Cards:**
- "By Category" - which areas you decide well/poorly
- "Confidence Analysis" - are you over/underconfident?
- "Recent Accuracy" - last 10 decisions accuracy

**Requirements:**
- Minimum 5 reviewed decisions to show meaningful data
- Show encouraging empty state if insufficient data

**Calibration Calculation:**
```
For each reviewed decision:
1. Confidence was 1-10, normalize to 0.1-1.0 expected accuracy
2. Outcome satisfaction 1-10, normalize to 0.1-1.0 actual success
3. Calculate Brier score or simple correlation

Overconfident: avg confidence > avg satisfaction
Underconfident: avg confidence < avg satisfaction
Well-calibrated: within 1 point average difference
```

---

### 6. Settings Screen

**Purpose:** App configuration and data management.

**Sections:**

**Notifications:**
- Enable/disable review reminders (toggle)
- Reminder time preference (time picker)
- Days before review date to remind (stepper: 0-7)

**Data:**
- Export all decisions (JSON/CSV)
- iCloud sync status
- Delete all data (with confirmation)

**About:**
- Version number
- Privacy policy link
- Terms of service link
- Contact support

---

## Technical Requirements

### Local Storage (Core Data)

```swift
// Core Data Entities mirror the data models above
// Use NSPersistentCloudKitContainer for automatic iCloud sync
```

### Notifications

```swift
// Schedule local notification for each decision's review date
// Notification content:
//   Title: "Time to review your decision"
//   Body: "{Decision title} - How did it turn out?"
//   Action: Deep link to decision detail

// Reschedule notifications when review date changes
// Cancel notification when outcome logged
```

### CloudKit Sync

- Use NSPersistentCloudKitContainer for automatic sync
- Handle merge conflicts (last-write-wins for simplicity)
- Show sync status indicator in settings

---

## UI/UX Guidelines

### Design Principles
1. **Minimal friction** - Logging should take <60 seconds
2. **Encouraging** - Celebrate streaks, milestones
3. **Non-judgmental** - Poor outcomes are learning opportunities
4. **Private** - No social features, this is personal reflection

### Color Scheme
- Primary: Deep blue (#1E3A8A)
- Success: Green (#059669)
- Warning: Amber (#D97706)
- Categories: Each has distinct color
- Background: System background (supports dark mode)

### Typography
- Use SF Pro (system font)
- Title: Large Title style
- Section headers: Headline style
- Body: Body style
- Captions: Caption style

### Animations
- Smooth card transitions
- Satisfying save confirmation
- Subtle confidence slider feedback

---

## MVP Scope Boundaries

### In Scope (MVP)
- Decision CRUD operations
- Outcome logging
- Basic calibration score
- Local notifications for reviews
- iCloud sync
- Category filtering
- Timeline view

### Out of Scope (Post-MVP)
- AI pattern analysis
- Pre-mortem prompts
- Decision templates
- Emotional state tagging (simple version OK)
- PDF export
- Siri Shortcuts
- Voice input
- Widget
- Share with coach/partner
- Annual review feature

---

## Testing Requirements

### Unit Tests
- Calibration calculation accuracy
- Date calculations for review reminders
- Data validation logic

### UI Tests
- Create decision flow
- Log outcome flow
- Navigation between screens

### Edge Cases
- Very long text inputs
- Rapid creation of multiple decisions
- Offline mode behavior
- Migration from older versions

---

## Analytics Events (Optional for MVP)

```swift
// Track anonymously for product improvement
enum AnalyticsEvent {
    case decisionCreated(category: String)
    case outcomeLogged(daysAfterReview: Int)
    case insightsViewed
    case notificationTapped
    case appOpened
}
```

---

## Launch Checklist

- [ ] App icon (all sizes)
- [ ] Launch screen
- [ ] App Store screenshots (6.7", 6.5", 5.5")
- [ ] App Store description
- [ ] Privacy policy URL
- [ ] TestFlight beta testing
- [ ] Accessibility audit (VoiceOver support)
- [ ] Dark mode testing
- [ ] Memory/performance profiling

---

## File Structure

```
DecisionJournal/
├── App/
│   ├── DecisionJournalApp.swift
│   └── AppDelegate.swift
├── Models/
│   ├── Decision.swift
│   ├── Outcome.swift
│   └── CoreData/
│       └── DecisionJournal.xcdatamodeld
├── Views/
│   ├── Home/
│   │   ├── HomeView.swift
│   │   └── DecisionCardView.swift
│   ├── NewDecision/
│   │   └── NewDecisionView.swift
│   ├── Detail/
│   │   ├── DecisionDetailView.swift
│   │   └── LogOutcomeView.swift
│   ├── Insights/
│   │   └── InsightsView.swift
│   ├── Settings/
│   │   └── SettingsView.swift
│   └── Components/
│       ├── ConfidenceSlider.swift
│       ├── CategoryPicker.swift
│       └── DateQuickSelect.swift
├── ViewModels/
│   ├── DecisionListViewModel.swift
│   ├── NewDecisionViewModel.swift
│   └── InsightsViewModel.swift
├── Services/
│   ├── PersistenceController.swift
│   ├── NotificationService.swift
│   └── CalibrationService.swift
├── Utilities/
│   ├── Extensions/
│   └── Constants.swift
└── Resources/
    ├── Assets.xcassets
    └── Localizable.strings
```

---

## Development Phases

### Phase 1: Foundation (Week 1-2)
- Set up project with Core Data + CloudKit
- Implement data models
- Build Home screen with mock data
- Build New Decision form

### Phase 2: Core Features (Week 3-4)
- Decision Detail screen
- Log Outcome flow
- Local notifications
- Basic filtering/sorting

### Phase 3: Insights (Week 5)
- Calibration calculation
- Insights dashboard
- Settings screen

### Phase 4: Polish (Week 6)
- Empty states
- Error handling
- Accessibility
- Performance optimization
- App Store assets
