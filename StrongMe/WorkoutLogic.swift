import Foundation

// MARK: - Pure Workout Logic (No UI code, purely unit-testable)

enum WorkoutLogic {
    
    // MARK: - Unit Conversion
    
    static func convertToDisplay(kg: Double?, unit: WeightUnit) -> Double? {
        guard let kg else { return nil }
        let converted = kg * unit.multiplier
        return (converted * 10).rounded() / 10
    }
    
    static func convertToKg(displayValue: Double?, unit: WeightUnit) -> Double? {
        guard let displayValue else { return nil }
        let inKg = displayValue / unit.multiplier
        return (inKg * 100).rounded() / 100
    }
    
    static func formatWeight(kg: Double?, unit: WeightUnit) -> String {
        guard let kg else { return "--" }
        let display = (kg * unit.multiplier)
        if display.rounded() == display {
            return "\(Int(display)) \(unit.rawValue)"
        } else {
            return String(format: "%.1f %@", display, unit.rawValue)
        }
    }
    
    static func defaultWeightStep(for unit: WeightUnit) -> Double {
        switch unit {
        case .kilograms:
            return 2.5
        case .pounds:
            return 5.0
        }
    }
    
    static func chipValues(for unit: WeightUnit) -> (first: Double, second: Double) {
        switch unit {
        case .kilograms:
            return (2.5, 5.0)
        case .pounds:
            return (5.0, 10.0)
        }
    }
    
    // MARK: - Stepper Rules
    
    static func stepWeight(currentKg: Double?, unit: WeightUnit, direction: Int, multiplier: Int = 1) -> Double {
        let step = defaultWeightStep(for: unit) * Double(max(1, multiplier))
        let currentDisplay = (currentKg ?? 0.0) * unit.multiplier
        let newDisplay = max(0.0, currentDisplay + Double(direction) * step)
        let newKg = newDisplay / unit.multiplier
        return (newKg * 100).rounded() / 100
    }
    
    static func stepReps(currentReps: Int?, direction: Int, multiplier: Int = 1) -> Int {
        let step = 1 * max(1, multiplier)
        let current = currentReps ?? 0
        return max(0, current + direction * step)
    }
    
    static func applyWeightChip(currentKg: Double?, chipValueInUnit: Double, isSubtract: Bool, unit: WeightUnit) -> Double {
        let currentDisplay = (currentKg ?? 0.0) * unit.multiplier
        let delta = isSubtract ? -chipValueInUnit : chipValueInUnit
        let newDisplay = max(0.0, currentDisplay + delta)
        let newKg = newDisplay / unit.multiplier
        return (newKg * 100).rounded() / 100
    }
    
    // MARK: - Progress Calculations
    
    struct WorkoutProgress {
        let completedSets: Int
        let totalSets: Int
        let completedExercises: Int
        let exercisesWithCompletedSets: Int
        let totalExercises: Int
        let fraction: Double
        let ratioText: String
        let exercisesRatioText: String
        let finishSheetTitle: String
    }
    
    static func calculateProgress(workout: Workout) -> WorkoutProgress {
        let allSets = workout.exercises.flatMap(\.sets)
        let completedSets = allSets.filter(\.completed).count
        let totalSets = allSets.count
        
        let totalExercises = workout.exercises.count
        let completedExercises = workout.exercises.filter { exercise in
            !exercise.sets.isEmpty && exercise.sets.allSatisfy(\.completed)
        }.count
        let exercisesWithCompletedSets = workout.exercises.filter { exercise in
            exercise.sets.contains(where: \.completed)
        }.count
        
        let fraction = totalSets > 0 ? Double(completedSets) / Double(totalSets) : 0.0
        let ratioText = "\(completedSets)/\(totalSets)"
        let exercisesRatioText = "\(completedExercises) of \(totalExercises)"
        
        let finishSheetTitle = "Save \(completedSets) of \(totalSets) sets across \(exercisesWithCompletedSets) of \(totalExercises) exercises"
        
        return WorkoutProgress(
            completedSets: completedSets,
            totalSets: totalSets,
            completedExercises: completedExercises,
            exercisesWithCompletedSets: exercisesWithCompletedSets,
            totalExercises: totalExercises,
            fraction: fraction,
            ratioText: ratioText,
            exercisesRatioText: exercisesRatioText,
            finishSheetTitle: finishSheetTitle
        )
    }
    
