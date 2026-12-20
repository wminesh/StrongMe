import SwiftUI

// MARK: - Template Card View (Workout Home)

struct TemplateCardView: View {
    let template: WorkoutTemplate
    let store: WorkoutStore
    let onStart: () -> Void
    let onSelect: () -> Void
    let onEdit: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @State private var showingDeleteConfirm = false

    private var exerciseNames: [String] {
        template.exercises.compactMap { store.exercise(for: $0.exerciseID)?.name }
    }

    private var summaryText: String {
        let count = template.exercises.count
        let prefix = "\(count) \(count == 1 ? "exercise" : "exercises")"
        if exerciseNames.isEmpty {
            return prefix
        }
        return "\(prefix): \(exerciseNames.joined(separator: ", "))"
    }

    var body: some View {
        Button(action: onSelect) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(template.name.isEmpty ? "Workout Template" : template.name)
                            .font(.system(size: 17, weight: .heavy))
                            .foregroundStyle(.primary)
                            .lineLimit(1)

                        Text(summaryText)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                            .lineLimit(2)
                    }

                    Spacer()

                    // Quick Start Button
                    Button(action: onStart) {
                        HStack(spacing: 5) {
                            Image(systemName: "play.fill")
                                .font(.system(size: 11, weight: .bold))
                            Text("Start")
                                .font(.system(size: 13, weight: .heavy))
                        }
                        .padding(.horizontal, 14)
                        .frame(height: 34)
                        .background(IronSignalTheme.signalOrange)
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                        .shadow(color: IronSignalTheme.signalOrange.opacity(0.3), radius: 4, y: 2)
                    }
                    .buttonStyle(.plain)

                    // Overflow Menu
                    Menu {
                        Button {
                            onStart()
                        } label: {
                            Label("Start Workout", systemImage: "play.fill")
                        }

                        Button {
                            onEdit()
                        } label: {
                            Label("Edit Routine", systemImage: "pencil")
                        }

                        Button {
                            _ = store.duplicateTemplate(id: template.id)
                        } label: {
                            Label("Duplicate", systemImage: "doc.on.doc")
                        }

                        Divider()

                        Button(role: .destructive) {
                            showingDeleteConfirm = true
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                            .frame(width: 32, height: 34)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }

                // Metadata Footer: Last performed date or creation
                if let lastUsed = template.lastUsedAt {
                    HStack(spacing: 6) {
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.system(size: 11))
                        Text("Last performed \(lastUsed.formatted(date: .abbreviated, time: .omitted))")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundStyle(IronSignalTheme.coolCyan)
                }
            }
            .padding(16)
            .background(IronSignalTheme.cardSurface(for: colorScheme))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(IronSignalTheme.cardBorder(for: colorScheme), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .confirmationDialog(
            "Delete \(template.name)?",
            isPresented: $showingDeleteConfirm,
            titleVisibility: .visible
        ) {
            Button("Delete Template", role: .destructive) {
                store.deleteTemplate(id: template.id)
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This template will be permanently removed.")
        }
    }
}

// MARK: - Template Detail Sheet

struct TemplateDetailSheet: View {
    let template: WorkoutTemplate
    let store: WorkoutStore
    let onStart: () -> Void
    let onEdit: () -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    // Header Card
                    VStack(alignment: .leading, spacing: 8) {
                        Text(template.name.isEmpty ? "Workout Template" : template.name)
                            .font(.system(size: 24, weight: .heavy))
                            .foregroundStyle(.primary)

                        if let notes = template.notes, !notes.isEmpty {
                            Text(notes)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                        }

                        HStack(spacing: 12) {
                            Label("\(template.exercises.count) exercises", systemImage: "dumbbell")
                            let totalPlanned = template.exercises.reduce(0) { $0 + $1.plannedSets }
                            Label("\(totalPlanned) sets planned", systemImage: "number")
                        }
                        .font(.system(size: 13, weight: .semibold, design: .monospaced))
                        .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                        .padding(.top, 4)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)

                    // Exercises Breakdown
                    VStack(alignment: .leading, spacing: 10) {
                        Text("EXERCISES")
                            .font(.system(size: 12, weight: .heavy))
                            .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                            .padding(.horizontal, 20)

                        VStack(spacing: 0) {
                            ForEach(Array(template.exercises.enumerated()), id: \.element.id) { index, item in
                                if let ex = store.exercise(for: item.exerciseID) {
                                    HStack(spacing: 14) {
                                        Text("\(index + 1)")
                                            .font(.system(size: 14, weight: .heavy, design: .monospaced))
                                            .foregroundStyle(IronSignalTheme.signalOrange)
                                            .frame(width: 24, alignment: .leading)

                                        VStack(alignment: .leading, spacing: 3) {
                                            Text(ex.name)
                                                .font(.system(size: 16, weight: .bold))
                                                .foregroundStyle(.primary)

                                            let lastHit = store.lastTrainedDescription(for: ex.muscleGroup)
                                            Text("\(ex.muscleGroup): \(lastHit) • \(ex.equipment)")
                                                .font(.caption)
                                                .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                                        }

                                        Spacer()

                                        Text("\(item.plannedSets) \(item.plannedSets == 1 ? "set" : "sets")")
                                            .font(.system(size: 14, weight: .semibold, design: .monospaced))
                                            .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)

                                    if index < template.exercises.count - 1 {
                                        Divider()
                                            .padding(.leading, 54)
                                    }
                                }
                            }
                        }
                        .background(IronSignalTheme.cardSurface(for: colorScheme))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(IronSignalTheme.cardBorder(for: colorScheme), lineWidth: 1)
                        )
                        .padding(.horizontal, 16)
                    }

