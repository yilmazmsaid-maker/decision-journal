import SwiftUI

/// The main home screen showing the decision list.
struct HomeView: View {
    @StateObject private var viewModel = DecisionListViewModel()
    @State private var showingNewDecision = false
    @State private var selectedDecision: CDDecision?

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                VStack(spacing: 0) {
                    // Filter picker
                    Picker("Filter", selection: $viewModel.selectedFilter) {
                        ForEach(DecisionListViewModel.Filter.allCases, id: \.self) { filter in
                            Text(filterLabel(filter)).tag(filter)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    .padding(.vertical, 8)

                    // Decision list
                    if viewModel.filteredDecisions.isEmpty {
                        emptyStateView
                    } else {
                        decisionList
                    }
                }

                // Floating action button
                Button {
                    showingNewDecision = true
                } label: {
                    Image(systemName: "plus")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .frame(width: 56, height: 56)
                        .background(AppConstants.Colors.primary)
                        .clipShape(Circle())
                        .shadow(color: AppConstants.Colors.primary.opacity(0.4), radius: 8, x: 0, y: 4)
                }
                .padding(.trailing, 20)
                .padding(.bottom, 20)
            }
            .navigationTitle(AppConstants.appName)
            .searchable(text: $viewModel.searchText, prompt: "Search decisions")
            .onChange(of: viewModel.selectedFilter) { _, _ in
                viewModel.fetchDecisions()
            }
            .onAppear {
                viewModel.fetchDecisions()
            }
            .refreshable {
                viewModel.fetchDecisions()
            }
            .sheet(isPresented: $showingNewDecision) {
                NewDecisionView {
                    viewModel.fetchDecisions()
                }
            }
            .navigationDestination(item: $selectedDecision) { decision in
                DecisionDetailView(decision: decision) {
                    viewModel.fetchDecisions()
                }
            }
        }
    }

    // MARK: - Subviews

    private var decisionList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(viewModel.filteredDecisions, id: \.id) { decision in
                    DecisionCardView(decision: decision)
                        .onTapGesture {
                            selectedDecision = decision
                        }
                        .contextMenu {
                            if decision.status == .pending {
                                Button {
                                    viewModel.archiveDecision(decision)
                                } label: {
                                    Label("Archive", systemImage: "archivebox")
                                }
                            }
                            Button(role: .destructive) {
                                viewModel.deleteDecision(decision)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
    }

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: emptyStateIcon)
                .font(.system(size: 48))
                .foregroundStyle(.secondary)

            Text(emptyStateTitle)
                .font(.headline)

            Text(emptyStateMessage)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Spacer()
        }
    }

    // MARK: - Helpers

    private func filterLabel(_ filter: DecisionListViewModel.Filter) -> String {
        switch filter {
        case .pending:
            let count = viewModel.needsReviewCount
            return count > 0 ? "Pending (\(count))" : "Pending"
        case .reviewed:
            return "Reviewed"
        case .all:
            return "All"
        }
    }

    private var emptyStateIcon: String {
        switch viewModel.selectedFilter {
        case .pending: return "checkmark.circle"
        case .reviewed: return "clock.arrow.circlepath"
        case .all: return "text.book.closed"
        }
    }

    private var emptyStateTitle: String {
        switch viewModel.selectedFilter {
        case .pending: return "All caught up!"
        case .reviewed: return "No reviewed decisions yet"
        case .all: return "No decisions yet"
        }
    }

    private var emptyStateMessage: String {
        switch viewModel.selectedFilter {
        case .pending:
            return "No decisions awaiting review."
        case .reviewed:
            return "Decisions will appear here once you log their outcomes."
        case .all:
            return "Start tracking your decisions to become a better decision-maker. Tap + to log your first decision."
        }
    }
}

// MARK: - CDDecision Hashable for navigationDestination

extension CDDecision: @retroactive Hashable {
    public static func == (lhs: CDDecision, rhs: CDDecision) -> Bool {
        lhs.id == rhs.id
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

#Preview {
    HomeView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