    // MARK: - Volume & Summary Recap
    
    static func totalVolume(for workout: Workout, unit: WeightUnit) -> Double {
        var total = 0.0
        for ex in workout.exercises {
            for set in ex.sets where set.completed {
                if let weightKg = set.weight, let reps = set.reps, reps > 0 {
                    let weightInUnit = weightKg * unit.multiplier
                    total += weightInUnit * Double(reps)
                }
            }
        }
        return (total * 10).rounded() / 10
    }
    
    struct ExerciseSummaryRecap: Identifiable {
        let id: UUID
        let exerciseName: String
        let completedSetsCount: Int
        let plannedSetsCount: Int
        let bestSetSummary: String
        let isRecord: Bool
    }
    
    static func buildSummaryRecaps(workout: Workout, exercises: [Exercise], pastWorkouts: [Workout], unit: WeightUnit) -> [ExerciseSummaryRecap] {
        workout.exercises.compactMap { wExercise in
            let exercise = exercises.first(where: { $0.id == wExercise.exerciseID })
            let exerciseName = exercise?.name ?? "Exercise"
            let completedSets = wExercise.sets.filter(\.completed)
            if completedSets.isEmpty { return nil }
            
            // Find best set: highest weight, or highest reps, or longest duration
            var bestWeight: Double = 0
            var bestReps: Int = 0
            var bestSummary = ""
            for s in completedSets {
                let w = s.weight ?? 0
                let r = s.reps ?? 0
                if w > bestWeight || (w == bestWeight && r > bestReps) {
                    bestWeight = w
                    bestReps = r
                    bestSummary = "\(formatWeight(kg: w, unit: unit)) × \(r) reps"
                } else if s.distance != nil || s.duration != nil {
                    var parts: [String] = []
                    if let d = s.distance { parts.append(String(format: "%.1f km", d)) }
                    if let sec = s.duration { parts.append("\(sec)s") }
                    bestSummary = parts.joined(separator: " in ")
                }
            }
            if bestSummary.isEmpty {
                bestSummary = "\(completedSets.count) sets completed"
            }
            
            // Determine if it's a personal record
            var pastBestWeight: Double = 0
            for past in pastWorkouts {
                for pEx in past.exercises where pEx.exerciseID == wExercise.exerciseID {
                    for pSet in pEx.sets where pSet.completed {
                        if let pw = pSet.weight, pw > pastBestWeight {
                            pastBestWeight = pw
                        }
                    }
                }
            }
            let isRecord = bestWeight > 0 && bestWeight > pastBestWeight
            
            return ExerciseSummaryRecap(
                id: wExercise.id,
                exerciseName: exerciseName,
                completedSetsCount: completedSets.count,
                plannedSetsCount: wExercise.sets.count,
                bestSetSummary: bestSummary,
                isRecord: isRecord
            )
        }
    }
    
    // MARK: - One-line Collapsed Summary for Exercise Card
    
    static func collapsedSummary(for exercise: WorkoutExercise, name: String, unit: WeightUnit) -> String {
        let completed = exercise.sets.filter(\.completed)
        let count = completed.count
        if count == 0 {
            return "\(name): \(exercise.sets.count) sets planned"
        }
        
        if let last = completed.last {
            var parts: [String] = []
            if let w = last.weight, w > 0 {
                let disp = w * unit.multiplier
                let wStr = disp.rounded() == disp ? "\(Int(disp)) \(unit.rawValue)" : String(format: "%.1f %@", disp, unit.rawValue)
                parts.append(wStr)
            }
            if let r = last.reps, r > 0 {
                parts.append("\(r)")
            }
            if let d = last.distance, d > 0 {
                parts.append(String(format: "%.1f km", d))
            }
            if let dur = last.duration, dur > 0 {
                parts.append("\(dur)s")
            }
            let details = parts.joined(separator: " × ")
            return "\(name): \(count) sets, \(details)"
        }
        
        return "\(name): \(count) sets completed"
    }