                    Spacer()
                        .frame(height: 80)
                }
            }
            .background(IronSignalTheme.background(for: colorScheme))
            .safeAreaInset(edge: .bottom) {
                // Bottom Start Button Bar
                Button {
                    dismiss()
                    onStart()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "play.fill")
                            .font(.system(size: 17, weight: .bold))
                        Text("Start This Workout")
                            .font(.system(size: 18, weight: .heavy))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(IronSignalTheme.signalOrange)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .shadow(color: IronSignalTheme.signalOrange.opacity(0.35), radius: 8, y: 4)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    IronSignalTheme.background(for: colorScheme)
                        .opacity(0.95)
                )
            }
            .navigationTitle("Template Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Edit") {
                        dismiss()
                        onEdit()
                    }
                    .fontWeight(.bold)
                }
            }
        }
    }
}

// MARK: - Template Editor View

struct TemplateEditorView: View {
    let store: WorkoutStore
    var initialTemplate: WorkoutTemplate?
    let onSave: ((WorkoutTemplate) -> Void)?

    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var name: String = ""
    @State private var notes: String = ""
    @State private var exercises: [WorkoutExercise] = []
    @State private var showingAddExerciseSheet = false

    init(
        store: WorkoutStore,
        initialTemplate: WorkoutTemplate? = nil,
        onSave: ((WorkoutTemplate) -> Void)? = nil
    ) {
        self.store = store
        self.initialTemplate = initialTemplate
        self.onSave = onSave
        _name = State(initialValue: initialTemplate?.name ?? "")
        _notes = State(initialValue: initialTemplate?.notes ?? "")
        _exercises = State(initialValue: initialTemplate?.exercises ?? [])
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Template Details") {
                    TextField("Routine Name (e.g., Push Day)", text: $name)
                        .font(.system(size: 16, weight: .semibold))

                    TextField("Optional Notes / Instructions", text: $notes, axis: .vertical)
                        .font(.system(size: 15))
                        .lineLimit(2...4)
                }

