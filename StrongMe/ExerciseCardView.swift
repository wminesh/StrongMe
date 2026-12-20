import SwiftUI

// MARK: - Exercise Card (List View)

struct ExerciseCardView: View {
    let workoutExercise: WorkoutExercise
    let exercise: Exercise
    let store: WorkoutStore
    let isConnectedToNextSuperset: Bool
    let isConnectedToPrevSuperset: Bool
    var onStartDrag: (() -> Void)? = nil
    
    // MARK: - Expand / Collapse State
    // Stored as @State in the card for now; structured to be lifted into WorkoutExercise / WorkoutStore later.
    @State private var isExpanded: Bool
    private var externalIsExpanded: Binding<Bool>? = nil

    @Environment(\.colorScheme) private var colorScheme
    @State private var focusedSetID: UUID? = nil
    @State private var focusedFieldType: FieldType? = nil
    @State private var showingSwapSheet = false
    @State private var showingDeleteConfirm = false
    @State private var showingDetailSheet = false

    init(
        workoutExercise: WorkoutExercise,
        exercise: Exercise,
        store: WorkoutStore,
        isConnectedToNextSuperset: Bool = false,
        isConnectedToPrevSuperset: Bool = false,
        isExpanded: Bool = true,
        externalIsExpanded: Binding<Bool>? = nil,
        onStartDrag: (() -> Void)? = nil
    ) {
        self.workoutExercise = workoutExercise
        self.exercise = exercise
        self.store = store
        self.isConnectedToNextSuperset = isConnectedToNextSuperset
        self.isConnectedToPrevSuperset = isConnectedToPrevSuperset
        self._isExpanded = State(initialValue: externalIsExpanded?.wrappedValue ?? isExpanded)
        self.externalIsExpanded = externalIsExpanded
        self.onStartDrag = onStartDrag
    }

    enum FieldType: Hashable {
        case weight
        case reps
        case distance
        case duration
        case rpe
    }

    // Effective card unit
    var cardUnit: WeightUnit {
        workoutExercise.cardUnit ?? store.weightUnit
    }

    var completedSetsCount: Int {
        workoutExercise.sets.filter(\.completed).count
    }

    var totalSetsCount: Int {
        workoutExercise.sets.count
    }

    var setsDoneSummary: String {
        "\(completedSetsCount)/\(totalSetsCount) sets done"
    }

    var isAllCompleted: Bool {
        !workoutExercise.sets.isEmpty && workoutExercise.sets.allSatisfy(\.completed)
    }

    private var currentExpanded: Bool {
        externalIsExpanded?.wrappedValue ?? isExpanded
    }

    /// Toggles the expand/collapse state with a smooth animation.
    /// Structured as a single mutation point so it can be forwarded to a model/store action later.
    private func toggleExpanded() {
        withAnimation(.easeInOut(duration: 0.25)) {
            if currentExpanded {
                focusedSetID = nil
                focusedFieldType = nil
            }
            if let binding = externalIsExpanded {
                binding.wrappedValue.toggle()
            } else {
                isExpanded.toggle()
            }
        }
    }