    // MARK: - 1RM & Exercise History Analytics

    /// Calculate estimated 1RM using the Epley formula: weight * (1 + reps / 30.0)
    /// If reps == 1, 1RM equals weight. Returns 0 if invalid.
    static func calculate1RM(weightKg: Double?, reps: Int?) -> Double {
        guard let weightKg, weightKg > 0, let reps, reps > 0 else { return 0 }
        if reps == 1 { return weightKg }
        return weightKg * (1.0 + Double(reps) / 30.0)
    }

    /// Calculate total volume (weight * reps) for a set
    static func setVolume(weightKg: Double?, reps: Int?) -> Double {
        guard let weightKg, weightKg > 0, let reps, reps > 0 else { return 0 }
        return weightKg * Double(reps)
    }

    /// History entry for a completed session of an exercise
    struct ExerciseSessionHistory: Identifiable, Hashable {
        let id: UUID
        let workoutID: UUID
        let workoutName: String
        let date: Date
        let sets: [LoggedSet]
        let cardUnit: WeightUnit
        
        var completedSets: [LoggedSet] {
            sets.filter(\.completed)
        }
        
        var maxWeightKg: Double {
            completedSets.compactMap(\.weight).max() ?? 0
        }
        
        var max1RMKg: Double {
            completedSets.map { WorkoutLogic.calculate1RM(weightKg: $0.weight, reps: $0.reps) }.max() ?? 0
        }
        
        var totalVolumeKg: Double {
            completedSets.reduce(0) { $0 + WorkoutLogic.setVolume(weightKg: $1.weight, reps: $1.reps) }
        }
    }

    /// Extract chronological history (oldest to newest, or newest to oldest) for an exercise
    static func exerciseHistory(for exerciseID: String, in workouts: [Workout], defaultUnit: WeightUnit) -> [ExerciseSessionHistory] {
        var sessions: [ExerciseSessionHistory] = []
        for w in workouts {
            for we in w.exercises where we.exerciseID == exerciseID {
                let compSets = we.sets.filter(\.completed)
                if !compSets.isEmpty {
                    sessions.append(
                        ExerciseSessionHistory(
                            id: we.id,
                            workoutID: w.id,
                            workoutName: w.name.isEmpty ? "Workout" : w.name,
                            date: w.startedAt,
                            sets: compSets,
                            cardUnit: we.cardUnit ?? defaultUnit
                        )
                    )
                }
            }
        }
        return sessions.sorted { $0.date > $1.date }
    }

    /// Lifetime Personal Records for an exercise
    struct ExercisePersonalRecords {
        var maxWeightKg: Double = 0
        var maxWeightDate: Date?
        var maxWeightReps: Int = 0

        var max1RMKg: Double = 0
        var max1RMDate: Date?

        var maxVolumeKg: Double = 0
        var maxVolumeDate: Date?

        var maxReps: Int = 0
        var maxRepsWeightKg: Double = 0
        var maxRepsDate: Date?

        var maxDurationSec: Int = 0
        var maxDurationDate: Date?

        var maxDistanceKm: Double = 0
        var maxDistanceDate: Date?
    }

    static func personalRecords(for exerciseID: String, in workouts: [Workout]) -> ExercisePersonalRecords {
        var prs = ExercisePersonalRecords()
        for w in workouts {
            for we in w.exercises where we.exerciseID == exerciseID {
                for s in we.sets where s.completed {
                    if let wKg = s.weight, wKg > 0 {
                        if wKg > prs.maxWeightKg {
                            prs.maxWeightKg = wKg
                            prs.maxWeightDate = w.startedAt
                            prs.maxWeightReps = s.reps ?? 0
                        }
                        let est1RM = calculate1RM(weightKg: wKg, reps: s.reps)
                        if est1RM > prs.max1RMKg {
                            prs.max1RMKg = est1RM
                            prs.max1RMDate = w.startedAt
                        }
                    }
                    if let r = s.reps, r > 0 {
                        if r > prs.maxReps {
                            prs.maxReps = r
                            prs.maxRepsWeightKg = s.weight ?? 0
                            prs.maxRepsDate = w.startedAt
                        }
                    }
                    if let dur = s.duration, dur > prs.maxDurationSec {
                        prs.maxDurationSec = dur
                        prs.maxDurationDate = w.startedAt
                    }
                    if let dist = s.distance, dist > prs.maxDistanceKm {
                        prs.maxDistanceKm = dist
                        prs.maxDistanceDate = w.startedAt
                    }
                }
                
                // Session volume
                let compSets = we.sets.filter(\.completed)
                let vol = compSets.reduce(0.0) { $0 + setVolume(weightKg: $1.weight, reps: $1.reps) }
                if vol > prs.maxVolumeKg {
                    prs.maxVolumeKg = vol
                    prs.maxVolumeDate = w.startedAt
                }
            }
        }
        return prs
    }
}