                Section {
                    if exercises.isEmpty {
                        VStack(spacing: 8) {
                            Text("No exercises added yet")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                            Text("Tap Add Exercise below to start building your routine.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 12)
                    } else {
                        ForEach(Array(exercises.enumerated()), id: \.element.id) { index, item in
                            if let ex = store.exercise(for: item.exerciseID) {
                                exerciseRow(exercise: ex, workoutExercise: item, index: index)
                            }
                        }
                        .onMove(perform: moveExercises)
                        .onDelete(perform: deleteExercises)
                    }

                    Button {
                        showingAddExerciseSheet = true
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 16, weight: .bold))
                            Text("Add Exercises")
                                .font(.system(size: 15, weight: .bold))
                        }
                        .foregroundStyle(IronSignalTheme.signalOrange)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 4)
                    }
                } header: {
                    HStack {
                        Text("EXERCISES (\(exercises.count))")
                        Spacer()
                        if exercises.count > 1 {
                            EditButton()
                                .font(.caption.weight(.bold))
                                .foregroundStyle(IronSignalTheme.signalOrange)
                        }
                    }
                }
            }
            .navigationTitle(initialTemplate == nil ? "New Template" : "Edit Template")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveTemplate()
                        dismiss()
                    }
                    .fontWeight(.bold)
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || exercises.isEmpty)
                }
            }
            .sheet(isPresented: $showingAddExerciseSheet) {
                NavigationStack {
                    ExerciseLibraryView(store: store, selectionMode: true) { selected in
                        appendExercises(selected)
                    }
                }
            }
        }
    }

    // MARK: - Exercise Row in Editor

    @ViewBuilder
    private func exerciseRow(exercise: Exercise, workoutExercise: WorkoutExercise, index: Int) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(exercise.name)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.primary)

                Spacer()

                // Superset toggle badge
                Button {
                    toggleSuperset(at: index)
                } label: {
                    Text("Superset")
                        .font(.system(size: 11, weight: .bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(workoutExercise.supersetGroup != nil ? IronSignalTheme.coolCyan.opacity(0.2) : Color.secondary.opacity(0.12))
                        .foregroundStyle(workoutExercise.supersetGroup != nil ? IronSignalTheme.coolCyan : .secondary)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }

            HStack {
                let lastHit = store.lastTrainedDescription(for: exercise.muscleGroup)
                Text("\(exercise.muscleGroup): \(lastHit) • \(exercise.equipment)")
                    .font(.caption)
                    .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))

                Spacer()

                // Planned sets stepper
                HStack(spacing: 8) {
                    Button {
                        if workoutExercise.plannedSets > 1 {
                            updatePlannedSets(at: index, newCount: workoutExercise.plannedSets - 1)
                        }
                    } label: {
                        Image(systemName: "minus.circle.fill")
                            .font(.system(size: 20))
                            .foregroundStyle(workoutExercise.plannedSets > 1 ? IronSignalTheme.signalOrange : Color.secondary.opacity(0.3))
                    }
                    .buttonStyle(.plain)
                    .disabled(workoutExercise.plannedSets <= 1)

                    Text("\(workoutExercise.plannedSets) sets")
                        .font(.system(size: 13, weight: .heavy, design: .monospaced))
                        .frame(minWidth: 50, alignment: .center)

                    Button {
                        updatePlannedSets(at: index, newCount: workoutExercise.plannedSets + 1)
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 20))
                            .foregroundStyle(IronSignalTheme.signalOrange)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.vertical, 4)
    }

    // MARK: - Actions

    private func appendExercises(_ selected: [Exercise]) {
        for ex in selected {
            if !exercises.contains(where: { $0.exerciseID == ex.id }) {
                let pos = exercises.count
                let sets = (0..<3).map { LoggedSet(position: $0, kind: ex.kind) }
                let newEx = WorkoutExercise(
                    exerciseID: ex.id,
                    position: pos,
                    plannedSets: 3,
                    sets: sets
                )
                exercises.append(newEx)
            }
        }
    }

    private func moveExercises(from source: IndexSet, to destination: Int) {
        exercises.move(fromOffsets: source, toOffset: destination)
        for i in exercises.indices {
            exercises[i].position = i
        }
    }

    private func deleteExercises(at offsets: IndexSet) {
        exercises.remove(atOffsets: offsets)
        for i in exercises.indices {
            exercises[i].position = i
        }
    }

    private func updatePlannedSets(at index: Int, newCount: Int) {
        guard index < exercises.count else { return }
        let count = max(1, newCount)
        exercises[index].plannedSets = count
        let kind = store.exercise(for: exercises[index].exerciseID)?.kind ?? .weightReps

        while exercises[index].sets.count < count {
            let nextPos = exercises[index].sets.count
            exercises[index].sets.append(LoggedSet(position: nextPos, kind: kind))
        }
        while exercises[index].sets.count > count {
            exercises[index].sets.removeLast()
        }
    }

    private func toggleSuperset(at index: Int) {
        guard index < exercises.count else { return }
        if exercises[index].supersetGroup != nil {
            exercises[index].supersetGroup = nil
        } else {
            if index + 1 < exercises.count {
                let group = exercises[index + 1].supersetGroup ?? UUID()
                exercises[index].supersetGroup = group
                exercises[index + 1].supersetGroup = group
            } else if index > 0 {
                let group = exercises[index - 1].supersetGroup ?? UUID()
                exercises[index].supersetGroup = group
                exercises[index - 1].supersetGroup = group
            } else {
                exercises[index].supersetGroup = UUID()
            }
        }
    }

    private func saveTemplate() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }

        let templateID = initialTemplate?.id ?? UUID()
        let notesText = notes.trimmingCharacters(in: .whitespacesAndNewlines)

        let saved = WorkoutTemplate(
            id: templateID,
            name: trimmedName,
            notes: notesText.isEmpty ? nil : notesText,
            exercises: exercises,
            createdAt: initialTemplate?.createdAt ?? .now,
            lastUsedAt: initialTemplate?.lastUsedAt
        )
        store.saveTemplate(saved)
        onSave?(saved)
    }
}

#Preview("Template Card") {
    let store = PreviewStoreHelper.makeSampleStore()
    TemplateCardView(
        template: store.templates.first ?? WorkoutTemplate(name: "Sample Push Routine"),
        store: store,
        onStart: {},
        onSelect: {},
        onEdit: {}
    )
    .padding()
    .preferredColorScheme(.dark)
}

#Preview("Template Detail Sheet") {
    let store = PreviewStoreHelper.makeSampleStore()
    TemplateDetailSheet(
        template: store.templates.first ?? WorkoutTemplate(name: "Sample Push Routine"),
        store: store,
        onStart: {},
        onEdit: {}
    )
    .preferredColorScheme(.dark)
}

#Preview("Template Editor") {
    let store = PreviewStoreHelper.makeSampleStore()
    TemplateEditorView(
        store: store,
        initialTemplate: store.templates.first
    )
    .preferredColorScheme(.dark)
}