    var body: some View {
        HStack(spacing: 0) {
            // Leading colored indicator bar for linked superset cards
            if workoutExercise.supersetGroupID != nil {
                RoundedRectangle(cornerRadius: 2)
                    .fill(IronSignalTheme.coolCyan)
                    .frame(width: 4)
                    .padding(.vertical, 8)
                    .padding(.leading, 4)
                    .transition(.opacity)
                    .allowsHitTesting(false)
            }

            VStack(spacing: 0) {
                headerView

                if currentExpanded {
                    expandedDetailsView
                        .transition(.opacity)
                }
            }
        }
        .clipped()
        .background(IronSignalTheme.cardSurface(for: colorScheme))
        .clipShape(
            RoundedRectangle(
                cornerRadius: (isConnectedToNextSuperset || isConnectedToPrevSuperset) ? 8 : 16
            )
        )
        .overlay(
            RoundedRectangle(
                cornerRadius: (isConnectedToNextSuperset || isConnectedToPrevSuperset) ? 8 : 16
            )
            .stroke(
                workoutExercise.supersetGroupID != nil ? IronSignalTheme.coolCyan.opacity(0.8) : IronSignalTheme.cardBorder(for: colorScheme),
                lineWidth: workoutExercise.supersetGroupID != nil ? 1.5 : 1
            )
            .allowsHitTesting(false)
        )
        .sheet(isPresented: $showingSwapSheet) {
            SwapExerciseSheet(store: store, targetWorkoutExerciseID: workoutExercise.id)
        }
        .sheet(isPresented: $showingDetailSheet) {
            NavigationStack {
                ExerciseDetailView(store: store, exerciseID: exercise.id)
            }
        }
        .confirmationDialog("Delete \(exercise.name)?", isPresented: $showingDeleteConfirm, titleVisibility: .visible) {
            Button("Delete exercise", role: .destructive) {
                store.removeExercise(workoutExercise.id)
            }
            Button("Cancel", role: .cancel) {}
        }
    }
    
    // MARK: - Header View (Tappable to toggle expand/collapse)
    