// MARK: - Suggested Workout Models & Logic

struct SuggestedExerciseItem: Identifiable, Hashable {
    let id: UUID
    var exerciseID: String
    var exerciseName: String
    var muscleGroup: String
    var equipment: String
    var plannedSets: Int
    var lastTrainedText: String
    var isUntrainedLongest: Bool
    var sourceTemplateName: String?
}

struct SuggestedWorkout: Identifiable, Hashable {
    let id: UUID
    var name: String
    var rationale: String
    var targetMuscleGroups: [String]
    var longestUntrainedMuscleGroup: String?
    var exercises: [SuggestedExerciseItem]
    var workoutToStart: Workout
}

extension WorkoutLogic {
    
    // MARK: - Muscle Group Last-Hit Tracking
    
    /// Finds the most recent date a muscle group was trained across all logged workouts.
    static func lastTrainedDate(for muscleGroup: String, in workouts: [Workout], exercises: [Exercise]) -> Date? {
        let exMap = Dictionary(uniqueKeysWithValues: exercises.map { ($0.id, $0) })
        let sorted = workouts.sorted { $0.startedAt > $1.startedAt }
        
        for workout in sorted {
            for we in workout.exercises {
                if let ex = exMap[we.exerciseID],
                   ex.muscleGroup.caseInsensitiveCompare(muscleGroup) == .orderedSame {
                    if we.sets.contains(where: \.completed) || workout.isComplete {
                        return workout.startedAt
                    }
                }
            }
        }
        return nil
    }
    
    /// Formats the last trained date as e.g. "6 days ago", "1 day ago", "Today", or "Never logged"
    static func formatLastTrained(date: Date?, now: Date = .now) -> String {
        guard let date else { return "Never logged" }
        let calendar = Calendar.current
        let startOfDate = calendar.startOfDay(for: date)
        let startOfNow = calendar.startOfDay(for: now)
        let days = calendar.dateComponents([.day], from: startOfDate, to: startOfNow).day ?? 0
        if days <= 0 {
            return "Today"
        } else if days == 1 {
            return "1 day ago"
        } else {
            return "\(days) days ago"
        }
    }
    
    /// Returns plain text description e.g. "6 days ago" or "Never logged"
    static func lastTrainedText(for muscleGroup: String, in workouts: [Workout], exercises: [Exercise], now: Date = .now) -> String {
        formatLastTrained(date: lastTrainedDate(for: muscleGroup, in: workouts, exercises: exercises), now: now)
    }
    
    /// Returns formatted label e.g. "Chest: 6 days ago"
    static func lastTrainedTag(for muscleGroup: String, in workouts: [Workout], exercises: [Exercise], now: Date = .now) -> String {
        "\(muscleGroup): \(lastTrainedText(for: muscleGroup, in: workouts, exercises: exercises, now: now))"
    }
    
