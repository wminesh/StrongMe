import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @State private var store: WorkoutStore
    @State private var selectedTab: Int
    @State private var selectedHistoryWorkout: Workout? = nil
    @State private var showingFinishSheet = false
    @State private var showingDiscardWorkoutConfirmation = false
    @State private var showingLibrarySheet = false
    @State private var showingUndo = false
    
    // MARK: - Drag-to-Reorder & Expand/Collapse State
    @State private var expandedCardStates: [UUID: Bool] = [:]
    @State private var preDragExpandedStates: [UUID: Bool] = [:]
    @State private var draggingExerciseID: UUID? = nil

    init(store: WorkoutStore? = nil, selectedTab: Int = 0) {
        if let store {
            self._store = State(initialValue: store)
        } else {
            self._store = State(initialValue: WorkoutStore())
        }
        self._selectedTab = State(initialValue: selectedTab)
    }

    var body: some View {
        ZStack {
            // Main Tab View (Workout, History, Exercises, Profile)
            TabView(selection: $selectedTab) {
                // Tab 0: Train Home
                NavigationStack {
                    WorkoutHomeScreen(
                        store: store,
                        selectedTab: $selectedTab,
                        selectedHistoryWorkout: $selectedHistoryWorkout
                    )
                    .navigationTitle("Train")
                }
                .tabItem { Label("Train", systemImage: "dumbbell.fill") }
                .tag(0)

                // Tab 1: History
                NavigationStack {
                    HistoryView(store: store, selectedWorkout: $selectedHistoryWorkout)
                }
                .tabItem { Label("History", systemImage: "clock.arrow.circlepath") }
                .tag(1)

                // Tab 2: Exercises
                NavigationStack {
                    ExerciseLibraryView(store: store, selectionMode: false)
                }
                .tabItem { Label("Exercises", systemImage: "list.bullet") }
                .tag(2)

                // Tab 3: Profile
                NavigationStack {
                    ProfileView(store: store)
                }
                .tabItem { Label("Profile", systemImage: "person.crop.circle") }
                .tag(3)
            }
            .safeAreaInset(edge: .bottom) {
                // Mini-bar: 56 px strip above tab bar on EVERY tab while a workout is live and minimized
                if store.activeWorkout != nil && store.isMinimized {
                    WorkoutMiniBar(store: store)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }

            // Full-screen Active Workout Interface (revealed when workout is running and not minimized)
            if store.activeWorkout != nil && !store.isMinimized {
                activeWorkoutContainer
                    .background(IronSignalTheme.background(for: currentColorScheme).ignoresSafeArea())
                    .transition(.move(edge: .bottom))
                    .zIndex(10)
            }
        }
        .preferredColorScheme(colorSchemeForTheme(store.themeMode))
        .sheet(isPresented: $showingFinishSheet) {
            WorkoutFinishSheet(store: store)
        }
        .confirmationDialog(
            "Discard Workout?",
            isPresented: $showingDiscardWorkoutConfirmation,
            titleVisibility: .visible
        ) {
            Button("Discard Workout", role: .destructive) {
                store.discardActiveWorkout()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This workout and all recorded sets will be permanently deleted.")
        }
        .sheet(isPresented: $showingLibrarySheet) {
            NavigationStack {
                ExerciseLibraryView(store: store, selectionMode: true)
            }
        }
        .sheet(item: $store.showSavedSummary) { savedWorkout in
            NavigationStack {
                DeckSummaryCard(store: store) {
                    store.showSavedSummary = nil
                    selectedTab = 0
                }
                .navigationTitle("Workout Summary")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") {
                            store.showSavedSummary = nil
                            selectedTab = 0
                        }
                    }
                }
            }
        }
        .task {
            while !Task.isCancelled {
                store.now = .now
                try? await Task.sleep(for: .seconds(1))
            }
        }
    }

    // MARK: - Active Workout Container (Full Screen)

    private var activeWorkoutContainer: some View {
        VStack(spacing: 0) {
            // Sticky Progress Header with Home button, Finish button, completion bar, etc.
            WorkoutProgressHeader(
                store: store,
                onDiscard: { showingDiscardWorkoutConfirmation = true }
            )

            listViewContent
        }
    }

    // MARK: - List View Content

    private var listViewContent: some View {
        let workout = store.activeWorkout ?? Workout()
        
        return ZStack(alignment: .bottom) {
            ScrollView {
                VStack(spacing: 14) {
                    // Workout Name Banner
                    HStack {
                        TextField("Workout name (optional)", text: Binding(
                            get: { store.activeWorkout?.name ?? "" },
                            set: { val in
                                store.activeWorkout?.name = val
                                store.save()
                            }
                        ))
                        .font(.system(size: 18, weight: .bold))
                        .textFieldStyle(.plain)
                        .padding(.horizontal, 14)
                        .frame(height: 44)
                        .background(IronSignalTheme.cardSurface(for: currentColorScheme))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(IronSignalTheme.cardBorder(for: currentColorScheme), lineWidth: 1)
                        )
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                    // Add exercise button
                    Button {
                        showingLibrarySheet = true
                    } label: {
                        HStack {
                            Image(systemName: "plus")
                                .font(.system(size: 15, weight: .bold))
                            Text("Add exercise")
                                .font(.system(size: 16, weight: .bold))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(IronSignalTheme.signalOrange.opacity(0.15))
                        .foregroundStyle(IronSignalTheme.signalOrange)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 16)

                    // Undo delete notice
                    if showingUndo && store.lastDeletedExercise != nil {
                        HStack {
                            Text("Exercise removed")
                                .font(.system(size: 14, weight: .semibold))
                            Spacer()
                            Button("Undo") {
                                store.undoRemoveExercise()
                                showingUndo = false
                            }
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(IronSignalTheme.signalOrange)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(IronSignalTheme.cardSurface(for: currentColorScheme))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding(.horizontal, 16)
                    }

                    // Stack of Exercise Cards
                    if workout.exercises.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "dumbbell")
                                .font(.system(size: 44))
                                .foregroundStyle(.secondary)
                                .padding(.top, 40)
                            Text("Your workout starts empty by design.")
                                .font(.headline)
                            Text("Tap Add exercise above to build your session.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding()
                    } else {
                        VStack(spacing: 0) {
                            ForEach(Array(workout.exercises.enumerated()), id: \.element.id) { index, item in
                                if let ex = store.exercise(for: item.exerciseID) {
                                    let isNextSameGroup = index + 1 < workout.exercises.count &&
                                        item.supersetGroupID != nil &&
                                        workout.exercises[index + 1].supersetGroupID == item.supersetGroupID
                                    let isPrevSameGroup = index > 0 &&
                                        item.supersetGroupID != nil &&
                                        workout.exercises[index - 1].supersetGroupID == item.supersetGroupID

                                    ExerciseCardView(
                                        workoutExercise: item,
                                        exercise: ex,
                                        store: store,
                                        isConnectedToNextSuperset: isNextSameGroup,
                                        isConnectedToPrevSuperset: isPrevSameGroup,
                                        externalIsExpanded: bindingForExercise(item.id),
                                        onStartDrag: {
                                            startDragging(item)
                                        }
                                    )
                                    .opacity(draggingExerciseID == item.id ? 0.35 : 1.0)
                                    .scaleEffect(draggingExerciseID == item.id ? 0.98 : 1.0)
                                    .animation(.easeInOut(duration: 0.2), value: draggingExerciseID)
                                    .simultaneousGesture(
                                        TapGesture().onEnded {
                                            if draggingExerciseID != nil {
                                                finishDragging()
                                            }
                                        }
                                    )
                                    .onDrop(
                                        of: [.text, .plainText],
                                        delegate: ExerciseCardDropDelegate(
                                            targetItem: item,
                                            draggingID: $draggingExerciseID,
                                            onMove: { sourceID, targetID in
                                                moveExerciseItem(fromID: sourceID, toID: targetID)
                                            },
                                            onDropCompleted: {
                                                finishDragging()
                                            }
                                        )
                                    )

                                    // Inter-card Link Toggle & Spacing between adjacent cards
                                    if index + 1 < workout.exercises.count {
                                        let nextItem = workout.exercises[index + 1]
                                        let areLinked = isNextSameGroup

                                        HStack {
                                            if areLinked {
                                                // Tighter connected line indicator when linked
                                                Rectangle()
                                                    .fill(IronSignalTheme.coolCyan.opacity(0.8))
                                                    .frame(width: 2, height: 16)
                                                    .padding(.leading, 18)
                                                    .allowsHitTesting(false)
                                            }

                                            Spacer()

                                            Button {
                                                withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                                                    store.toggleLinkBetween(upperIndex: index, lowerIndex: index + 1)
                                                }
                                            } label: {
                                                HStack(spacing: 4) {
                                                    Image(systemName: areLinked ? "link" : "link.badge.plus")
                                                        .font(.system(size: 11, weight: .bold))
                                                    Text(areLinked ? "Unlink" : "Link Superset")
                                                        .font(.system(size: 10, weight: .bold))
                                                }
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 3)
                                                .background(
                                                    areLinked
                                                        ? IronSignalTheme.coolCyan.opacity(0.18)
                                                        : IronSignalTheme.cardSurface(for: currentColorScheme)
                                                )
                                                .foregroundStyle(
                                                    areLinked
                                                        ? IronSignalTheme.coolCyan
                                                        : IronSignalTheme.secondaryText(for: currentColorScheme)
                                                )
                                                .clipShape(Capsule())
                                                .overlay(
                                                    Capsule()
                                                        .stroke(
                                                            areLinked
                                                                ? IronSignalTheme.coolCyan.opacity(0.6)
                                                                : IronSignalTheme.cardBorder(for: currentColorScheme),
                                                            lineWidth: 1
                                                        )
                                                )
                                            }
                                            .buttonStyle(.plain)

                                            Spacer()
                                        }
                                        .frame(height: areLinked ? 14 : 22)
                                        .padding(.vertical, areLinked ? 1 : 4)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }

                    // Bottom padding for pinned timer bar
                    Spacer()
                        .frame(height: 80)
                }
            }

            // Pinned Rest Timer at bottom of screen in List view
            if store.restSecondsLeft > 0 || store.restIsPaused {
                PinnedRestTimerBar(store: store)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .padding(.bottom, 8)
            }
        }
    }

    private var currentColorScheme: ColorScheme {
        if store.themeMode == .dark { return .dark }
        if store.themeMode == .light { return .light }
        return .dark
    }

    private func colorSchemeForTheme(_ mode: AppThemeMode) -> ColorScheme? {
        switch mode {
        case .dark:
            return .dark
        case .light:
            return .light
        case .system:
            return nil
        }
    }

    // MARK: - Drag-to-Reorder & Collapse Helpers

    private func bindingForExercise(_ id: UUID) -> Binding<Bool> {
        Binding(
            get: {
                expandedCardStates[id] ?? true
            },
            set: { newValue in
                expandedCardStates[id] = newValue
            }
        )
    }

    private func startDragging(_ item: WorkoutExercise) {
        let currentExercises = store.activeWorkout?.exercises ?? []
        // Capture current expanded states for all exercises
        var captured: [UUID: Bool] = [:]
        for ex in currentExercises {
            captured[ex.id] = expandedCardStates[ex.id] ?? true
        }
        preDragExpandedStates = captured
        draggingExerciseID = item.id

        // Collapse all cards smoothly while dragging
        withAnimation(.easeInOut(duration: 0.22)) {
            for ex in currentExercises {
                expandedCardStates[ex.id] = false
            }
        }
    }

    private func moveExerciseItem(fromID: UUID, toID: UUID) {
        guard var workout = store.activeWorkout,
              let fromIndex = workout.exercises.firstIndex(where: { $0.id == fromID }),
              let toIndex = workout.exercises.firstIndex(where: { $0.id == toID }),
              fromIndex != toIndex else { return }

        withAnimation(.easeInOut(duration: 0.2)) {
            // Check if the dragged item belongs to a superset group
            if let groupID = workout.exercises[fromIndex].supersetGroupID {
                // Find all indices belonging to this superset
                let groupIndices = workout.exercises.enumerated()
                    .filter { $0.element.supersetGroupID == groupID }
                    .map(\.offset)

                let targetGroup = workout.exercises[toIndex].supersetGroupID
                if targetGroup == groupID {
                    // Moving within the same group: swap or reorder internally
                    workout.exercises.move(
                        fromOffsets: IndexSet(integer: fromIndex),
                        toOffset: toIndex > fromIndex ? toIndex + 1 : toIndex
                    )
                } else {
                    // Moving outside: move the entire superset group atomically
                    let indexSet = IndexSet(groupIndices)
                    // Calculate destination offset adjusting for removed elements
                    let destinationOffset: Int
                    if toIndex > (groupIndices.last ?? fromIndex) {
                        destinationOffset = toIndex + 1
                    } else {
                        destinationOffset = toIndex
                    }
                    workout.exercises.move(fromOffsets: indexSet, toOffset: min(destinationOffset, workout.exercises.count))
                }
            } else {
                // Standalone item: standard single move
                workout.exercises.move(
                    fromOffsets: IndexSet(integer: fromIndex),
                    toOffset: toIndex > fromIndex ? toIndex + 1 : toIndex
                )
            }

            for (idx, _) in workout.exercises.enumerated() {
                workout.exercises[idx].position = idx
                workout.exercises[idx].orderIndex = idx
            }
            store.activeWorkout = workout
        }
    }

    private func finishDragging() {
        guard draggingExerciseID != nil else { return }
        draggingExerciseID = nil

        // Persist final order & save
        if var workout = store.activeWorkout {
            for (idx, _) in workout.exercises.enumerated() {
                workout.exercises[idx].position = idx
                workout.exercises[idx].orderIndex = idx
            }
            store.activeWorkout = workout
            store.save()
        }

        // Restore previous expanded states smoothly
        withAnimation(.easeInOut(duration: 0.25)) {
            expandedCardStates = preDragExpandedStates
        }
    }
}

// MARK: - ExerciseCardDropDelegate

struct ExerciseCardDropDelegate: DropDelegate {
    let targetItem: WorkoutExercise
    @Binding var draggingID: UUID?
    let onMove: (UUID, UUID) -> Void
    let onDropCompleted: () -> Void

    func dropEntered(info: DropInfo) {
        guard let sourceID = draggingID, sourceID != targetItem.id else { return }
        onMove(sourceID, targetItem.id)
    }

    func performDrop(info: DropInfo) -> Bool {
        onDropCompleted()
        return true
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        DropProposal(operation: .move)
    }
}

// MARK: - History View

struct HistoryView: View {
    let store: WorkoutStore
    @Binding var selectedWorkout: Workout?
    @Environment(\.colorScheme) private var colorScheme
    @State private var showingClearAllConfirmation = false

    var body: some View {
        List {
            if store.workouts.isEmpty {
                ContentUnavailableView(
                    "No workouts yet",
                    systemImage: "calendar",
                    description: Text("Finished workouts will appear here.")
                )
            } else {
                ForEach(store.workouts) { workout in
                    NavigationLink {
                        SavedWorkoutDetailView(workout: workout, store: store)
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(workout.name.isEmpty ? "Workout" : workout.name)
                                    .font(.system(size: 17, weight: .bold))
                                Spacer()
                                Text(workout.startedAt, format: .dateTime.month().day().year())
                                    .font(.system(size: 13, weight: .semibold, design: .monospaced))
                                    .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                            }
                            
                            let volume = WorkoutLogic.totalVolume(for: workout, unit: store.weightUnit)
                            Text("\(workout.exercises.count) exercises • \(workout.completedSets) sets • \(Int(volume)) \(store.weightUnit.rawValue)")
                                .font(.caption)
                                .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                        }
                        .padding(.vertical, 4)
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            store.deleteWorkout(id: workout.id)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                    .contextMenu {
                        Button(role: .destructive) {
                            store.deleteWorkout(id: workout.id)
                        } label: {
                            Label("Delete Workout", systemImage: "trash")
                        }
                    }
                }
                .onDelete { indexSet in
                    store.deleteWorkouts(at: indexSet)
                }
            }
        }
        .navigationTitle("History")
        .navigationDestination(item: $selectedWorkout) { workout in
            SavedWorkoutDetailView(workout: workout, store: store)
        }
        .toolbar {
            if !store.workouts.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button(role: .destructive) {
                            showingClearAllConfirmation = true
                        } label: {
                            Label("Clear All Workouts", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
        }
        .confirmationDialog(
            "Clear All Workouts?",
            isPresented: $showingClearAllConfirmation,
            titleVisibility: .visible
        ) {
            Button("Clear All", role: .destructive) {
                store.clearAllWorkouts()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently delete all finished workouts and clear your workout history. This action cannot be undone.")
        }
    }
}

// MARK: - Saved Workout Detail View

struct SavedWorkoutDetailView: View {
    let workout: Workout
    let store: WorkoutStore
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @Environment(\.colorScheme) private var colorScheme
    @State private var showingSavedAlert = false
    @State private var showingDeleteConfirmation = false
    @State private var createdTemplate: WorkoutTemplate? = nil
    @State private var showingTemplateEditor = false

    var body: some View {
        Form {
            Section("Workout") {
                TextField("Workout name", text: $name)
                    .onAppear { name = workout.name }
                    .onChange(of: name) { _, value in
                        var updated = workout
                        updated.name = value
                        store.updateSavedWorkout(updated)
                    }
                LabeledContent("Date", value: workout.startedAt.formatted(date: .abbreviated, time: .shortened))
                
                let vol = WorkoutLogic.totalVolume(for: workout, unit: store.weightUnit)
                LabeledContent("Total Volume", value: "\(Int(vol)) \(store.weightUnit.rawValue)")

                Button {
                    let template = store.createTemplate(from: workout)
                    createdTemplate = template
                    showingSavedAlert = true
                } label: {
                    HStack {
                        Image(systemName: "doc.badge.plus")
                            .foregroundStyle(IronSignalTheme.signalOrange)
                        Text("Save as Template Routine")
                            .fontWeight(.semibold)
                            .foregroundStyle(.primary)
                    }
                }
            }

            ForEach(workout.exercises) { workoutExercise in
                if let exercise = store.exercise(for: workoutExercise.exerciseID) {
                    Section(exercise.name) {
                        ForEach(workoutExercise.sets) { set in
                            HStack {
                                Text("Set \(set.position + 1)")
                                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                                    .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                                    .frame(width: 44, alignment: .leading)
                                
                                Text(setSummary(set, unit: store.weightUnit))
                                    .font(.system(size: 15, weight: .medium, design: .monospaced))
                                
                                Spacer()
                                
                                if let rpe = set.rpe {
                                    Text("RPE \(String(format: "%.1f", rpe))")
                                        .font(.caption.bold())
                                        .foregroundStyle(IronSignalTheme.signalOrange)
                                }
                            }
                        }
                    }
                }
            }

            Section {
                Button(role: .destructive) {
                    showingDeleteConfirmation = true
                } label: {
                    HStack {
                        Spacer()
                        Label("Delete Workout", systemImage: "trash")
                        Spacer()
                    }
                }
            }
        }
        .navigationTitle(workout.name.isEmpty ? "Workout" : workout.name)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button {
                        let template = store.createTemplate(from: workout)
                        createdTemplate = template
                        showingSavedAlert = true
                    } label: {
                        Label("Save as Template", systemImage: "doc.badge.plus")
                    }

                    Button {
                        let template = store.createTemplate(from: workout)
                        createdTemplate = template
                        showingTemplateEditor = true
                    } label: {
                        Label("Save & Edit Template...", systemImage: "pencil.and.list.clipboard")
                    }

                    Divider()

                    Button(role: .destructive) {
                        showingDeleteConfirmation = true
                    } label: {
                        Label("Delete Workout", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .confirmationDialog(
            "Delete Workout?",
            isPresented: $showingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete Workout", role: .destructive) {
                store.deleteWorkout(id: workout.id)
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Are you sure you want to permanently delete this workout? This action cannot be undone.")
        }
        .alert("Template Saved!", isPresented: $showingSavedAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Saved as \"\(createdTemplate?.name ?? "Routine")\". You can now start or customize this routine anytime from the Workout tab.")
        }
        .sheet(isPresented: $showingTemplateEditor) {
            if let createdTemplate {
                TemplateEditorView(store: store, initialTemplate: createdTemplate)
            }
        }
    }

    private func setSummary(_ set: LoggedSet, unit: WeightUnit) -> String {
        var parts: [String] = []
        if let w = set.weight, w > 0 {
            parts.append(WorkoutLogic.formatWeight(kg: w, unit: unit))
        }
        if let r = set.reps, r > 0 {
            parts.append("\(r) reps")
        }
        if let d = set.distance, d > 0 {
            parts.append(String(format: "%.1f km", d))
        }
        if let dur = set.duration, dur > 0 {
            parts.append("\(dur)s")
        }
        return parts.isEmpty ? "—" : parts.joined(separator: " × ")
    }
}

// MARK: - Exercise Library View

struct ExerciseLibraryView: View {
    @Bindable var store: WorkoutStore
    let selectionMode: Bool
    var onSelect: (([Exercise]) -> Void)? = nil
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @State private var searchText = ""
    @State private var selectedIDs = Set<String>()
    @State private var selectionOrder: [String] = []
    @State private var selectedMuscleGroup: String = "All"
    @State private var selectedCategory: String = "All"
    @State private var showingNewExercise = false
    @State private var selectedExerciseForDetail: Exercise? = nil
    @State private var exercisePendingDelete: Exercise? = nil

    private let muscleGroups = ["All", "Abs", "Back", "Biceps", "Calves", "Chest", "Forearms", "Glutes", "Hamstrings", "Quads", "Shoulders", "Triceps", "Cardio", "Full Body", "Other"]
    private let categories = ["All", "Barbell", "Dumbbell", "Cable", "Machine", "Bodyweight", "Kettlebell", "Cardio", "Other"]

    private var filteredExercises: [Exercise] {
        store.exercises.filter { exercise in
            guard !exercise.archived else { return false }
            
            let matchesText: Bool
            if searchText.isEmpty {
                matchesText = true
            } else {
                let lowerSearch = searchText.lowercased()
                matchesText = exercise.name.lowercased().contains(lowerSearch) ||
                    exercise.aliases.contains { $0.lowercased().contains(lowerSearch) }
            }
            
            let matchesMuscle = selectedMuscleGroup == "All" || exercise.muscleGroup == selectedMuscleGroup
            let matchesCategory = selectedCategory == "All" || exercise.category == selectedCategory || exercise.equipment == selectedCategory
            
            return matchesText && matchesMuscle && matchesCategory
        }
    }

    private var groupedExercises: [(key: String, exercises: [Exercise])] {
        let sorted = filteredExercises.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        let dict = Dictionary(grouping: sorted) { ex -> String in
            String(ex.name.prefix(1)).uppercased()
        }
        return dict.keys.sorted().map { key in
            (key: key, exercises: dict[key] ?? [])
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Filter Pills Header
            filterBar
                .padding(.vertical, 8)
                .background(IronSignalTheme.cardSurface(for: colorScheme).opacity(0.4))
            
            Divider()

            ScrollViewReader { proxy in
                ZStack(alignment: .trailing) {
                    List {
                        if selectionMode {
                            Section {
                                Text("Select one or more exercises to add to your session.")
                                    .font(.subheadline)
                                    .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                            }
                        }
                        
                        ForEach(groupedExercises, id: \.key) { section in
                            Section(header: Text(section.key).font(.system(size: 14, weight: .heavy)).id(section.key)) {
                                ForEach(section.exercises) { exercise in
                                    exerciseRow(for: exercise)
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                    
                    // Alphabet Jump Scroller (Trailing edge index)
                    if groupedExercises.count > 1 {
                        alphabetIndexScroller(proxy: proxy)
                            .padding(.trailing, 4)
                    }
                }
            }
        }
        .navigationTitle(selectionMode ? "Add Exercises" : "Exercises")
        .searchable(text: $searchText, prompt: "Search exercises or aliases")
        .toolbar {
            if !selectionMode {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingNewExercise = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            if selectionMode {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add (\(selectedIDs.count))") {
                        let selected = selectionOrder.compactMap { store.exercise(for: $0) }
                        if let onSelect {
                            onSelect(selected)
                        } else {
                            store.addExercises(selected)
                        }
                        dismiss()
                    }
                    .disabled(selectedIDs.isEmpty)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .sheet(isPresented: $showingNewExercise) {
            NavigationStack { NewExerciseView(store: store) }
        }
        .sheet(item: $selectedExerciseForDetail) { ex in
            NavigationStack {
                ExerciseDetailView(store: store, exerciseID: ex.id)
            }
        }
        .confirmationDialog(
            exercisePendingDelete != nil ? "Permanently Delete \(exercisePendingDelete!.name)?" : "Delete Exercise",
            isPresented: Binding(
                get: { exercisePendingDelete != nil },
                set: { if !$0 { exercisePendingDelete = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Permanently Delete", role: .destructive) {
                if let ex = exercisePendingDelete {
                    store.permanentlyDeleteExercise(ex.id)
                    exercisePendingDelete = nil
                }
            }
            Button("Cancel", role: .cancel) {
                exercisePendingDelete = nil
            }
        } message: {
            if let ex = exercisePendingDelete {
                Text("Are you sure you want to permanently delete \"\(ex.name)\"? This cannot be undone.")
            }
        }
    }

    // MARK: - Filter Bar
    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                // Muscle Filter Menu
                Menu {
                    ForEach(muscleGroups, id: \.self) { group in
                        Button {
                            selectedMuscleGroup = group
                        } label: {
                            HStack {
                                Text(group)
                                if selectedMuscleGroup == group {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text(selectedMuscleGroup == "All" ? "All Muscles" : selectedMuscleGroup)
                            .font(.system(size: 13, weight: .bold))
                        Image(systemName: "chevron.down")
                            .font(.system(size: 10, weight: .bold))
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(selectedMuscleGroup != "All" ? IronSignalTheme.signalOrange.opacity(0.15) : IronSignalTheme.cardSurface(for: colorScheme))
                    .foregroundStyle(selectedMuscleGroup != "All" ? IronSignalTheme.signalOrange : .primary)
                    .clipShape(Capsule())
                    .overlay(
                        Capsule().stroke(selectedMuscleGroup != "All" ? IronSignalTheme.signalOrange : Color.secondary.opacity(0.3), lineWidth: 1)
                    )
                }

                // Category Filter Menu
                Menu {
                    ForEach(categories, id: \.self) { cat in
                        Button {
                            selectedCategory = cat
                        } label: {
                            HStack {
                                Text(cat)
                                if selectedCategory == cat {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text(selectedCategory == "All" ? "All Equipment" : selectedCategory)
                            .font(.system(size: 13, weight: .bold))
                        Image(systemName: "chevron.down")
                            .font(.system(size: 10, weight: .bold))
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(selectedCategory != "All" ? IronSignalTheme.coolCyan.opacity(0.15) : IronSignalTheme.cardSurface(for: colorScheme))
                    .foregroundStyle(selectedCategory != "All" ? IronSignalTheme.coolCyan : .primary)
                    .clipShape(Capsule())
                    .overlay(
                        Capsule().stroke(selectedCategory != "All" ? IronSignalTheme.coolCyan : Color.secondary.opacity(0.3), lineWidth: 1)
                    )
                }
                
                if selectedMuscleGroup != "All" || selectedCategory != "All" {
                    Button {
                        selectedMuscleGroup = "All"
                        selectedCategory = "All"
                    } label: {
                        Text("Reset")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 6)
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }

    // MARK: - Alphabet Jump Scroller
    private func alphabetIndexScroller(proxy: ScrollViewProxy) -> some View {
        VStack(spacing: 2) {
            ForEach(groupedExercises, id: \.key) { section in
                Button {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        proxy.scrollTo(section.key, anchor: .top)
                    }
                } label: {
                    Text(section.key)
                        .font(.system(size: 10, weight: .heavy))
                        .foregroundStyle(IronSignalTheme.signalOrange)
                        .frame(width: 18, height: 16)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 4)
        .background(IronSignalTheme.cardSurface(for: colorScheme).opacity(0.75))
        .clipShape(Capsule())
    }

    // MARK: - Exercise Row
    @ViewBuilder
    private func exerciseRow(for exercise: Exercise) -> some View {
        HStack {
            Button {
                if selectionMode {
                    toggleSelection(for: exercise.id)
                } else {
                    selectedExerciseForDetail = exercise
                }
            } label: {
                VStack(alignment: .leading, spacing: 3) {
                    Text(exercise.name)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.primary)
                    
                    HStack(spacing: 6) {
                        let lastHit = store.lastTrainedDescription(for: exercise.muscleGroup)
                        Text("\(exercise.muscleGroup): \(lastHit) • \(exercise.equipment)")
                            .font(.caption)
                            .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                        
                        if exercise.isCustom {
                            Text("CUSTOM")
                                .font(.system(size: 9, weight: .heavy))
                                .padding(.horizontal, 4)
                                .padding(.vertical, 1)
                                .background(IronSignalTheme.recordGold.opacity(0.2))
                                .foregroundStyle(IronSignalTheme.recordGold)
                                .clipShape(Capsule())
                        }
                    }
                    
                    // Previous result subtitle if available
                    if let lastSet = store.lastPerformance(for: exercise.id) {
                        let text = formatSetSummary(lastSet, unit: store.weightUnit)
                        if !text.isEmpty {
                            Text("Last: \(text)")
                                .font(.caption2)
                                .foregroundStyle(IronSignalTheme.coolCyan)
                        }
                    }
                }
            }
            .buttonStyle(.plain)

            Spacer()

            if selectionMode {
                Button {
                    toggleSelection(for: exercise.id)
                } label: {
                    if let index = selectionOrder.firstIndex(of: exercise.id) {
                        Text("\(index + 1)")
                            .font(.system(size: 12, weight: .heavy))
                            .foregroundStyle(.white)
                            .frame(width: 24, height: 24)
                            .background(IronSignalTheme.signalOrange)
                            .clipShape(Circle())
                    } else {
                        Image(systemName: "circle")
                            .foregroundStyle(.secondary)
                            .frame(width: 24, height: 24)
                    }
                }
                .buttonStyle(.plain)
            } else {
                Button {
                    selectedExerciseForDetail = exercise
                } label: {
                    Image(systemName: "info.circle")
                        .font(.system(size: 18))
                        .foregroundStyle(IronSignalTheme.signalOrange)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 4)
    }

    private func formatSetSummary(_ set: LoggedSet, unit: WeightUnit) -> String {
        var parts: [String] = []
        if let w = set.weight, w > 0 {
            parts.append(WorkoutLogic.formatWeight(kg: w, unit: unit))
        }
        if let r = set.reps, r > 0 {
            parts.append("\(r) reps")
        }
        if let d = set.distance, d > 0 {
            parts.append(String(format: "%.1f km", d))
        }
        if let s = set.duration, s > 0 {
            parts.append("\(s)s")
        }
        return parts.joined(separator: " × ")
    }

    private func toggleSelection(for id: String) {
        guard selectionMode else { return }
        if selectedIDs.contains(id) {
            selectedIDs.remove(id)
            selectionOrder.removeAll { $0 == id }
        } else {
            selectedIDs.insert(id)
            selectionOrder.append(id)
        }
    }
}

// MARK: - New Exercise View

struct NewExerciseView: View {
    let store: WorkoutStore
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var muscleGroup = "Legs"
    @State private var equipment = "Barbell"
    @State private var kind = ExerciseKind.weightReps

    let muscleGroups = ["Abs", "Back", "Biceps", "Calves", "Chest", "Forearms", "Glutes", "Hamstrings", "Quads", "Shoulders", "Triceps", "Cardio", "Full Body", "Other"]
    let equipments = ["Barbell", "Dumbbell", "Cable", "Machine", "Bodyweight", "Kettlebell", "None", "Other"]

    var body: some View {
        Form {
            Section("Details") {
                TextField("Exercise Name", text: $name)
                
                Picker("Muscle Group", selection: $muscleGroup) {
                    ForEach(muscleGroups, id: \.self) { Text($0).tag($0) }
                }
                
                Picker("Equipment", selection: $equipment) {
                    ForEach(equipments, id: \.self) { Text($0).tag($0) }
                }
                
                Picker("Exercise Type", selection: $kind) {
                    ForEach(ExerciseKind.allCases) { kind in
                        Text(kind.rawValue).tag(kind)
                    }
                }
            }
        }
        .navigationTitle("New Exercise")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    store.addCustomExercise(name: name, muscleGroup: muscleGroup, equipment: equipment, kind: kind)
                    dismiss()
                }
                .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
    }
}

// MARK: - Profile View

struct ProfileView: View {
    let store: WorkoutStore
    @Environment(\.colorScheme) private var colorScheme
    @State private var showingClearConfirmation = false

    var body: some View {
        Form {
            Section("Stats") {
                LabeledContent("Workouts completed", value: "\(store.workouts.count)")
                LabeledContent("Sets logged", value: "\(store.workouts.reduce(0) { $0 + $1.completedSets })")
            }

            Section("Logging Preferences") {
                Picker("Default Weight Unit", selection: Binding(
                    get: { store.weightUnit },
                    set: { store.weightUnit = $0; store.save() }
                )) {
                    ForEach(WeightUnit.allCases) { unit in
                        Text(unit.rawValue.uppercased()).tag(unit)
                    }
                }
                
                Toggle("Show RPE (Rate of Perceived Exertion)", isOn: Binding(
                    get: { store.rpeEnabled },
                    set: { store.rpeEnabled = $0; store.save() }
                ))
                
                Stepper("Default Rest Timer: \(store.defaultRestSeconds)s", value: Binding(
                    get: { store.defaultRestSeconds },
                    set: { store.defaultRestSeconds = $0; store.save() }
                ), in: 15...600, step: 15)
                
                Picker("Theme", selection: Binding(
                    get: { store.themeMode },
                    set: { store.themeMode = $0; store.save() }
                )) {
                    ForEach(AppThemeMode.allCases) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
            }

            Section("Export") {
                ShareLink(item: store.csvExport(), preview: SharePreview("StrongMe workouts.csv")) {
                    Label("Export Workouts as CSV", systemImage: "square.and.arrow.up")
                }
                Text("Weights are exported in kg, one row per set.")
                    .font(.caption)
                    .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
            }

            Section("Data Management") {
                Button(role: .destructive) {
                    showingClearConfirmation = true
                } label: {
                    Label("Clear All Workouts", systemImage: "trash")
                }
                .disabled(store.workouts.isEmpty)
            }
        }
        .navigationTitle("Profile")
        .confirmationDialog(
            "Clear All Workouts?",
            isPresented: $showingClearConfirmation,
            titleVisibility: .visible
        ) {
            Button("Clear All", role: .destructive) {
                store.clearAllWorkouts()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently delete all finished workouts and clear your workout history. This action cannot be undone.")
        }
    }
}

// MARK: - Previews & Sample Data Helper

@MainActor
enum PreviewStoreHelper {
    static func makeSampleStore(active: Bool = false, minimized: Bool = false) -> WorkoutStore {
        let store = WorkoutStore()
        
        let bench = store.exercises.first { $0.name.localizedCaseInsensitiveContains("bench press") } ?? store.exercises[0]
        let incline = store.exercises.first { $0.name.localizedCaseInsensitiveContains("incline dumbbell") } ?? store.exercises[1]
        let tricep = store.exercises.first { $0.name.localizedCaseInsensitiveContains("tricep pushdown") } ?? store.exercises[2]
        let deadlift = store.exercises.first { $0.name.localizedCaseInsensitiveContains("deadlift") } ?? store.exercises[3]
        let pulldown = store.exercises.first { $0.name.localizedCaseInsensitiveContains("lat pulldown") } ?? store.exercises[4]
        let curl = store.exercises.first { $0.name.localizedCaseInsensitiveContains("bicep curl") } ?? store.exercises[5]
        let squat = store.exercises.first { $0.name.localizedCaseInsensitiveContains("squat") } ?? store.exercises[6]
        let rdl = store.exercises.first { $0.name.localizedCaseInsensitiveContains("romanian deadlift") } ?? store.exercises[7]

        // 1. Past workouts
        let twoDaysAgo = Calendar.current.date(byAdding: .day, value: -2, to: Date()) ?? Date()
        let fourDaysAgo = Calendar.current.date(byAdding: .day, value: -4, to: Date()) ?? Date()
        let sixDaysAgo = Calendar.current.date(byAdding: .day, value: -6, to: Date()) ?? Date()

        var past1 = Workout(
            name: "Push Day - Heavy Bench",
            startedAt: twoDaysAgo,
            endedAt: twoDaysAgo.addingTimeInterval(3300)
        )
        past1.exercises = [
            WorkoutExercise(
                exerciseID: bench.id,
                position: 0,
                sets: [
                    LoggedSet(position: 0, kind: .weightReps, weight: 80.0, reps: 8, rpe: 7.5, completed: true),
                    LoggedSet(position: 1, kind: .weightReps, weight: 85.0, reps: 6, rpe: 8.0, completed: true),
                    LoggedSet(position: 2, kind: .weightReps, weight: 90.0, reps: 5, rpe: 9.0, completed: true)
                ]
            ),
            WorkoutExercise(
                exerciseID: incline.id,
                position: 1,
                sets: [
                    LoggedSet(position: 0, kind: .weightReps, weight: 32.0, reps: 10, rpe: 8.0, completed: true),
                    LoggedSet(position: 1, kind: .weightReps, weight: 32.0, reps: 8, rpe: 8.5, completed: true)
                ]
            ),
            WorkoutExercise(
                exerciseID: tricep.id,
                position: 2,
                sets: [
                    LoggedSet(position: 0, kind: .weightReps, weight: 35.0, reps: 12, rpe: 8.0, completed: true),
                    LoggedSet(position: 1, kind: .weightReps, weight: 40.0, reps: 10, rpe: 9.0, completed: true)
                ]
            )
        ]

        var past2 = Workout(
            name: "Pull Day - Back & Biceps",
            startedAt: fourDaysAgo,
            endedAt: fourDaysAgo.addingTimeInterval(3000)
        )
        past2.exercises = [
            WorkoutExercise(
                exerciseID: deadlift.id,
                position: 0,
                sets: [
                    LoggedSet(position: 0, kind: .weightReps, weight: 140.0, reps: 5, rpe: 8.0, completed: true),
                    LoggedSet(position: 1, kind: .weightReps, weight: 150.0, reps: 5, rpe: 8.5, completed: true),
                    LoggedSet(position: 2, kind: .weightReps, weight: 160.0, reps: 4, rpe: 9.5, completed: true)
                ]
            ),
            WorkoutExercise(
                exerciseID: pulldown.id,
                position: 1,
                sets: [
                    LoggedSet(position: 0, kind: .weightReps, weight: 65.0, reps: 10, rpe: 7.5, completed: true),
                    LoggedSet(position: 1, kind: .weightReps, weight: 70.0, reps: 8, rpe: 8.5, completed: true)
                ]
            ),
            WorkoutExercise(
                exerciseID: curl.id,
                position: 2,
                sets: [
                    LoggedSet(position: 0, kind: .weightReps, weight: 16.0, reps: 10, rpe: 8.0, completed: true),
                    LoggedSet(position: 1, kind: .weightReps, weight: 18.0, reps: 8, rpe: 9.0, completed: true)
                ]
            )
        ]

        var past3 = Workout(
            name: "Legs & Core Strength",
            startedAt: sixDaysAgo,
            endedAt: sixDaysAgo.addingTimeInterval(3600)
        )
        past3.exercises = [
            WorkoutExercise(
                exerciseID: squat.id,
                position: 0,
                sets: [
                    LoggedSet(position: 0, kind: .weightReps, weight: 100.0, reps: 6, rpe: 8.0, completed: true),
                    LoggedSet(position: 1, kind: .weightReps, weight: 110.0, reps: 5, rpe: 8.5, completed: true),
                    LoggedSet(position: 2, kind: .weightReps, weight: 120.0, reps: 4, rpe: 9.0, completed: true)
                ]
            ),
            WorkoutExercise(
                exerciseID: rdl.id,
                position: 1,
                sets: [
                    LoggedSet(position: 0, kind: .weightReps, weight: 90.0, reps: 8, rpe: 8.0, completed: true),
                    LoggedSet(position: 1, kind: .weightReps, weight: 95.0, reps: 8, rpe: 8.5, completed: true)
                ]
            )
        ]

        store.workouts = [past1, past2, past3]

        if active {
            var activeW = Workout(
                name: "Chest & Arms Power",
                startedAt: Date().addingTimeInterval(-1680)
            )
            activeW.exercises = [
                WorkoutExercise(
                    exerciseID: bench.id,
                    position: 0,
                    sets: [
                        LoggedSet(position: 0, kind: .weightReps, weight: 85.0, reps: 6, rpe: 8.0, completed: true),
                        LoggedSet(position: 1, kind: .weightReps, weight: 85.0, reps: 6, rpe: 8.5, completed: true),
                        LoggedSet(position: 2, kind: .weightReps, weight: 85.0, reps: 6, rpe: nil, completed: false),
                        LoggedSet(position: 3, kind: .weightReps, weight: 85.0, reps: 6, rpe: nil, completed: false)
                    ]
                ),
                WorkoutExercise(
                    exerciseID: incline.id,
                    position: 1,
                    sets: [
                        LoggedSet(position: 0, kind: .weightReps, weight: 32.0, reps: 8, rpe: nil, completed: false),
                        LoggedSet(position: 1, kind: .weightReps, weight: 32.0, reps: 8, rpe: nil, completed: false)
                    ]
                ),
                WorkoutExercise(
                    exerciseID: tricep.id,
                    position: 2,
                    sets: [
                        LoggedSet(position: 0, kind: .weightReps, weight: 35.0, reps: 12, rpe: nil, completed: false),
                        LoggedSet(position: 1, kind: .weightReps, weight: 35.0, reps: 12, rpe: nil, completed: false)
                    ]
                )
            ]
            store.activeWorkout = activeW
            store.isMinimized = minimized
            store.restEndsAt = Date().addingTimeInterval(75)
            store.restSecondsRemaining = 75
        } else {
            store.activeWorkout = nil
            store.isMinimized = false
        }

        return store
    }
}

#Preview("01 - Workout Home") {
    ContentView(store: PreviewStoreHelper.makeSampleStore(active: false), selectedTab: 0)
}

#Preview("02 - Workout Home Active Minimized") {
    ContentView(store: PreviewStoreHelper.makeSampleStore(active: true, minimized: true), selectedTab: 0)
}

#Preview("03 - History") {
    ContentView(store: PreviewStoreHelper.makeSampleStore(), selectedTab: 1)
}

#Preview("04 - Exercise Library") {
    ContentView(store: PreviewStoreHelper.makeSampleStore(), selectedTab: 2)
}

#Preview("05 - Profile") {
    ContentView(store: PreviewStoreHelper.makeSampleStore(), selectedTab: 3)
}

#Preview("06 - Active Workout") {
    ContentView(store: PreviewStoreHelper.makeSampleStore(active: true, minimized: false), selectedTab: 0)
}

#Preview("08 - Saved Workout Detail") {
    let store = PreviewStoreHelper.makeSampleStore()
    NavigationStack {
        SavedWorkoutDetailView(workout: store.workouts[0], store: store)
    }
}

#Preview("09 - Exercise Detail") {
    let store = PreviewStoreHelper.makeSampleStore()
    let exID = store.exercises.first { $0.name.localizedCaseInsensitiveContains("bench press") }?.id ?? store.exercises[0].id
    NavigationStack {
        ExerciseDetailView(store: store, exerciseID: exID)
    }
}

#Preview("10 - Add Exercise Picker Sheet") {
    let store = PreviewStoreHelper.makeSampleStore(active: true)
    NavigationStack {
        ExerciseLibraryView(store: store, selectionMode: true)
    }
}

#Preview("11 - Workout Finish Sheet") {
    let store = PreviewStoreHelper.makeSampleStore(active: true)
    WorkoutFinishSheet(store: store)
}

#Preview("12 - Workout Summary Celebration") {
    let store = PreviewStoreHelper.makeSampleStore()
    NavigationStack {
        DeckSummaryCard(store: store) {}
    }
}

#Preview("13 - New Custom Exercise") {
    let store = PreviewStoreHelper.makeSampleStore()
    NavigationStack {
        NewExerciseView(store: store)
    }
}