    private var headerView: some View {
        HStack(spacing: 8) {
            // Tappable Header Area
            Button {
                toggleExpanded()
            } label: {
                HStack(spacing: 8) {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text(exercise.name)
                                .font(.system(size: 17, weight: .bold))
                                .foregroundStyle(.primary)
                            
                            if workoutExercise.supersetGroup != nil {
                                Text("SUPERSET")
                                    .font(.system(size: 9, weight: .heavy))
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(IronSignalTheme.coolCyan.opacity(0.2))
                                    .foregroundStyle(IronSignalTheme.coolCyan)
                                    .clipShape(Capsule())
                            }
                        }
                        
                        if currentExpanded {
                            let lastHit = store.lastTrainedDescription(for: exercise.muscleGroup)
                            Text("\(exercise.muscleGroup): \(lastHit) • \(exercise.equipment)")
                                .font(.caption)
                                .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                                .lineLimit(1)
                        } else {
                            Text(setsDoneSummary)
                                .font(.caption)
                                .foregroundStyle(isAllCompleted ? IronSignalTheme.signalGreen : IronSignalTheme.secondaryText(for: colorScheme))
                                .lineLimit(1)
                        }
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.down")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .rotationEffect(.degrees(currentExpanded ? 180 : 0))
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            
            // Card Menu
            cardMenu

            // Dedicated Drag Handle for card reordering
            if let onStartDrag {
                Image(systemName: "line.3.horizontal")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme).opacity(0.6))
                    .frame(width: 28, height: 36)
                    .contentShape(Rectangle())
                    .onDrag {
                        onStartDrag()
                        return NSItemProvider(object: workoutExercise.id.uuidString as NSString)
                    }
            }
        }
        .frame(height: currentExpanded ? 44 : 48)
        .padding(.horizontal, 16)
        .padding(.top, currentExpanded ? 4 : 0)
    }
    
    // MARK: - Card Menu
    
    private var cardMenu: some View {
        Menu {
            Button {
                showingDetailSheet = true
            } label: {
                Label("Exercise Details", systemImage: "info.circle")
            }

            Button {
                toggleExpanded()
            } label: {
                Label(currentExpanded ? "Collapse Exercise" : "Expand Exercise", systemImage: currentExpanded ? "chevron.up.circle" : "chevron.down.circle")
            }

            Button {
                store.toggleSuperset(workoutExerciseID: workoutExercise.id)
            } label: {
                Label(workoutExercise.supersetGroup != nil ? "Remove from Superset" : "Link as Superset", systemImage: "link")
            }
            
            Button {
                store.moveExerciseCard(exerciseID: workoutExercise.id, direction: -1)
            } label: {
                Label("Move Up", systemImage: "arrow.up")
            }
            
            Button {
                store.moveExerciseCard(exerciseID: workoutExercise.id, direction: 1)
            } label: {
                Label("Move Down", systemImage: "arrow.down")
            }
            
            Button {
                showingSwapSheet = true
            } label: {
                Label("Swap Exercise", systemImage: "arrow.triangle.2.circlepath")
            }
            
            Divider()
            
            Button(role: .destructive) {
                showingDeleteConfirm = true
            } label: {
                Label("Delete Exercise", systemImage: "trash")
            }
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.secondary)
                .frame(width: 36, height: 36)
                .contentShape(Rectangle())
        }
    }
    
    // MARK: - Expanded Details View
    
    private var expandedDetailsView: some View {
        VStack(alignment: .leading, spacing: 12) {
            // "Last time" line with "Use last time" button
            if let lastPerf = store.lastPerformance(for: exercise.id) {
                HStack(spacing: 8) {
                    Text("Last time: \(setSummaryString(lastPerf, unit: cardUnit))")
                        .font(.caption)
                        .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                    
                    Spacer()
                    
                    Button {
                        store.prefillLastTime(for: workoutExercise.id)
                    } label: {
                        Text("Use last time")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(IronSignalTheme.signalOrange)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(IronSignalTheme.signalOrange.opacity(0.12))
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 16)
            }
            
            // Column Headers
            HStack(spacing: 6) {
                Text("SET").frame(width: 28, alignment: .leading)
                Text("PREV").frame(width: 62, alignment: .leading)
                if exercise.kind == .weightReps || exercise.kind == .bodyweight || exercise.kind == .assisted || exercise.kind == .weightDuration {
                    Text(cardUnit.rawValue.uppercased()).frame(minWidth: 50, maxWidth: .infinity)
                }
                if exercise.kind == .weightReps || exercise.kind == .bodyweight || exercise.kind == .assisted {
                    Text("REPS").frame(minWidth: 44, maxWidth: .infinity)
                }
                if exercise.kind == .distanceDuration {
                    Text("KM").frame(minWidth: 50, maxWidth: .infinity)
                }
                if exercise.kind == .duration || exercise.kind == .distanceDuration || exercise.kind == .weightDuration {
                    Text("SEC").frame(minWidth: 50, maxWidth: .infinity)
                }
                if store.rpeEnabled {
                    Text("RPE").frame(minWidth: 42, maxWidth: 50)
                }
                Text("").frame(width: 36) // Tick box space
            }
            .font(.system(size: 10, weight: .bold))
            .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
            .padding(.horizontal, 16)
            
            // Set rows (min 40 pt each)
            VStack(spacing: 4) {
                ForEach(workoutExercise.sets) { set in
                    VStack(spacing: 0) {
                        ListSetRow(
                            set: set,
                            exercise: exercise,
                            unit: cardUnit,
                            rpeEnabled: store.rpeEnabled,
                            previousResult: previousResultString(for: set.position),
                            isFocused: focusedSetID == set.id,
                            activeFieldType: focusedSetID == set.id ? focusedFieldType : nil,
                            onFieldFocused: { field in
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    focusedSetID = set.id
                                    focusedFieldType = field
                                }
                            },
                            onNext: { currentField in
                                advanceFocus(from: set.id, field: currentField)
                            },
                            onUpdate: { transform in
                                store.updateSet(exerciseID: workoutExercise.id, setID: set.id, update: transform)
                            },
                            onToggleComplete: {
                                store.toggleSet(exerciseID: workoutExercise.id, setID: set.id)
                            }
                        )
                        .frame(minHeight: 40)
                        
                        // Control strip under focused set row (36 pt tall)
                        if focusedSetID == set.id {
                            RowControlStrip(
                                unit: cardUnit,
                                currentWeightKg: set.weight,
                                currentRpe: set.rpe,
                                showRpeBar: focusedFieldType == .rpe || store.rpeEnabled,
                                onChipTapped: { delta, isSubtract in
                                    let newKg = WorkoutLogic.applyWeightChip(
                                        currentKg: set.weight,
                                        chipValueInUnit: delta,
                                        isSubtract: isSubtract,
                                        unit: cardUnit
                                    )
                                    store.updateSet(exerciseID: workoutExercise.id, setID: set.id) { target in
                                        target.weight = newKg
                                    }
                                },
                                onToggleUnit: {
                                    toggleCardUnit()
                                },
                                onSelectRpe: { rpe in
                                    store.updateSet(exerciseID: workoutExercise.id, setID: set.id) { target in
                                        target.rpe = rpe
                                    }
                                }
                            )
                            .frame(height: 36)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        }
                    }
                }
            }
            .padding(.horizontal, 12)
            
            // Add set button (under rows, pre-filled with the one above)
            Button {
                store.addSet(to: workoutExercise.id)
            } label: {
                HStack {
                    Image(systemName: "plus")
                        .font(.system(size: 13, weight: .bold))
                    Text("Add set")
                        .font(.system(size: 14, weight: .semibold))
                }
                .frame(maxWidth: .infinity)
                .frame(height: 36)
                .background(IronSignalTheme.secondaryText(for: colorScheme).opacity(0.12))
                .foregroundStyle(.primary)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
        }
        .padding(.top, 12)
    }
    
    // MARK: - Helpers
    
    private func toggleCardUnit() {
        guard var workout = store.activeWorkout,
              let idx = workout.exercises.firstIndex(where: { $0.id == workoutExercise.id }) else { return }
        let current = workout.exercises[idx].cardUnit ?? store.weightUnit
        let nextUnit: WeightUnit = current == .kilograms ? .pounds : .kilograms
        workout.exercises[idx].cardUnit = nextUnit
        store.activeWorkout = workout
        store.save()
    }
    
    private func previousResultString(for position: Int) -> String {
        // Look for same position in last performance workout
        for w in store.workouts {
            if let ex = w.exercises.first(where: { $0.exerciseID == exercise.id }) {
                if position < ex.sets.count {
                    let s = ex.sets[position]
                    return shortSetSummary(s, unit: cardUnit)
                }
            }
        }
        return "—"
    }
    
    private func shortSetSummary(_ set: LoggedSet, unit: WeightUnit) -> String {
        if let w = set.weight, let r = set.reps {
            let disp = w * unit.multiplier
            let wStr = disp.rounded() == disp ? "\(Int(disp))" : String(format: "%.1f", disp)
            return "\(wStr)×\(r)"
        }
        if let d = set.distance, let dur = set.duration {
            return String(format: "%.1fkm", d)
        }
        if let r = set.reps {
            return "\(r)r"
        }
        return "—"
    }
    
    private func setSummaryString(_ set: LoggedSet, unit: WeightUnit) -> String {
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
        return parts.joined(separator: " × ")
    }
    
    private func advanceFocus(from setID: UUID, field: FieldType) {
        guard let currentSetIndex = workoutExercise.sets.firstIndex(where: { $0.id == setID }) else { return }
        
        withAnimation(.easeInOut(duration: 0.2)) {
            switch field {
            case .weight:
                focusedFieldType = .reps
            case .reps:
                // Move to next set weight, or next exercise
                if currentSetIndex + 1 < workoutExercise.sets.count {
                    focusedSetID = workoutExercise.sets[currentSetIndex + 1].id
                    focusedFieldType = .weight
                } else {
                    focusedSetID = nil
                    focusedFieldType = nil
                }
            default:
                focusedSetID = nil
                focusedFieldType = nil
            }
        }
    }
}