    /// Finds which muscle group among candidates has gone untrained the longest.
    static func longestUntrainedMuscleGroup(
        among candidateMuscles: [String],
        in workouts: [Workout],
        exercises: [Exercise],
        now: Date = .now
    ) -> (muscleGroup: String, lastTrained: Date?)? {
        guard !candidateMuscles.isEmpty else { return nil }
        
        var bestMuscle: String? = nil
        var oldestDate: Date? = Date.distantFuture
        var foundNeverLogged: Bool = false
        
        for muscle in candidateMuscles {
            let lastDate = lastTrainedDate(for: muscle, in: workouts, exercises: exercises)
            if lastDate == nil {
                if !foundNeverLogged {
                    bestMuscle = muscle
                    oldestDate = nil
                    foundNeverLogged = true
                }
            } else if !foundNeverLogged {
                if let ld = lastDate, let currentOldest = oldestDate {
                    if ld < currentOldest {
                        oldestDate = ld
                        bestMuscle = muscle
                    }
                }
            }
        }
        
        if let bestMuscle {
            return (bestMuscle, oldestDate)
        }
        return nil
    }
    
    // MARK: - Suggested Workout Engine
    
    /// Generates a ready-made workout based on user's history and templates:
    /// 1. Look at session two back (the one before the most recent).
    /// 2. Find the muscle groups that session trained.
    /// 3. Remove any muscle group trained in the most recent session.
    /// 4. Pick exercises from the user's templates whose muscle-group tag matches remaining groups.
    /// 5. Where a muscle group has gone untrained longest, suggest a template exercise that targets it.
    static func generateSuggestedWorkout(
        workouts: [Workout],
        templates: [WorkoutTemplate],
        exercises: [Exercise],
        now: Date = .now
    ) -> SuggestedWorkout? {
        guard !templates.isEmpty else { return nil }
        
        let exMap = Dictionary(uniqueKeysWithValues: exercises.map { ($0.id, $0) })
        
        // Build an index of template exercises:
        var templateExerciseInfo: [String: (templateName: String, plannedSets: Int)] = [:]
        var templateExercisesByMuscle: [String: [(exercise: Exercise, templateName: String, plannedSets: Int)]] = [:]
        
        for template in templates {
            for we in template.exercises {
                if let ex = exMap[we.exerciseID] {
                    let planned = max(1, we.plannedSets, we.sets.count)
                    if templateExerciseInfo[we.exerciseID] == nil {
                        templateExerciseInfo[we.exerciseID] = (template.name, planned)
                    }
                    var list = templateExercisesByMuscle[ex.muscleGroup] ?? []
                    if !list.contains(where: { $0.exercise.id == ex.id }) {
                        list.append((ex, template.name, planned))
                        templateExercisesByMuscle[ex.muscleGroup] = list
                    }
                }
            }
        }
        
        let availableTemplateMuscles = Array(templateExercisesByMuscle.keys)
        guard !availableTemplateMuscles.isEmpty else { return nil }
        
        let sortedWorkouts = workouts.sorted { $0.startedAt > $1.startedAt }
        let mostRecent = sortedWorkouts.first
        let sessionTwoBack = sortedWorkouts.count >= 2 ? sortedWorkouts[1] : nil
        
        let recentMuscles: Set<String> = Set(
            (mostRecent?.exercises ?? []).compactMap { exMap[$0.exerciseID]?.muscleGroup }
        )
        
        // Find the muscle group in templates that has gone untrained longest
        let candidateMusclesForLongest = availableTemplateMuscles.filter { !recentMuscles.contains($0) }
        let longestUntrained = longestUntrainedMuscleGroup(
            among: candidateMusclesForLongest.isEmpty ? availableTemplateMuscles : candidateMusclesForLongest,
            in: workouts,
            exercises: exercises,
            now: now
        )
        
        var chosenExercises: [(exercise: Exercise, templateName: String, plannedSets: Int, isUntrainedLongest: Bool)] = []
        var targetMuscleGroups: [String] = []
        var rationale: String = ""
        
        if let sessionTwoBack {
            // Find muscle groups from session two back (in order of appearance, deduplicated)
            var twoBackMuscles: [String] = []
            for we in sessionTwoBack.exercises {
                if let ex = exMap[we.exerciseID], !twoBackMuscles.contains(ex.muscleGroup) {
                    twoBackMuscles.append(ex.muscleGroup)
                }
            }
            
            // Remove any muscle group trained in the most recent session
            let remainingMuscles = twoBackMuscles.filter { !recentMuscles.contains($0) }
            
            if !remainingMuscles.isEmpty {
                targetMuscleGroups = remainingMuscles
                let sessionTwoDateText = formatLastTrained(date: sessionTwoBack.startedAt, now: now)
                let removedMuscles = twoBackMuscles.filter { recentMuscles.contains($0) }
                
                if !removedMuscles.isEmpty {
                    rationale = "Based on your session from \(sessionTwoDateText), excluding \(removedMuscles.joined(separator: ", ")) worked in your last workout."
                } else {
                    rationale = "Based on your session from \(sessionTwoDateText)."
                }
                
                var addedExerciseIDs = Set<String>()
                var coveredMuscles = Set<String>()
                
                // 1. Pick exercises from session two back that match remaining groups AND exist in templates
                for we in sessionTwoBack.exercises {
                    if let ex = exMap[we.exerciseID], remainingMuscles.contains(ex.muscleGroup) {
                        if let info = templateExerciseInfo[we.exerciseID] {
                            if !addedExerciseIDs.contains(ex.id) {
                                chosenExercises.append((ex, info.templateName, max(1, we.plannedSets, info.plannedSets), false))
                                addedExerciseIDs.insert(ex.id)
                                coveredMuscles.insert(ex.muscleGroup)
                            }
                        }
                    }
                }
                
                // 2. For remaining muscles not covered by exact exercise match, pick from user's templates
                for muscle in remainingMuscles {
                    if !coveredMuscles.contains(muscle), let candidates = templateExercisesByMuscle[muscle], let first = candidates.first {
                        if !addedExerciseIDs.contains(first.exercise.id) {
                            chosenExercises.append((first.exercise, first.templateName, first.plannedSets, false))
                            addedExerciseIDs.insert(first.exercise.id)
                            coveredMuscles.insert(muscle)
                        }
                    }
                }
                
                // 3. Suggest a template exercise that targets the longest-untrained muscle group
                if let longest = longestUntrained?.muscleGroup,
                   !recentMuscles.contains(longest),
                   !coveredMuscles.contains(longest) {
                    if let candidates = templateExercisesByMuscle[longest], let first = candidates.first {
                        if !addedExerciseIDs.contains(first.exercise.id) {
                            chosenExercises.append((first.exercise, first.templateName, first.plannedSets, true))
                            addedExerciseIDs.insert(first.exercise.id)
                            targetMuscleGroups.append(longest)
                            let daysText = formatLastTrained(date: longestUntrained?.lastTrained, now: now)
                            rationale += " Includes \(first.exercise.name) for \(longest), which has gone untrained longest (\(daysText))."
                        }
                    }
                }
            } else {
                // Remaining muscles were empty because all were trained in the most recent session
                let candidates = availableTemplateMuscles.filter { !recentMuscles.contains($0) }
                let sorted = (candidates.isEmpty ? availableTemplateMuscles : candidates).sorted { m1, m2 in
                    let d1 = lastTrainedDate(for: m1, in: workouts, exercises: exercises)
                    let d2 = lastTrainedDate(for: m2, in: workouts, exercises: exercises)
                    if d1 == nil && d2 != nil { return true }
                    if d1 != nil && d2 == nil { return false }
                    guard let d1, let d2 else { return m1 < m2 }
                    return d1 < d2
                }
                
                let selectedMuscles = Array(sorted.prefix(3))
                targetMuscleGroups = selectedMuscles
                rationale = "Targeting muscle groups that have gone untrained longest, avoiding what was trained in your last workout."
                
                var addedExerciseIDs = Set<String>()
                for (idx, muscle) in selectedMuscles.enumerated() {
                    if let list = templateExercisesByMuscle[muscle] {
                        for c in list.prefix(2) {
                            if !addedExerciseIDs.contains(c.exercise.id) {
                                chosenExercises.append((c.exercise, c.templateName, c.plannedSets, idx == 0))
                                addedExerciseIDs.insert(c.exercise.id)
                            }
                        }
                    }
                }
            }
        } else if let mostRecent {
            // Only 1 session logged: pick template exercises avoiding recent muscles, prioritized by longest untrained
            let candidates = availableTemplateMuscles.filter { !recentMuscles.contains($0) }
            let sorted = (candidates.isEmpty ? availableTemplateMuscles : candidates).sorted { m1, m2 in
                let d1 = lastTrainedDate(for: m1, in: workouts, exercises: exercises)
                let d2 = lastTrainedDate(for: m2, in: workouts, exercises: exercises)
                if d1 == nil && d2 != nil { return true }
                if d1 != nil && d2 == nil { return false }
                guard let d1, let d2 else { return m1 < m2 }
                return d1 < d2
            }
            
            let selectedMuscles = Array(sorted.prefix(3))
            targetMuscleGroups = selectedMuscles
            rationale = "Targeting muscle groups that have gone untrained longest, resting what you just trained."
            
            var addedExerciseIDs = Set<String>()
            for (idx, muscle) in selectedMuscles.enumerated() {
                if let list = templateExercisesByMuscle[muscle] {
                    for c in list.prefix(2) {
                        if !addedExerciseIDs.contains(c.exercise.id) {
                            chosenExercises.append((c.exercise, c.templateName, c.plannedSets, idx == 0))
                            addedExerciseIDs.insert(c.exercise.id)
                        }
                    }
                }
            }
        } else {
            // 0 sessions logged: use the first template as the ready-made workout
            if let firstTemplate = templates.first {
                rationale = "Ready-made session from your \"\(firstTemplate.name)\" template."
                for we in firstTemplate.exercises {
                    if let ex = exMap[we.exerciseID] {
                        let planned = max(1, we.plannedSets, we.sets.count)
                        chosenExercises.append((ex, firstTemplate.name, planned, false))
                        if !targetMuscleGroups.contains(ex.muscleGroup) {
                            targetMuscleGroups.append(ex.muscleGroup)
                        }
                    }
                }
            }
        }
        
        guard !chosenExercises.isEmpty else { return nil }
        
        // Assemble WorkoutExercises with pre-filled sets
        var workoutExercises: [WorkoutExercise] = []
        for (index, item) in chosenExercises.enumerated() {
            let targetCount = max(1, item.plannedSets)
            var lastPerfSet: LoggedSet? = nil
            for w in workouts {
                if let we = w.exercises.first(where: { $0.exerciseID == item.exercise.id }),
                   let comp = we.sets.last(where: \.completed) {
                    lastPerfSet = comp
                    break
                }
            }
            
            var sets: [LoggedSet] = []
            for sIdx in 0..<targetCount {
                var s = LoggedSet(position: sIdx, kind: item.exercise.kind)
                if let lastPerf = lastPerfSet {
                    s.weight = lastPerf.weight
                    s.reps = lastPerf.reps
                    s.distance = lastPerf.distance
                    s.duration = lastPerf.duration
                }
                sets.append(s)
            }
            
            let we = WorkoutExercise(
                exerciseID: item.exercise.id,
                position: index,
                plannedSets: targetCount,
                sets: sets
            )
            workoutExercises.append(we)
        }
        
        let workout = Workout(
            name: "Suggested Workout",
            exercises: workoutExercises
        )
        
        let exerciseItems: [SuggestedExerciseItem] = chosenExercises.map { item in
            let lastDate = lastTrainedDate(for: item.exercise.muscleGroup, in: workouts, exercises: exercises)
            let lastText = formatLastTrained(date: lastDate, now: now)
            let isLongest = item.isUntrainedLongest || (item.exercise.muscleGroup == longestUntrained?.muscleGroup)
            return SuggestedExerciseItem(
                id: UUID(),
                exerciseID: item.exercise.id,
                exerciseName: item.exercise.name,
                muscleGroup: item.exercise.muscleGroup,
                equipment: item.exercise.equipment,
                plannedSets: item.plannedSets,
                lastTrainedText: "\(item.exercise.muscleGroup): \(lastText)",
                isUntrainedLongest: isLongest,
                sourceTemplateName: item.templateName
            )
        }
        
        return SuggestedWorkout(
            id: UUID(),
            name: "Suggested Workout",
            rationale: rationale,
            targetMuscleGroups: targetMuscleGroups,
            longestUntrainedMuscleGroup: longestUntrained?.muscleGroup,
            exercises: exerciseItems,
            workoutToStart: workout
        )
    }
}
