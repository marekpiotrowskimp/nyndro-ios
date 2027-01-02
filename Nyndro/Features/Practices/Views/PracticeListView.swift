//
//  PracticeListView.swift
//  Nyndro
//
//  Main practice list view
//

import SwiftUI
import SwiftData

/// Screens of the practices tab. All of them are in the navigation path, so a notification can return to the practice.
enum PracticeRoute: Hashable {
    case detail(Practice)
    case reminders(Practice)
    case history(Practice)
}

struct PracticeListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<Practice> { $0.isActive }, sort: \Practice.order)
    private var practices: [Practice]
    
    @ObservedObject private var navigator = PracticeNavigator.shared
    @State private var path: [PracticeRoute] = []
    @State private var practiceToEdit: Practice?
    @State private var showingAddPractice = false
    @State private var practiceToDelete: Practice?
    @State private var showingDeleteConfirmation = false
    
    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                Color.theme.background
                    .ignoresSafeArea()
                
                if practices.isEmpty {
                    emptyState
                } else {
                    practiceList
                }
            }
            .navigationTitle(L10n.Tab.practices)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { showingAddPractice = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddPractice) {
                AddPracticeView()
            }
            .sheet(item: $practiceToEdit) { practice in
                EditPracticeSheet(practice: practice)
            }
            .navigationDestination(for: PracticeRoute.self) { route in
                switch route {
                case .detail(let practice):
                    PracticeDetailView(practice: practice)
                        // Without its own identity, an open counter would move its session to the other practice
                        .id(practice.id)
                case .reminders(let practice):
                    RemindersListView(practice: practice)
                case .history(let practice):
                    PracticeHistoryView(practice: practice)
                }
            }
            .onChange(of: navigator.requestedPracticeID, initial: true) {
                openRequestedPractice()
            }
            #if DEBUG
            .onAppear {
                if ScreenshotMode.isActive, ["detail", "counter"].contains(ScreenshotMode.screen), path.isEmpty {
                    path = practices.filter { $0.order == ScreenshotMode.featuredPracticeOrder }.map { .detail($0) }
                }
            }
            #endif
            .alert(L10n.Common.delete, isPresented: $showingDeleteConfirmation) {
                Button(L10n.Common.cancel, role: .cancel) { }
                Button(L10n.Common.delete, role: .destructive) {
                    if let practice = practiceToDelete {
                        deletePractice(practice)
                    }
                }
            } message: {
                Text(L10n.Practice.deleteConfirmation)
            }
        }
    }
    
    // MARK: - Practice List
    
    private var practiceList: some View {
        ScrollView {
            LazyVStack(spacing: Spacing.listSpacing) {
                ForEach(practices) { practice in
                    NavigationLink(value: PracticeRoute.detail(practice)) {
                        PracticeCardView(practice: practice)
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button(action: {
                            practiceToEdit = practice
                        }) {
                            Label(L10n.Common.edit, systemImage: "pencil")
                        }
                        
                        Button(role: .destructive, action: {
                            practiceToDelete = practice
                            showingDeleteConfirmation = true
                        }) {
                            Label(L10n.Common.delete, systemImage: "trash")
                        }
                    }
                }
            }
            .padding(.horizontal, Spacing.screenHorizontal)
            .padding(.vertical, Spacing.md)
        }
    }
    
    // MARK: - Empty State
    
    private var emptyState: some View {
        EmptyStateView.practices {
            showingAddPractice = true
        }
    }
    
    // MARK: - Actions
    
    private func openRequestedPractice() {
        guard let practiceID = navigator.requestedPracticeID else { return }
        navigator.requestedPracticeID = nil
        
        // The practice may have been deleted after the notification was delivered
        guard let practice = practices.first(where: { $0.id == practiceID }) else { return }
        showingAddPractice = false
        practiceToEdit = nil
        path = [.detail(practice)]
    }
    
    private func deletePractice(_ practice: Practice) {
        practice.isActive = false
        NotificationService.shared.cancelAllReminders(for: practice)
        try? modelContext.save()
    }
}

// MARK: - Preview

#Preview {
    PracticeListView()
        .modelContainer(for: Practice.self, inMemory: true)
}