// MARK: - List Set Row (40 pt tall)

struct ListSetRow: View {
    let set: LoggedSet
    let exercise: Exercise
    let unit: WeightUnit
    let rpeEnabled: Bool
    let previousResult: String
    let isFocused: Bool
    var activeFieldType: ExerciseCardView.FieldType? = nil
    let onFieldFocused: (ExerciseCardView.FieldType) -> Void
    let onNext: (ExerciseCardView.FieldType) -> Void
    let onUpdate: ((inout LoggedSet) -> Void) -> Void
    let onToggleComplete: () -> Void
    
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(spacing: 6) {
            // Set number
            Text("\(set.position + 1)")
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundStyle(set.completed ? IronSignalTheme.signalGreen : .secondary)
                .frame(width: 28, alignment: .center)
            
            // Previous result
            Text(previousResult)
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(width: 62, alignment: .leading)
            
            // Weight / Distance
            if exercise.kind == .weightReps || exercise.kind == .bodyweight || exercise.kind == .assisted || exercise.kind == .weightDuration {
                let dispWeight = WorkoutLogic.convertToDisplay(kg: set.weight, unit: unit) ?? 0.0
                CompactNumberInput(
                    value: dispWeight,
                    placeholder: "0",
                    isExternallyFocused: isFocused && activeFieldType == .weight,
                    onCommit: { val in
                        let kg = WorkoutLogic.convertToKg(displayValue: val, unit: unit)
                        onUpdate { $0.weight = kg }
                    },
                    onFocus: { onFieldFocused(.weight) },
                    onReturn: { onNext(.weight) }
                )
                .frame(minWidth: 50, maxWidth: .infinity)
            }
            
            // Reps
            if exercise.kind == .weightReps || exercise.kind == .bodyweight || exercise.kind == .assisted {
                CompactNumberInput(
                    value: Double(set.reps ?? 0),
                    placeholder: "0",
                    isInteger: true,
                    isExternallyFocused: isFocused && activeFieldType == .reps,
                    onCommit: { val in
                        onUpdate { $0.reps = Int(val) }
                    },
                    onFocus: { onFieldFocused(.reps) },
                    onReturn: { onNext(.reps) }
                )
                .frame(minWidth: 44, maxWidth: .infinity)
            }
            
            // Distance
            if exercise.kind == .distanceDuration {
                CompactNumberInput(
                    value: set.distance ?? 0.0,
                    placeholder: "0.0",
                    isExternallyFocused: isFocused && activeFieldType == .distance,
                    onCommit: { val in
                        onUpdate { $0.distance = val }
                    },
                    onFocus: { onFieldFocused(.distance) },
                    onReturn: { onNext(.distance) }
                )
                .frame(minWidth: 50, maxWidth: .infinity)
            }
            
            // Duration
            if exercise.kind == .duration || exercise.kind == .distanceDuration || exercise.kind == .weightDuration {
                CompactNumberInput(
                    value: Double(set.duration ?? 0),
                    placeholder: "sec",
                    isInteger: true,
                    isExternallyFocused: isFocused && activeFieldType == .duration,
                    onCommit: { val in
                        onUpdate { $0.duration = Int(val) }
                    },
                    onFocus: { onFieldFocused(.duration) },
                    onReturn: { onNext(.duration) }
                )
                .frame(minWidth: 50, maxWidth: .infinity)
            }
            
            // RPE field if enabled
            if rpeEnabled {
                CompactNumberInput(
                    value: set.rpe ?? 0.0,
                    placeholder: "—",
                    isInteger: false,
                    isExternallyFocused: isFocused && activeFieldType == .rpe,
                    onCommit: { val in
                        onUpdate { $0.rpe = val > 0 ? val : nil }
                    },
                    onFocus: { onFieldFocused(.rpe) },
                    onReturn: { onNext(.rpe) }
                )
                .frame(minWidth: 42, maxWidth: 50)
            }
            
            // Tick button (check box)
            Button(action: onToggleComplete) {
                ZStack {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(set.completed ? IronSignalTheme.signalGreen : Color.clear)
                        .overlay(
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(set.completed ? IronSignalTheme.signalGreen : IronSignalTheme.secondaryText(for: colorScheme).opacity(0.4), lineWidth: 1.5)
                        )
                        .frame(width: 26, height: 26)
                    
                    if set.completed {
                        Image(systemName: "checkmark")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(.black)
                    }
                }
            }
            .buttonStyle(.plain)
            .frame(width: 36)
        }
        .padding(.horizontal, 4)
        .background(
            set.completed
                ? IronSignalTheme.signalGreen.opacity(0.08)
                : (isFocused ? IronSignalTheme.secondaryText(for: colorScheme).opacity(0.06) : Color.clear)
        )
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

// MARK: - Compact Number Input

struct CompactNumberInput: View {
    let value: Double
    let placeholder: String
    var isInteger: Bool = false
    var isExternallyFocused: Bool = false
    let onCommit: (Double) -> Void
    var onFocus: () -> Void = {}
    var onReturn: () -> Void = {}
    
