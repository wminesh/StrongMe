import SwiftUI
import Observation

@MainActor
@Observable
final class WorkoutStore {
    var exercises: [Exercise]
    var workouts: [Workout]
    var templates: [WorkoutTemplate] = []
    var activeWorkout: Workout?
    var viewMode: ActiveWorkoutViewMode = .list
    var isMinimized: Bool = false
    var themeMode: AppThemeMode = .dark
    var weightUnit: WeightUnit = .kilograms
    var rpeEnabled: Bool = false
    var defaultRestSeconds: Int = 90
    var restEndsAt: Date?
    var restIsPaused: Bool = false
    var restSecondsRemaining: Int = 0
    var now: Date = .now
    var lastDeletedExercise: WorkoutExercise?
    var deckCurrentIndex: Int = 0
    var showSavedSummary: Workout? = nil
    var deletedExerciseIDs: Set<String> = []

    private let storageKey = "StrongMe.WorkoutStore.v2"

    init() {
        let defaults = UserDefaults.standard
        if let data = defaults.data(forKey: storageKey),
           let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data) {
            workouts = snapshot.workouts
            activeWorkout = snapshot.activeWorkout
            weightUnit = snapshot.weightUnit
            rpeEnabled = snapshot.rpeEnabled
            defaultRestSeconds = snapshot.defaultRestSeconds
            restEndsAt = snapshot.restEndsAt
            themeMode = snapshot.themeMode
            viewMode = snapshot.viewMode ?? .list
            deckCurrentIndex = snapshot.deckCurrentIndex ?? 0
            let deletedIDs = snapshot.deletedExerciseIDs ?? []
            deletedExerciseIDs = deletedIDs
            
            // Merge built-in exercises with any user saved custom or modified exercises
            var merged = Self.defaultExercises.filter { !deletedIDs.contains($0.id) && !deletedIDs.contains($0.name.lowercased()) }
            let builtInNames = Set(merged.map { $0.name.lowercased() })
            let builtInIDs = Set(merged.map(\.id))
            for savedEx in snapshot.exercises {
                if deletedIDs.contains(savedEx.id) || deletedIDs.contains(savedEx.name.lowercased()) {
                    continue
                }
                if savedEx.isCustom && !builtInIDs.contains(savedEx.id) && !builtInNames.contains(savedEx.name.lowercased()) {
                    merged.append(savedEx)
                } else if let idx = merged.firstIndex(where: { $0.id == savedEx.id || $0.name.lowercased() == savedEx.name.lowercased() }) {
                    // Retain user's archived status
                    if savedEx.archived {
                        merged[idx].archived = true
                    }
                }
            }
            exercises = merged
            
            if let savedTemplates = snapshot.templates {
                templates = Self.mergeDefaultTemplates(existing: savedTemplates, for: merged)
            } else {
                templates = Self.defaultTemplates(for: merged)
            }
        } else {
            exercises = Self.defaultExercises
            workouts = []
            activeWorkout = nil
            themeMode = .dark
            viewMode = .list
            templates = Self.defaultTemplates(for: exercises)
        }
        syncOnlineDatabase()
    }

    private var saveTask: Task<Void, Never>?

    func save(debounced: Bool = false) {
        if debounced {
            saveTask?.cancel()
            saveTask = Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(400))
                guard !Task.isCancelled else { return }
                performSave()
            }
        } else {
            saveTask?.cancel()
            performSave()
        }
    }

    private func performSave() {
        let snapshot = Snapshot(
            exercises: exercises,
            workouts: workouts,
            activeWorkout: activeWorkout,
            weightUnit: weightUnit,
            rpeEnabled: rpeEnabled,
            defaultRestSeconds: defaultRestSeconds,
            restEndsAt: restEndsAt,
            themeMode: themeMode,
            viewMode: viewMode,
            deckCurrentIndex: deckCurrentIndex,
            templates: templates,
            deletedExerciseIDs: deletedExerciseIDs
        )
        if let data = try? JSONEncoder().encode(snapshot) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    // MARK: - Workout Lifecycle

    func startWorkout(copy workout: Workout? = nil) {
        if let workout {
            var copy = Workout(name: workout.name.isEmpty ? "Workout" : workout.name)
            copy.exercises = workout.exercises.enumerated().map { index, item in
                let exKind = exercise(for: item.exerciseID)?.kind ?? .weightReps
                var ex = WorkoutExercise(
                    exerciseID: item.exerciseID,
                    position: index,
                    supersetGroup: item.supersetGroup,
                    plannedSets: max(1, item.sets.count),
                    sets: [],
                    cardUnit: item.cardUnit
                )
                ex.sets = item.sets.enumerated().map { sIndex, s in
                    var next = s
                    next.position = sIndex
                    next.completed = false
                    next.isUserEdited = false
                    return next
                }
                if ex.sets.isEmpty {
                    ex.sets = [LoggedSet(position: 0, kind: exKind)]
                }
                return ex
            }
            activeWorkout = copy
        } else {
            // Start blank workout
            activeWorkout = Workout(name: "Workout")
        }
        
        isMinimized = false
        viewMode = .list
        deckCurrentIndex = 0
        restEndsAt = nil
        restIsPaused = false
        showSavedSummary = nil
        save()
    }

    func startWorkout(from template: WorkoutTemplate) {
        var copy = Workout(name: template.name.isEmpty ? "Workout" : template.name)
        copy.exercises = template.exercises.enumerated().map { index, item in
            let ex = exercise(for: item.exerciseID)
            let exKind = ex?.kind ?? .weightReps
            let lastPerf = lastPerformance(for: item.exerciseID)
            
            let targetCount = max(1, item.plannedSets, item.sets.count)
            var exInstance = WorkoutExercise(
                exerciseID: item.exerciseID,
                position: index,
                supersetGroup: item.supersetGroup,
                plannedSets: targetCount,
                sets: [],
                cardUnit: item.cardUnit
            )
            
            for sIndex in 0..<targetCount {
                var s = sIndex < item.sets.count ? item.sets[sIndex] : LoggedSet(position: sIndex, kind: exKind)
                s.position = sIndex
                s.completed = false
                s.isUserEdited = false
                
                // Pre-fill with user's latest logged performance for this exercise if available
                if let lastPerf {
                    s.weight = lastPerf.weight
                    s.reps = lastPerf.reps
                    s.distance = lastPerf.distance
                    s.duration = lastPerf.duration
                    s.rpe = lastPerf.rpe
                }
                exInstance.sets.append(s)
            }
            return exInstance
        }
        
        // Update template's lastUsedAt
        if let idx = templates.firstIndex(where: { $0.id == template.id }) {
            templates[idx].lastUsedAt = .now
        }
        
        activeWorkout = copy
        isMinimized = false
        viewMode = .deck
        deckCurrentIndex = 0
        restEndsAt = nil
        restIsPaused = false
        showSavedSummary = nil
        save()
    }

    func resumeWorkout() {
        withAnimation(.easeInOut(duration: 0.25)) {
            isMinimized = false
        }
    }

    func minimizeWorkout() {
        withAnimation(.easeInOut(duration: 0.25)) {
            isMinimized = true
        }
    }

    func addExercises(_ selected: [Exercise]) {
        guard var workout = activeWorkout else { return }
        for ex in selected where !workout.exercises.contains(where: { $0.exerciseID == ex.id }) {
            let position = workout.exercises.count
            var newExercise = WorkoutExercise(exerciseID: ex.id, position: position, plannedSets: 3)
            
            // Starting state: 3 planned sets by default, 1st set ready
            // Pre-fill with last performance if available
            let lastPerf = lastPerformance(for: ex.id)
            for sIdx in 0..<3 {
                var newSet = LoggedSet(position: sIdx, kind: ex.kind)
                if let lastPerf {
                    newSet.weight = lastPerf.weight
                    newSet.reps = lastPerf.reps
                    newSet.distance = lastPerf.distance
                    newSet.duration = lastPerf.duration
                    newSet.rpe = lastPerf.rpe
                }
                newSet.isUserEdited = false
                newExercise.sets.append(newSet)
            }
            workout.exercises.append(newExercise)
        }
        self.activeWorkout = workout
        save()
    }

    func swapExercise(workoutExerciseID: UUID, newExercise: Exercise) {
        guard var workout = activeWorkout,
              let index = workout.exercises.firstIndex(where: { $0.id == workoutExerciseID }) else { return }
        workout.exercises[index].exerciseID = newExercise.id
        // Reset sets with new kind if needed
        for sIdx in workout.exercises[index].sets.indices {
            let oldSet = workout.exercises[index].sets[sIdx]
            var newSet = LoggedSet(position: sIdx, kind: newExercise.kind)
            newSet.completed = oldSet.completed
            workout.exercises[index].sets[sIdx] = newSet
        }
        activeWorkout = workout
        save()
    }

    func toggleSuperset(workoutExerciseID: UUID) {
        guard var workout = activeWorkout,
              let index = workout.exercises.firstIndex(where: { $0.id == workoutExerciseID }) else { return }
        
        if workout.exercises[index].supersetGroupID != nil {
            workout.exercises[index].supersetGroupID = nil
            // If only 1 exercise remains in that group, dissolve the group for it as well
            cleanupOrphanedSupersets(&workout)
        } else {
            // Join with next exercise if available, or previous
            if index + 1 < workout.exercises.count {
                let group = workout.exercises[index + 1].supersetGroupID ?? UUID()
                workout.exercises[index].supersetGroupID = group
                workout.exercises[index + 1].supersetGroupID = group
            } else if index > 0 {
                let group = workout.exercises[index - 1].supersetGroupID ?? UUID()
                workout.exercises[index].supersetGroupID = group
                workout.exercises[index - 1].supersetGroupID = group
            } else {
                workout.exercises[index].supersetGroupID = UUID()
            }
        }
        activeWorkout = workout
        save()
    }

    /// Links or unlinks two adjacent exercises at upperIndex (i) and lowerIndex (i + 1).
    func toggleLinkBetween(upperIndex: Int, lowerIndex: Int) {
        guard var workout = activeWorkout,
              upperIndex >= 0, lowerIndex < workout.exercises.count,
              lowerIndex == upperIndex + 1 else { return }

        let upperGroup = workout.exercises[upperIndex].supersetGroupID
        let lowerGroup = workout.exercises[lowerIndex].supersetGroupID

        if let upperGroup, let lowerGroup, upperGroup == lowerGroup {
            // They are currently linked in the same superset -> UNLINK them
            workout.exercises[upperIndex].supersetGroupID = nil
            workout.exercises[lowerIndex].supersetGroupID = nil
            cleanupOrphanedSupersets(&workout)
        } else {
            // They are NOT linked to each other -> LINK them
            let groupToUse = upperGroup ?? lowerGroup ?? UUID()
            workout.exercises[upperIndex].supersetGroupID = groupToUse
            workout.exercises[lowerIndex].supersetGroupID = groupToUse
        }

        activeWorkout = workout
        save()
    }

    /// Ensures that any superset group with fewer than 2 exercises is dissolved to nil
    private func cleanupOrphanedSupersets(_ workout: inout Workout) {
        var counts: [UUID: Int] = [:]
        for ex in workout.exercises {
            if let gid = ex.supersetGroupID {
                counts[gid, default: 0] += 1
            }
        }
        for i in workout.exercises.indices {
            if let gid = workout.exercises[i].supersetGroupID, (counts[gid] ?? 0) < 2 {
                workout.exercises[i].supersetGroupID = nil
            }
        }
    }

    func setPlannedSets(workoutExerciseID: UUID, count: Int) {
        guard var workout = activeWorkout,
              let index = workout.exercises.firstIndex(where: { $0.id == workoutExerciseID }),
              let ex = exercise(for: workout.exercises[index].exerciseID) else { return }
        let targetCount = max(1, count)
        workout.exercises[index].plannedSets = targetCount
        
        // Adjust sets array to match target count using model-layer addSet
        while workout.exercises[index].sets.count < targetCount {
            workout.exercises[index].addSet(kind: ex.kind)
        }
        while workout.exercises[index].sets.count > targetCount {
            if let last = workout.exercises[index].sets.last, last.completed {
                break // Don't delete already completed sets
            }
            workout.exercises[index].sets.removeLast()
        }
        activeWorkout = workout
        save()
    }

    func addSet(to workoutExerciseID: UUID) {
        guard var workout = activeWorkout,
              let exerciseIndex = workout.exercises.firstIndex(where: { $0.id == workoutExerciseID }),
              let exercise = exercise(for: workout.exercises[exerciseIndex].exerciseID) else { return }
        
        workout.exercises[exerciseIndex].addSet(kind: exercise.kind)
        activeWorkout = workout
        save()
    }

    func removeSet(exerciseID: UUID, setID: UUID) {
        guard var workout = activeWorkout,
              let exerciseIndex = workout.exercises.firstIndex(where: { $0.id == exerciseID }) else { return }
        workout.exercises[exerciseIndex].removeSet(id: setID)
        activeWorkout = workout
        save()
    }

    func toggleSet(exerciseID: UUID, setID: UUID) {
        guard var workout = activeWorkout,
              let exerciseIndex = workout.exercises.firstIndex(where: { $0.id == exerciseID }),
              let setIndex = workout.exercises[exerciseIndex].sets.firstIndex(where: { $0.id == setID }) else { return }
        
        workout.exercises[exerciseIndex].sets[setIndex].completed.toggle()
        let isNowCompleted = workout.exercises[exerciseIndex].sets[setIndex].completed
        
        if isNowCompleted {
            startRestTimer(seconds: defaultRestSeconds)
        }
        activeWorkout = workout
        save()
    }

    func updateSet(exerciseID: UUID, setID: UUID, update: (inout LoggedSet) -> Void) {
        guard var workout = activeWorkout,
              let exerciseIndex = workout.exercises.firstIndex(where: { $0.id == exerciseID }) else { return }
        workout.exercises[exerciseIndex].updateSet(id: setID, mutate: update)
        activeWorkout = workout
        save(debounced: true)
    }

    func removeExercise(_ workoutExerciseID: UUID) {
        guard var workout = activeWorkout else { return }
        lastDeletedExercise = workout.exercises.first { $0.id == workoutExerciseID }
        workout.exercises.removeAll { $0.id == workoutExerciseID }
        cleanupOrphanedSupersets(&workout)
        for index in workout.exercises.indices {
            workout.exercises[index].position = index
            workout.exercises[index].orderIndex = index
        }
        activeWorkout = workout
        save()
    }

    func undoRemoveExercise() {
        guard var workout = activeWorkout, var deleted = lastDeletedExercise else { return }
        deleted.position = workout.exercises.count
        deleted.orderIndex = workout.exercises.count
        workout.exercises.append(deleted)
        activeWorkout = workout
        lastDeletedExercise = nil
        save()
    }

    func moveExercise(from source: IndexSet, to destination: Int) {
        guard var workout = activeWorkout else { return }
        workout.exercises.move(fromOffsets: source, toOffset: destination)
        for index in workout.exercises.indices {
            workout.exercises[index].position = index
            workout.exercises[index].orderIndex = index
        }
        activeWorkout = workout
        save()
    }

    /// Atomically moves all exercises in a superset group to a new destination offset
    func moveSupersetGroup(groupID: UUID, to destinationIndex: Int) {
        guard var workout = activeWorkout else { return }
        let groupIndices = workout.exercises.enumerated()
            .filter { $0.element.supersetGroupID == groupID }
            .map(\.offset)
        guard !groupIndices.isEmpty else { return }

        let indexSet = IndexSet(groupIndices)
        workout.exercises.move(fromOffsets: indexSet, toOffset: min(destinationIndex, workout.exercises.count))
        for index in workout.exercises.indices {
            workout.exercises[index].position = index
            workout.exercises[index].orderIndex = index
        }
        activeWorkout = workout
        save()
    }

    func moveExerciseCard(exerciseID: UUID, direction: Int) {
        guard var workout = activeWorkout,
              let idx = workout.exercises.firstIndex(where: { $0.id == exerciseID }) else { return }
        let target = idx + direction
        guard target >= 0 && target < workout.exercises.count else { return }
        workout.exercises.swapAt(idx, target)
        for index in workout.exercises.indices {
            workout.exercises[index].position = index
            workout.exercises[index].orderIndex = index
        }
        activeWorkout = workout
        save()
    }

    func finishActiveWorkout() {
        guard var workout = activeWorkout else { return }
        workout.exercises = workout.exercises.compactMap { item in
            var item = item
            item.sets = item.sets.filter(\.completed)
            return item.sets.isEmpty ? nil : item
        }
        guard !workout.exercises.isEmpty else { return }
        workout.endedAt = .now
        workouts.insert(workout, at: 0)
        showSavedSummary = workout
        activeWorkout = nil
        restEndsAt = nil
        restIsPaused = false
        save()
    }

    func discardActiveWorkout() {
        activeWorkout = nil
        restEndsAt = nil
        restIsPaused = false
        showSavedSummary = nil
        save()
    }

    // MARK: - Rest Timer Controls

    func startRestTimer(seconds: Int) {
        restSecondsRemaining = seconds
        restIsPaused = false
        restEndsAt = Date().addingTimeInterval(TimeInterval(seconds))
    }

    func addRestSeconds(seconds: Int = 30) {
        if restEndsAt == nil {
            startRestTimer(seconds: seconds)
        } else {
            let left = restSecondsLeft
            let newTotal = left + seconds
            restEndsAt = Date().addingTimeInterval(TimeInterval(newTotal))
            restSecondsRemaining = newTotal
        }
    }

    func skipRestTimer() {
        restEndsAt = nil
        restIsPaused = false
        restSecondsRemaining = 0
    }

    func togglePauseResumeRest() {
        if restIsPaused {
            // Resume
            restEndsAt = Date().addingTimeInterval(TimeInterval(restSecondsRemaining))
            restIsPaused = false
        } else {
            // Pause
            restSecondsRemaining = restSecondsLeft
            restEndsAt = nil
            restIsPaused = true
        }
    }

    var restSecondsLeft: Int {
        if restIsPaused {
            return restSecondsRemaining
        }
        guard let restEndsAt else { return 0 }
        return max(0, Int(restEndsAt.timeIntervalSince(now)))
    }

    var restText: String? {
        let left = restSecondsLeft
        guard left > 0 else { return nil }
        return String(format: "%d:%02d", left / 60, left % 60)
    }

    // MARK: - Reference & Past Performance

    func exercise(for id: String) -> Exercise? {
        exercises.first { $0.id == id }
    }

    func exercise(for id: UUID) -> Exercise? {
        exercises.first { $0.id == id.uuidString }
    }

    func lastPerformance(for exerciseID: String) -> LoggedSet? {
        for workout in workouts {
            if let sets = workout.exercises.first(where: { $0.exerciseID == exerciseID })?.sets {
                if let completed = sets.last(where: \.completed) {
                    return completed
                }
            }
        }
        return nil
    }

    func lastPerformance(for exerciseUUID: UUID) -> LoggedSet? {
        lastPerformance(for: exerciseUUID.uuidString)
    }

    func todaysPreviousSet(workoutExerciseID: UUID, currentSetIndex: Int) -> LoggedSet? {
        guard let workout = activeWorkout,
              let ex = workout.exercises.first(where: { $0.id == workoutExerciseID }) else { return nil }
        if currentSetIndex > 0 && currentSetIndex - 1 < ex.sets.count {
            return ex.sets[currentSetIndex - 1]
        }
        return nil
    }

    func prefillLastTime(for workoutExerciseID: UUID) {
        guard var workout = activeWorkout,
              let index = workout.exercises.firstIndex(where: { $0.id == workoutExerciseID }),
              let prior = lastPerformance(for: workout.exercises[index].exerciseID) else { return }
        
        // Fill all sets in the card with last performance
        for sIdx in workout.exercises[index].sets.indices {
            workout.exercises[index].sets[sIdx].weight = prior.weight
            workout.exercises[index].sets[sIdx].reps = prior.reps
            workout.exercises[index].sets[sIdx].distance = prior.distance
            workout.exercises[index].sets[sIdx].duration = prior.duration
            workout.exercises[index].sets[sIdx].rpe = prior.rpe
            workout.exercises[index].sets[sIdx].isUserEdited = false
        }
        activeWorkout = workout
        save()
    }

    func applyReferenceSet(to workoutExerciseID: UUID, setID: UUID, from source: LoggedSet) {
        updateSet(exerciseID: workoutExerciseID, setID: setID) { target in
            target.weight = source.weight
            target.reps = source.reps
            target.distance = source.distance
            target.duration = source.duration
            target.rpe = source.rpe
        }
    }

    func elapsedText(from start: Date) -> String {
        let seconds = max(0, Int(now.timeIntervalSince(start)))
        return String(format: "%d:%02d", seconds / 60, seconds % 60)
    }

    // MARK: - Suggested Workout & Muscle Tracking

    func lastTrainedDate(for muscleGroup: String) -> Date? {
        WorkoutLogic.lastTrainedDate(for: muscleGroup, in: workouts, exercises: exercises)
    }

    func lastTrainedDescription(for muscleGroup: String) -> String {
        WorkoutLogic.lastTrainedText(for: muscleGroup, in: workouts, exercises: exercises, now: now)
    }

    func suggestedWorkout() -> SuggestedWorkout? {
        WorkoutLogic.generateSuggestedWorkout(
            workouts: workouts,
            templates: templates,
            exercises: exercises,
            now: now
        )
    }

    func startSuggestedWorkout(_ suggested: SuggestedWorkout) {
        startWorkout(copy: suggested.workoutToStart)
    }

    // MARK: - Custom Exercises & History

    func addCustomExercise(
        name: String,
        muscleGroup: String,
        equipment: String,
        kind: ExerciseKind,
        category: String? = nil,
        secondaryMuscles: [String] = [],
        instructions: [String] = []
    ) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }
        let newEx = Exercise(
            id: UUID().uuidString,
            name: trimmedName,
            aliases: [],
            muscleGroup: muscleGroup,
            secondaryMuscles: secondaryMuscles,
            equipment: equipment,
            category: category ?? equipment,
            kind: kind,
            instructions: instructions,
            isCustom: true
        )
        exercises.append(newEx)
        save()
    }

    func updateCustomExercise(_ exercise: Exercise) {
        guard let index = exercises.firstIndex(where: { $0.id == exercise.id }) else { return }
        exercises[index] = exercise
        save()
    }

    func duplicateAsCustomExercise(_ original: Exercise) -> Exercise {
        let duplicate = Exercise(
            id: UUID().uuidString,
            name: "\(original.name) (Custom)",
            aliases: original.aliases,
            muscleGroup: original.muscleGroup,
            secondaryMuscles: original.secondaryMuscles,
            equipment: original.equipment,
            category: original.category,
            kind: original.kind,
            instructions: original.instructions,
            isCustom: true,
            archived: false
        )
        exercises.append(duplicate)
        save()
        return duplicate
    }

    func archiveExercise(_ id: String) {
        guard let index = exercises.firstIndex(where: { $0.id == id }) else { return }
        exercises[index].archived = true
        save()
    }

    func archiveExercise(_ id: UUID) {
        archiveExercise(id.uuidString)
    }

    func restoreExercise(_ id: String) {
        guard let index = exercises.firstIndex(where: { $0.id == id }) else { return }
        exercises[index].archived = false
        save()
    }

    func permanentlyDeleteExercise(_ id: String) {
        if let ex = exercise(for: id) {
            deletedExerciseIDs.insert(ex.id)
            deletedExerciseIDs.insert(ex.name.lowercased())
        } else {
            deletedExerciseIDs.insert(id)
        }
        exercises.removeAll { $0.id == id || $0.name.lowercased() == id.lowercased() }
        if var currentActive = activeWorkout {
            currentActive.exercises.removeAll { $0.exerciseID == id }
            activeWorkout = currentActive
        }
        save()
    }

    func restoreAllDefaultExercises() {
        deletedExerciseIDs.removeAll()
        exercises = Self.defaultExercises
        save()
    }

    func updateSavedWorkout(_ workout: Workout) {
        guard let index = workouts.firstIndex(where: { $0.id == workout.id }) else { return }
        workouts[index] = workout
        save()
    }

    func deleteWorkout(id: UUID) {
        workouts.removeAll { $0.id == id }
        save()
    }

    func deleteWorkouts(at offsets: IndexSet) {
        workouts.remove(atOffsets: offsets)
        save()
    }

    func clearAllWorkouts() {
        workouts.removeAll()
        save()
    }

    // MARK: - Template Management

    func saveTemplate(_ template: WorkoutTemplate) {
        if let index = templates.firstIndex(where: { $0.id == template.id }) {
            templates[index] = template
        } else {
            templates.append(template)
        }
        save()
    }

    func deleteTemplate(id: UUID) {
        templates.removeAll { $0.id == id }
        save()
    }

    func restoreDefaultTemplates() {
        templates = Self.mergeDefaultTemplates(existing: templates, for: exercises, forceRestore: true)
        save()
    }

    func duplicateTemplate(id: UUID) -> WorkoutTemplate? {
        guard let original = templates.first(where: { $0.id == id }) else { return nil }
        let copy = WorkoutTemplate(
            id: UUID(),
            name: "\(original.name) (Copy)",
            notes: original.notes,
            exercises: original.exercises.map { ex in
                var newEx = ex
                newEx.sets = ex.sets.map { s in
                    var newSet = s
                    newSet.completed = false
                    return newSet
                }
                return newEx
            },
            createdAt: .now,
            lastUsedAt: nil
        )
        templates.append(copy)
        save()
        return copy
    }

    @discardableResult
    func createTemplate(from workout: Workout, name: String? = nil) -> WorkoutTemplate {
        let trimmedParamName = name?.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedWorkoutName = workout.name.trimmingCharacters(in: .whitespacesAndNewlines)
        let templateName: String
        if let trimmedParamName, !trimmedParamName.isEmpty {
            templateName = trimmedParamName
        } else if !trimmedWorkoutName.isEmpty {
            templateName = "\(trimmedWorkoutName) Routine"
        } else {
            templateName = "New Workout Routine"
        }

        let templateExercises = workout.exercises.enumerated().map { index, item in
            let validSets = item.sets.filter { $0.completed }
            let baseSets = validSets.isEmpty ? item.sets : validSets
            let cleanedSets = baseSets.enumerated().map { sIndex, s in
                var newSet = s
                newSet.position = sIndex
                newSet.completed = false
                return newSet
            }
            return WorkoutExercise(
                id: UUID(),
                exerciseID: item.exerciseID,
                position: index,
                supersetGroup: item.supersetGroup,
                plannedSets: max(1, item.plannedSets, cleanedSets.count),
                sets: cleanedSets,
                cardUnit: item.cardUnit
            )
        }

        let newTemplate = WorkoutTemplate(
            id: UUID(),
            name: templateName,
            notes: nil,
            exercises: templateExercises,
            createdAt: .now
        )
        saveTemplate(newTemplate)
        return newTemplate
    }

    func csvExport() -> String {
        let header = "workout_id,workout_name,started_at,ended_at,exercise,set,weight_kg,reps,distance_km,duration_seconds,rpe,completed"
        let rows = workouts.flatMap { workout in
            workout.exercises.flatMap { workoutExercise in
                workoutExercise.sets.map { set in
                    csvRow(workout: workout, workoutExercise: workoutExercise, set: set)
                }
            }
        }
        return ([header] + rows).joined(separator: "\n")
    }

    private func csvRow(workout: Workout, workoutExercise: WorkoutExercise, set: LoggedSet) -> String {
        let exerciseName = exercise(for: workoutExercise.exerciseID)?.name ?? "Archived exercise"
        let startedAt = workout.startedAt.ISO8601Format()
        let endedAt = workout.endedAt?.ISO8601Format() ?? ""
        let weight = set.weight.map { String($0) } ?? ""
        let reps = set.reps.map { String($0) } ?? ""
        let distance = set.distance.map { String($0) } ?? ""
        let duration = set.duration.map { String($0) } ?? ""
        let rpe = set.rpe.map { String($0) } ?? ""
        let completed = set.completed ? "true" : "false"
        let values: [String] = [
            workout.id.uuidString,
            csvValue(workout.name),
            startedAt,
            endedAt,
            csvValue(exerciseName),
            "\(set.position + 1)",
            weight,
            reps,
            distance,
            duration,
            rpe,
            completed
        ]
        return values.joined(separator: ",")
    }

    private func csvValue(_ value: String) -> String {
        "\"\(value.replacingOccurrences(of: "\"", with: "\"\""))\""
    }

    private struct Snapshot: Codable {
        var exercises: [Exercise]
        var workouts: [Workout]
        var activeWorkout: Workout?
        var weightUnit: WeightUnit
        var rpeEnabled: Bool
        var defaultRestSeconds: Int
        var restEndsAt: Date?
        var themeMode: AppThemeMode
        var viewMode: ActiveWorkoutViewMode?
        var deckCurrentIndex: Int?
        var templates: [WorkoutTemplate]? = nil
        var deletedExerciseIDs: Set<String>? = nil
    }

    private struct DefaultRoutineItem {
        let id: String
        let keywords: [String]
        let sets: Int
    }

    private struct DefaultRoutineSpec {
        let name: String
        let legacyNames: [String]
        let notes: String
        let items: [DefaultRoutineItem]
    }

    private static let defaultRoutineSpecs: [DefaultRoutineSpec] = [
        DefaultRoutineSpec(
            name: "Push Day - Chest, Shoulders & Triceps",
            legacyNames: ["Push Day - Chest & Triceps"],
            notes: "Heavy compound presses followed by shoulder and tricep isolation.",
            items: [
                DefaultRoutineItem(id: "bench-press-barbell", keywords: ["Bench Press (Barbell)", "Bench Press"], sets: 4),
                DefaultRoutineItem(id: "incline-bench-press-dumbbell", keywords: ["Incline Bench Press (Dumbbell)", "Incline Dumbbell"], sets: 3),
                DefaultRoutineItem(id: "overhead-press-barbell", keywords: ["Overhead Press (Barbell)", "Overhead Press"], sets: 3),
                DefaultRoutineItem(id: "pec-deck-machine", keywords: ["Pec Deck (Machine)", "Chest Fly"], sets: 3),
                DefaultRoutineItem(id: "lateral-raise-dumbbell", keywords: ["Lateral Raise (Dumbbell)", "Lateral Raise"], sets: 3),
                DefaultRoutineItem(id: "tricep-pushdown-cable", keywords: ["Tricep Pushdown (Cable)", "Tricep Pushdown"], sets: 3),
            ]
        ),
        DefaultRoutineSpec(
            name: "Pull Day - Back & Biceps",
            legacyNames: ["Pull Day - Back & Biceps"],
            notes: "Vertical and horizontal pulls for width and thickness, finished with rear delts and arms.",
            items: [
                DefaultRoutineItem(id: "lat-pulldown-cable", keywords: ["Lat Pulldown (Cable)", "Lat Pulldown", "Pull-Up"], sets: 4),
                DefaultRoutineItem(id: "bent-over-row-barbell", keywords: ["Bent Over Row (Barbell)", "Barbell Row"], sets: 4),
                DefaultRoutineItem(id: "seated-cable-row", keywords: ["Seated Cable Row", "Cable Row"], sets: 3),
                DefaultRoutineItem(id: "face-pull-cable", keywords: ["Face Pull (Cable)", "Face Pull"], sets: 3),
                DefaultRoutineItem(id: "bicep-curl-dumbbell", keywords: ["Bicep Curl (Dumbbell)", "Dumbbell Curl"], sets: 3),
                DefaultRoutineItem(id: "hammer-curl-dumbbell", keywords: ["Hammer Curl (Dumbbell)", "Hammer Curl"], sets: 3),
            ]
        ),
        DefaultRoutineSpec(
            name: "Leg Day - Quads, Posterior & Calves",
            legacyNames: ["Leg Day - Quad & Posterior"],
            notes: "Balanced lower-body strength across squats, hip hinges, and isolation.",
            items: [
                DefaultRoutineItem(id: "barbell-back-squat", keywords: ["Barbell Back Squat", "Back Squat", "Squat"], sets: 4),
                DefaultRoutineItem(id: "romanian-deadlift-barbell", keywords: ["Romanian Deadlift (Barbell)", "Romanian Deadlift"], sets: 4),
                DefaultRoutineItem(id: "leg-press-machine", keywords: ["Leg Press (Machine)", "Leg Press"], sets: 3),
                DefaultRoutineItem(id: "lying-leg-curl-machine", keywords: ["Lying Leg Curl (Machine)", "Leg Curl"], sets: 3),
                DefaultRoutineItem(id: "leg-extension-machine", keywords: ["Leg Extension (Machine)", "Leg Extension"], sets: 3),
                DefaultRoutineItem(id: "calf-raise-standing", keywords: ["Calf Raise (Standing)", "Calf Raise"], sets: 4),
            ]
        ),
        DefaultRoutineSpec(
            name: "Upper Body Strength",
            legacyNames: [],
            notes: "Push-pull pairing for chest, back, shoulders, and arms in one session.",
            items: [
                DefaultRoutineItem(id: "bench-press-barbell", keywords: ["Bench Press (Barbell)", "Bench Press"], sets: 4),
                DefaultRoutineItem(id: "bent-over-row-barbell", keywords: ["Bent Over Row (Barbell)", "Barbell Row"], sets: 4),
                DefaultRoutineItem(id: "shoulder-press-dumbbell", keywords: ["Shoulder Press (Dumbbell)", "Shoulder Press"], sets: 3),
                DefaultRoutineItem(id: "pull-up", keywords: ["Pull-Up", "Lat Pulldown (Cable)"], sets: 3),
                DefaultRoutineItem(id: "ez-bar-bicep-curl", keywords: ["EZ Bar Bicep Curl", "Bicep Curl (Barbell)"], sets: 3),
                DefaultRoutineItem(id: "overhead-tricep-extension-cable", keywords: ["Overhead Tricep Extension (Cable)", "Skull Crusher"], sets: 3),
            ]
        ),
        DefaultRoutineSpec(
            name: "Lower Body & Core",
            legacyNames: [],
            notes: "Posterior-chain focus with unilateral leg work and core stability.",
            items: [
                DefaultRoutineItem(id: "deadlift-barbell", keywords: ["Deadlift (Barbell)", "Deadlift"], sets: 3),
                DefaultRoutineItem(id: "bulgarian-split-squat-dumbbell", keywords: ["Bulgarian Split Squat (Dumbbell)", "Bulgarian Split Squat"], sets: 3),
                DefaultRoutineItem(id: "hip-thrust-barbell", keywords: ["Hip Thrust (Barbell)", "Hip Thrust"], sets: 3),
                DefaultRoutineItem(id: "leg-extension-machine", keywords: ["Leg Extension (Machine)", "Leg Extension"], sets: 3),
                DefaultRoutineItem(id: "calf-raise-seated", keywords: ["Calf Raise (Seated)", "Calf Raise"], sets: 3),
                DefaultRoutineItem(id: "hanging-leg-raise", keywords: ["Hanging Leg Raise", "Cable Crunch", "Plank"], sets: 3),
            ]
        ),
        DefaultRoutineSpec(
            name: "Full Body Essentials",
            legacyNames: ["Full Body Essentials"],
            notes: "Complete head-to-toe compound session ideal for 3-day-a-week training.",
            items: [
                DefaultRoutineItem(id: "barbell-back-squat", keywords: ["Barbell Back Squat", "Squat"], sets: 3),
                DefaultRoutineItem(id: "bench-press-dumbbell", keywords: ["Bench Press (Dumbbell)", "Bench Press"], sets: 3),
                DefaultRoutineItem(id: "lat-pulldown-cable", keywords: ["Lat Pulldown (Cable)", "Lat Pulldown"], sets: 3),
                DefaultRoutineItem(id: "romanian-deadlift-dumbbell", keywords: ["Romanian Deadlift (Dumbbell)", "Romanian Deadlift"], sets: 3),
                DefaultRoutineItem(id: "lateral-raise-dumbbell", keywords: ["Lateral Raise (Dumbbell)", "Lateral Raise"], sets: 3),
                DefaultRoutineItem(id: "cable-crunch", keywords: ["Cable Crunch", "Plank"], sets: 3),
            ]
        ),
        DefaultRoutineSpec(
            name: "Shoulders & Arms Hypertrophy",
            legacyNames: [],
            notes: "High-volume isolation work for delts, biceps, and triceps.",
            items: [
                DefaultRoutineItem(id: "arnold-press-dumbbell", keywords: ["Arnold Press (Dumbbell)", "Shoulder Press"], sets: 3),
                DefaultRoutineItem(id: "lateral-raise-cable", keywords: ["Lateral Raise (Cable)", "Lateral Raise"], sets: 3),
                DefaultRoutineItem(id: "rear-delt-fly-dumbbell", keywords: ["Rear Delt Fly (Dumbbell)", "Face Pull"], sets: 3),
                DefaultRoutineItem(id: "incline-bicep-curl-dumbbell", keywords: ["Incline Bicep Curl (Dumbbell)", "Bicep Curl"], sets: 3),
                DefaultRoutineItem(id: "skull-crusher-barbell", keywords: ["Skull Crusher (Barbell)", "Skull Crusher"], sets: 3),
                DefaultRoutineItem(id: "hammer-curl-cable", keywords: ["Hammer Curl (Cable)", "Hammer Curl"], sets: 3),
            ]
        ),
    ]

    static func defaultTemplates(for exercises: [Exercise]) -> [WorkoutTemplate] {
        let activeExercises = exercises.filter { !$0.archived }
        let byID = Dictionary(activeExercises.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })

        func pickExercise(for item: DefaultRoutineItem) -> Exercise? {
            if let exact = byID[item.id] {
                return exact
            }
            for kw in item.keywords {
                if let ex = activeExercises.first(where: { $0.name.localizedCaseInsensitiveContains(kw) }) {
                    return ex
                }
            }
            return nil
        }

        return defaultRoutineSpecs.compactMap { spec in
            let routineExercises: [WorkoutExercise] = spec.items.enumerated().compactMap { pos, item in
                guard let ex = pickExercise(for: item) else { return nil }
                let sets = (0..<item.sets).map { LoggedSet(position: $0, kind: ex.kind) }
                return WorkoutExercise(exerciseID: ex.id, position: pos, plannedSets: item.sets, sets: sets)
            }
            guard !routineExercises.isEmpty else { return nil }
            return WorkoutTemplate(name: spec.name, notes: spec.notes, exercises: routineExercises)
        }
    }

    static func mergeDefaultTemplates(
        existing: [WorkoutTemplate],
        for exercises: [Exercise],
        forceRestore: Bool = false
    ) -> [WorkoutTemplate] {
        let defaults = defaultTemplates(for: exercises)
        let defaultByName = Dictionary(defaults.map { ($0.name.lowercased(), $0) }, uniquingKeysWith: { first, _ in first })
        let legacyNames = Set(defaultRoutineSpecs.flatMap { $0.legacyNames }.map { $0.lowercased() })
        let newOnlyNames = Set(defaultRoutineSpecs.filter { $0.legacyNames.isEmpty }.map { $0.name.lowercased() })

        func matchingDefault(for templateName: String) -> WorkoutTemplate? {
            let lower = templateName.lowercased()
            if let direct = defaultByName[lower] { return direct }
            if let spec = defaultRoutineSpecs.first(where: { $0.legacyNames.contains(where: { $0.lowercased() == lower }) }) {
                return defaultByName[spec.name.lowercased()]
            }
            return nil
        }

        if forceRestore {
            let customTemplates = existing.filter { matchingDefault(for: $0.name) == nil }
            return defaults + customTemplates
        }

        let hasAnyNewDefault = existing.contains { newOnlyNames.contains($0.name.lowercased()) }
        let hasUntouchedLegacyDefault = existing.contains {
            legacyNames.contains($0.name.lowercased()) && $0.exercises.count <= 3 && $0.lastUsedAt == nil
        }

        if hasAnyNewDefault || !hasUntouchedLegacyDefault {
            return existing
        }

        var updated = existing.map { tpl -> WorkoutTemplate in
            if legacyNames.contains(tpl.name.lowercased()),
               tpl.exercises.count <= 3,
               tpl.lastUsedAt == nil,
               let replacement = matchingDefault(for: tpl.name) {
                return replacement
            }
            return tpl
        }

        let existingNames = Set(updated.map { $0.name.lowercased() })
        for def in defaults where !existingNames.contains(def.name.lowercased()) {
            updated.append(def)
        }

        return updated
    }

    static func loadBundledExercises() -> [Exercise] {
        if let cached = FreeExerciseDBService.loadCachedExercises(), !cached.isEmpty {
            return cached
        }
        if let url = Bundle.main.url(forResource: "exercises.v1", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let list = try? JSONDecoder().decode([Exercise].self, from: data),
           !list.isEmpty {
            return list
        }
        return ExerciseLibraryData.allExercises
    }

    static let defaultExercises: [Exercise] = loadBundledExercises()

    // MARK: - Online Repository Sync

    func syncOnlineDatabase() {
        Task { [weak self] in
            guard let downloaded = await FreeExerciseDBService.fetchAndCacheOnlineDB() else { return }
            await MainActor.run {
                self?.mergeDownloadedExercises(downloaded)
            }
        }
    }

    private func mergeDownloadedExercises(_ downloaded: [Exercise]) {
        var currentExercises = exercises
        let existingNames = Set(currentExercises.map { $0.name.lowercased() })
        let existingIDs = Set(currentExercises.map(\.id))
        
        var added = 0
        for ex in downloaded {
            if !existingNames.contains(ex.name.lowercased()) &&
               !existingIDs.contains(ex.id) &&
               !deletedExerciseIDs.contains(ex.id) &&
               !deletedExerciseIDs.contains(ex.name.lowercased()) {
                currentExercises.append(ex)
                added += 1
            }
        }
        if added > 0 {
            exercises = currentExercises
            save()
        }
    }
}