    @State private var text = ""
    @FocusState private var isFieldFocused: Bool
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        TextField(placeholder, text: Binding(
            get: {
                if isFieldFocused {
                    return text
                }
                if value == 0 && text.isEmpty {
                    return ""
                }
                return formattedString(value)
            },
            set: { newText in
                let filtered = newText.filter { "0123456789.,".contains($0) }.replacingOccurrences(of: ",", with: ".")
                text = filtered
                if let val = Double(filtered) {
                    onCommit(val)
                }
            }
        ))
        .keyboardType(isInteger ? .numberPad : .decimalPad)
        .focused($isFieldFocused)
        .multilineTextAlignment(.center)
        .font(.system(size: 14, weight: .semibold, design: .monospaced))
        .padding(.vertical, 6)
        .padding(.horizontal, 4)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(IronSignalTheme.inputSurface(for: colorScheme))
        )
        .toolbar {
            if isFieldFocused {
                ToolbarItemGroup(placement: .keyboard) {
                    Button(action: onReturn) {
                        HStack(spacing: 4) {
                            Text("Next")
                            Image(systemName: "chevron.right")
                        }
                    }
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(IronSignalTheme.coolCyan)

                    Spacer()

                    Button("Done") {
                        isFieldFocused = false
                    }
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(IronSignalTheme.signalOrange)
                }
            }
        }
        .onChange(of: isExternallyFocused) { _, shouldFocus in
            if shouldFocus && !isFieldFocused {
                isFieldFocused = true
            } else if !shouldFocus && isFieldFocused {
                isFieldFocused = false
            }
        }
        .onChange(of: isFieldFocused) { _, focused in
            if focused {
                text = value == 0 ? "" : formattedString(value)
                onFocus()
            } else {
                if let val = Double(text) {
                    onCommit(val)
                } else if text.isEmpty {
                    onCommit(0)
                }
            }
        }
        .onSubmit {
            onReturn()
        }
    }
    
    private func formattedString(_ val: Double) -> String {
        if isInteger || val.rounded() == val {
            return "\(Int(val))"
        } else {
            return String(format: "%.1f", val)
        }
    }
}

// MARK: - Row Control Strip (36 pt tall)

struct RowControlStrip: View {
    let unit: WeightUnit
    let currentWeightKg: Double?
    let currentRpe: Double?
    let showRpeBar: Bool
    let onChipTapped: (Double, Bool) -> Void // (delta, isSubtract)
    let onToggleUnit: () -> Void
    let onSelectRpe: (Double?) -> Void
    
    @Environment(\.colorScheme) private var colorScheme
    let rpeValues: [Double] = [1.0, 1.5, 2.0, 2.5, 3.0, 3.5, 4.0, 4.5, 5.0, 5.5, 6.0, 6.5, 7.0, 7.5, 8.0, 8.5, 9.0, 9.5, 10.0]

    var chips: (first: Double, second: Double) {
        WorkoutLogic.chipValues(for: unit)
    }

    var body: some View {
        HStack(spacing: 8) {
            // Chip 1: +2.5 (or +5 for lb)
            ChipButton(
                value: chips.first,
                onTap: { onChipTapped(chips.first, false) },
                onLongPress: { onChipTapped(chips.first, true) }
            )
            
            // Chip 2: +5 (or +10 for lb)
            ChipButton(
                value: chips.second,
                onTap: { onChipTapped(chips.second, false) },
                onLongPress: { onChipTapped(chips.second, true) }
            )
            
            // Unit toggle: kg / lb
            Button(action: onToggleUnit) {
                Text(unit.rawValue.uppercased())
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.primary)
                    .padding(.horizontal, 8)
                    .frame(height: 28)
                    .background(IronSignalTheme.pillSurface(for: colorScheme))
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            
            // Horizontal RPE bar (opens on 6-10, scrolls to 1-5.5)
            if showRpeBar {
                Divider()
                    .frame(height: 18)
                
                ScrollViewReader { proxy in
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 5) {
                            ForEach(rpeValues, id: \.self) { rpe in
                                let isSelected = currentRpe == rpe
                                Button {
                                    if isSelected {
                                        onSelectRpe(nil)
                                    } else {
                                        onSelectRpe(rpe)
                                    }
                                } label: {
                                    Text(rpe.rounded() == rpe ? "\(Int(rpe))" : String(format: "%.1f", rpe))
                                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                                        .padding(.horizontal, 6)
                                        .frame(height: 26)
                                        .background(isSelected ? IronSignalTheme.signalOrange : IronSignalTheme.pillSurface(for: colorScheme))
                                        .foregroundStyle(isSelected ? .white : .primary)
                                        .clipShape(RoundedRectangle(cornerRadius: 5))
                                }
                                .buttonStyle(.plain)
                                .id(rpe)
                            }
                        }
                        .padding(.horizontal, 2)
                    }
                    .onAppear {
                        // Center on 7.0 (between 6 and 10)
                        proxy.scrollTo(7.0, anchor: .center)
                    }
                }
            }
            
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 8)
        .frame(height: 36)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(IronSignalTheme.subtleSurface(for: colorScheme))
        )
    }
}

// MARK: - Chip Button (+ / Long press to subtract)

struct ChipButton: View {
    let value: Double
    let onTap: () -> Void
    let onLongPress: () -> Void
    
    @Environment(\.colorScheme) private var colorScheme
    @State private var isDetectingLongPress = false

    var labelText: String {
        value.rounded() == value ? "+\(Int(value))" : String(format: "+%.1f", value)
    }

    var body: some View {
        Button(action: onTap) {
            Text(labelText)
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundStyle(IronSignalTheme.signalOrange)
                .padding(.horizontal, 9)
                .frame(height: 28)
                .background(IronSignalTheme.signalOrange.opacity(0.12))
                .clipShape(Capsule())
        }
        .simultaneousGesture(
            LongPressGesture(minimumDuration: 0.45)
                .onEnded { _ in
                    onLongPress()
                }
        )
        .buttonStyle(.plain)
    }
}

// MARK: - Pinned Rest Timer Bar (List View bottom)

struct PinnedRestTimerBar: View {
    let store: WorkoutStore
    @Environment(\.colorScheme) private var colorScheme

    var secondsLeft: Int {
        store.restSecondsLeft
    }

    var body: some View {
        HStack(spacing: 12) {
            // Cool Cyan countdown
            HStack(spacing: 6) {
                Image(systemName: "hourglass")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(IronSignalTheme.coolCyan)
                
                Text(String(format: "%d:%02d", secondsLeft / 60, secondsLeft % 60))
                    .font(.system(size: 20, weight: .heavy, design: .monospaced))
                    .foregroundStyle(IronSignalTheme.coolCyan)
                
                if store.restIsPaused {
                    Text("PAUSED")
                        .font(.system(size: 10, weight: .heavy))
                        .foregroundStyle(IronSignalTheme.secondaryText(for: colorScheme))
                }
            }
            
            Spacer()
            
            // +30s button
            Button {
                store.addRestSeconds(seconds: 30)
            } label: {
                Text("+30s")
                    .font(.system(size: 13, weight: .heavy))
                    .padding(.horizontal, 10)
                    .frame(height: 34)
                    .background(IronSignalTheme.pillSurface(for: colorScheme))
                    .foregroundStyle(.primary)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            
            // Pause / Resume
            Button {
                store.togglePauseResumeRest()
            } label: {
                Image(systemName: store.restIsPaused ? "play.fill" : "pause.fill")
                    .font(.system(size: 12, weight: .bold))
                    .frame(width: 34, height: 34)
                    .background(IronSignalTheme.pillSurface(for: colorScheme))
                    .foregroundStyle(.primary)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            
            // Skip button
            Button {
                store.skipRestTimer()
            } label: {
                Text("Skip")
                    .font(.system(size: 13, weight: .heavy))
                    .padding(.horizontal, 12)
                    .frame(height: 34)
                    .background(IronSignalTheme.coolCyan.opacity(0.18))
                    .foregroundStyle(IronSignalTheme.coolCyan)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .frame(height: 52)
        .background(IronSignalTheme.cardSurface(for: colorScheme))
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundStyle(IronSignalTheme.coolCyan.opacity(0.4)),
            alignment: .top
        )
        .shadow(color: Color.black.opacity(0.15), radius: 6, y: -2)
    }
}

// MARK: - Swap Exercise Sheet

struct SwapExerciseSheet: View {
    let store: WorkoutStore
    let targetWorkoutExerciseID: UUID
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""

    var availableExercises: [Exercise] {
        store.exercises.filter { ex in
            !ex.archived && (searchText.isEmpty || ex.name.localizedCaseInsensitiveContains(searchText))
        }
    }

    var body: some View {
        NavigationStack {
            List(availableExercises) { ex in
                Button {
                    store.swapExercise(workoutExerciseID: targetWorkoutExerciseID, newExercise: ex)
                    dismiss()
                } label: {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(ex.name)
                            .font(.headline)
                            .foregroundStyle(.primary)
                        let lastHit = store.lastTrainedDescription(for: ex.muscleGroup)
                        Text("\(ex.muscleGroup): \(lastHit) • \(ex.equipment)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }
            }
            .searchable(text: $searchText, prompt: "Search exercise to swap")
            .navigationTitle("Swap Exercise")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
// MARK: - Previews

private struct ExerciseCardPreviewWrapper: View {
    let isExpanded: Bool
    var completedSets: Int = 2
    var isLinked: Bool = false

    var body: some View {
        let store = PreviewStoreHelper.makeSampleStore(active: true)
        let baseWorkoutExercise = store.activeWorkout!.exercises[0]
        let exercise = store.exercise(for: baseWorkoutExercise.exerciseID)!

        var workoutExercise = baseWorkoutExercise
        workoutExercise.sets = baseWorkoutExercise.sets.enumerated().map { index, set in
            var s = set
            s.completed = index < completedSets
            return s
        }
        if isLinked {
            workoutExercise.supersetGroupID = UUID()
        }

        return ScrollView {
            ExerciseCardView(
                workoutExercise: workoutExercise,
                exercise: exercise,
                store: store,
                isConnectedToNextSuperset: isLinked,
                isExpanded: isExpanded
            )
            .padding(16)
        }
        .background(IronSignalTheme.darkBackground)
        .preferredColorScheme(.dark)
    }
}

#Preview("Exercise Card - Expanded") {
    ExerciseCardPreviewWrapper(isExpanded: true, completedSets: 2)
}

#Preview("Exercise Card - Collapsed") {
    ExerciseCardPreviewWrapper(isExpanded: false, completedSets: 3)
}

#Preview("Exercise Card - Linked Superset") {
    ExerciseCardPreviewWrapper(isExpanded: true, completedSets: 1, isLinked: true)
}

#Preview("Exercise Card - Unlinked") {
    ExerciseCardPreviewWrapper(isExpanded: true, completedSets: 2, isLinked: false)
}
