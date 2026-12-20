import Foundation

enum BodyMapLogic {

    // MARK: - Exercise to Muscle Region Mapping

    static func mapExerciseToRegions(exercise: Exercise) -> (primary: MuscleRegion?, secondary: [MuscleRegion]) {
        let nameLower = exercise.name.lowercased()
        let groupLower = exercise.muscleGroup.lowercased()

        var primary: MuscleRegion?
        var secondaryList: [MuscleRegion] = []

        switch groupLower {
        case "chest":
            primary = .chest
            secondaryList.append(contentsOf: [.triceps, .shoulders])
        case "shoulders":
            primary = .shoulders
            if nameLower.contains("press") {
                secondaryList.append(.triceps)
            }
        case "biceps":
            primary = .biceps
            secondaryList.append(.forearms)
        case "triceps":
            primary = .triceps
            if nameLower.contains("dip") || nameLower.contains("press") {
                secondaryList.append(.chest)
            }
        case "forearms":
            primary = .forearms
            secondaryList.append(.biceps)
        case "abs":
            if nameLower.contains("oblique") || nameLower.contains("twist") || nameLower.contains("side plank") || nameLower.contains("woodchop") || nameLower.contains("russian") {
                primary = .obliques
                secondaryList.append(.abs)
            } else {
                primary = .abs
                secondaryList.append(.obliques)
            }
        case "glutes":
            primary = .glutes
            secondaryList.append(contentsOf: [.hamstrings, .quads])
        case "quads":
            primary = .quads
            secondaryList.append(contentsOf: [.glutes, .calves])
        case "hamstrings":
            primary = .hamstrings
            secondaryList.append(contentsOf: [.glutes, .lowerBack])
        case "calves":
            primary = .calves
        case "back":
            if nameLower.contains("deadlift") || nameLower.contains("extension") || nameLower.contains("good morning") {
                primary = .lowerBack
                secondaryList.append(contentsOf: [.hamstrings, .glutes, .upperBack])
            } else if nameLower.contains("lat") || nameLower.contains("pull-up") || nameLower.contains("chin-up") || nameLower.contains("pulldown") {
                primary = .lats
                secondaryList.append(contentsOf: [.biceps, .upperBack])
            } else if nameLower.contains("shrug") {
                primary = .upperBack
            } else if nameLower.contains("row") {
                primary = .upperBack
                secondaryList.append(contentsOf: [.lats, .biceps])
            } else {
                primary = .upperBack
                secondaryList.append(.lats)
            }
        case "full body":
            primary = .quads
            secondaryList.append(contentsOf: [.chest, .upperBack, .shoulders, .abs])
        case "cardio":
            primary = .calves
            secondaryList.append(contentsOf: [.quads, .hamstrings])
        default:
            primary = nil
        }

        // Secondary muscles parsed from exercise metadata
        for sec in exercise.secondaryMuscles {
            let secLower = sec.lowercased()
            if secLower.contains("chest") && primary != .chest && !secondaryList.contains(.chest) {
                secondaryList.append(.chest)
            } else if (secLower.contains("shoulder") || secLower.contains("delt")) && primary != .shoulders && !secondaryList.contains(.shoulders) {
                secondaryList.append(.shoulders)
            } else if secLower.contains("bicep") && primary != .biceps && !secondaryList.contains(.biceps) {
                secondaryList.append(.biceps)
            } else if secLower.contains("tricep") && primary != .triceps && !secondaryList.contains(.triceps) {
                secondaryList.append(.triceps)
            } else if secLower.contains("forearm") && primary != .forearms && !secondaryList.contains(.forearms) {
                secondaryList.append(.forearms)
            } else if (secLower.contains("abs") || secLower.contains("core")) && primary != .abs && !secondaryList.contains(.abs) {
                secondaryList.append(.abs)
            } else if (secLower.contains("oblique") || secLower.contains("side abs")) && primary != .obliques && !secondaryList.contains(.obliques) {
                secondaryList.append(.obliques)
            } else if secLower.contains("glute") && primary != .glutes && !secondaryList.contains(.glutes) {
                secondaryList.append(.glutes)
            } else if secLower.contains("quad") && primary != .quads && !secondaryList.contains(.quads) {
                secondaryList.append(.quads)
            } else if secLower.contains("hamstring") && primary != .hamstrings && !secondaryList.contains(.hamstrings) {
                secondaryList.append(.hamstrings)
            } else if secLower.contains("calf") || secLower.contains("calves") && primary != .calves && !secondaryList.contains(.calves) {
                secondaryList.append(.calves)
            } else if secLower.contains("lat") && primary != .lats && !secondaryList.contains(.lats) {
                secondaryList.append(.lats)
            } else if (secLower.contains("trap") || secLower.contains("upper back")) && primary != .upperBack && !secondaryList.contains(.upperBack) {
                secondaryList.append(.upperBack)
            } else if secLower.contains("lower back") && primary != .lowerBack && !secondaryList.contains(.lowerBack) {
                secondaryList.append(.lowerBack)
            }
        }

        return (primary, secondaryList)
    }

    // MARK: - Compound vs Isolation Detection

    static func isCompound(exercise: Exercise) -> Bool {
        let name = exercise.name.lowercased()

        let compoundKeywords = [
            "bench press", "overhead press", "military press", "push press",
            "squat", "deadlift", "row", "pull-up", "chin-up", "lat pulldown",
            "dip", "push up", "pushup", "lunge", "leg press", "hack squat",
            "clean", "snatch", "rdl", "good morning", "chest press",
            "shoulder press", "arnold press", "thrust"
        ]

        for keyword in compoundKeywords {
            if name.contains(keyword) {
                return true
            }
        }

        // Secondary check based on secondary muscles
        let (_, secondary) = mapExerciseToRegions(exercise: exercise)
        if secondary.count >= 2 {
            return true
        }

        return false
    }

    // MARK: - Region Recovery Calculation

    /// Calculates recovery state and readiness percentage for all 13 muscle regions.
    /// Tracked as per-region load: sets × exercise-to-region weights (primary: 1.0, secondary: 0.4),
    /// decaying over time by region size.
    static func calculateRegionRecovery(
        workouts: [Workout],
        exercises: [Exercise],
        now: Date = .now
    ) -> [MuscleRegion: RegionRecovery] {
        let exerciseMap = Dictionary(uniqueKeysWithValues: exercises.map { ($0.id, $0) })

        var regionLoads: [MuscleRegion: Double] = [:]
        var lastTrainedDates: [MuscleRegion: Date] = [:]

        // Consider workouts in the last 14 days
        let cutoffTime = now.addingTimeInterval(-14 * 86400)
        let relevantWorkouts = workouts.filter { $0.startedAt >= cutoffTime }

        for workout in relevantWorkouts {
            let workoutDate = workout.startedAt
            let deltaHours = max(0.0, now.timeIntervalSince(workoutDate) / 3600.0)

            for wExercise in workout.exercises {
                guard let ex = exerciseMap[wExercise.exerciseID] else { continue }
                let completedSets = wExercise.sets.filter(\.completed).count
                guard completedSets > 0 else { continue }

                let (primary, secondary) = mapExerciseToRegions(exercise: ex)

                if let primary {
                    // Update last trained date
                    if let existing = lastTrainedDates[primary] {
                        if workoutDate > existing { lastTrainedDates[primary] = workoutDate }
                    } else {
                        lastTrainedDates[primary] = workoutDate
                    }

                    // Apply load with decay based on muscle baseline recovery duration
                    let decay = max(0.0, 1.0 - (deltaHours / primary.baselineRecoveryHours))
                    let load = Double(completedSets) * 1.0 * decay
                    regionLoads[primary, default: 0.0] += load
                }

                for sec in secondary {
                    if let existing = lastTrainedDates[sec] {
                        if workoutDate > existing { lastTrainedDates[sec] = workoutDate }
                    } else {
                        lastTrainedDates[sec] = workoutDate
                    }

                    let decay = max(0.0, 1.0 - (deltaHours / sec.baselineRecoveryHours))
                    let load = Double(completedSets) * 0.4 * decay
                    regionLoads[sec, default: 0.0] += load
                }
            }
        }

        var result: [MuscleRegion: RegionRecovery] = [:]

        for region in MuscleRegion.allCases {
            let lastDate = lastTrainedDates[region]
            let hoursSince: Double? = lastDate.map { max(0.0, now.timeIntervalSince($0) / 3600.0) }
            let residualLoad = regionLoads[region] ?? 0.0

            // Baseline capacity threshold for 100% fatigue (sets load threshold)
            let capacityThreshold: Double
            switch region.size {
            case .large: capacityThreshold = 8.0
            case .medium: capacityThreshold = 6.0
            case .small: capacityThreshold = 5.0
            }

            let state: RecoveryState
            let readinessPercent: Int

            if let hours = hoursSince {
                if hours > 144.0 { // > 6 days
                    state = .neglected
                    readinessPercent = 100
                } else {
                    let fatigueRatio = min(1.0, residualLoad / capacityThreshold)
                    let rawReadiness = Int((1.0 - fatigueRatio) * 100.0)
                    readinessPercent = max(10, min(100, rawReadiness))

                    if readinessPercent < 55 {
                        state = .recovering
                    } else if readinessPercent < 85 {
                        state = .almostReady
                    } else {
                        state = .ready
                    }
                }
            } else {
                // Never logged
                state = .neglected
                readinessPercent = 100
            }

            result[region] = RegionRecovery(
                region: region,
                state: state,
                readinessPercent: readinessPercent,
                hoursSinceLastTrained: hoursSince,
                lastTrainedDate: lastDate,
                accumulatedLoad: residualLoad
            )
        }

        return result
    }

    // MARK: - Systemic Fatigue Analysis

    /// A fatigue check comes first. Several consecutive training days or very high volume suggests rest or light cardio.
    static func analyzeSystemicFatigue(workouts: [Workout], now: Date = .now) -> FatigueAnalysis {
        guard !workouts.isEmpty else {
            return FatigueAnalysis(
                consecutiveTrainingDays: 0,
                setsInLast72Hours: 0,
                isHighFatigue: false,
                alertMessage: nil,
                suggestRestOrCardio: false
            )
        }

        let calendar = Calendar.current

        // Group workouts by day
        var workoutDays = Set<DateComponents>()
        var setsInLast72Hours = 0
        let cutoff72h = now.addingTimeInterval(-72 * 3600)

        for workout in workouts {
            let dayComps = calendar.dateComponents([.year, .month, .day], from: workout.startedAt)
            workoutDays.insert(dayComps)

            if workout.startedAt >= cutoff72h {
                setsInLast72Hours += workout.completedSets
            }
        }

        // Count consecutive days ending today or yesterday
        var consecutiveDays = 0
        var checkDate = now
        let startOfDayToday = calendar.startOfDay(for: now)
        let hasToday = workoutDays.contains(calendar.dateComponents([.year, .month, .day], from: startOfDayToday))

        if !hasToday {
            // Check starting from yesterday
            if let yesterday = calendar.date(byAdding: .day, value: -1, to: startOfDayToday) {
                checkDate = yesterday
            }
        }

        for _ in 0..<14 {
            let comps = calendar.dateComponents([.year, .month, .day], from: checkDate)
            if workoutDays.contains(comps) {
                consecutiveDays += 1
                guard let prev = calendar.date(byAdding: .day, value: -1, to: checkDate) else { break }
                checkDate = prev
            } else {
                break
            }
        }

        var isHighFatigue = false
        var alertMessage: String?
        var suggestRestOrCardio = false

        if consecutiveDays >= 4 {
            isHighFatigue = true
            suggestRestOrCardio = true
            alertMessage = "You have trained \(consecutiveDays) consecutive days. Cumulative fatigue is high. A rest day or light cardio session is recommended today."
        } else if setsInLast72Hours >= 55 {
            isHighFatigue = true
            suggestRestOrCardio = true
            alertMessage = "High acute volume detected (\(setsInLast72Hours) sets in the last 72 hours). Consider active recovery, mobility, or light cardio to avoid overtraining."
        } else if consecutiveDays == 3 {
            alertMessage = "3-day training streak. Listen to your body and moderate intensity if needed."
        }

        return FatigueAnalysis(
            consecutiveTrainingDays: consecutiveDays,
            setsInLast72Hours: setsInLast72Hours,
            isHighFatigue: isHighFatigue,
            alertMessage: alertMessage,
            suggestRestOrCardio: suggestRestOrCardio
        )
    }

    // MARK: - Workout Generation

    /// Generates a session from the exercise library:
    /// - Compound lifts first, then isolation work
    /// - Skipping recently done exercises
    /// - Default sets and reps based on the user's goal
    /// - Scales volume and intensity based on readiness level
    /// - Includes notes and reduces volume for recovering regions rather than blocking
    static func generateWorkoutSession(
        focusRegions: Set<MuscleRegion>,
        readiness: ReadinessLevel,
        goal: TrainingGoal,
        exercises: [Exercise],
        pastWorkouts: [Workout],
        regionRecovery: [MuscleRegion: RegionRecovery],
        store: WorkoutStore? = nil
    ) -> RecommendedSession {
        guard !focusRegions.isEmpty else {
            return RecommendedSession(
                title: "Custom Session",
                focusRegions: [],
                exercises: [],
                readiness: readiness,
                goal: goal
            )
        }

        // Active catalog excluding archived
        let catalog = exercises.filter { !$0.archived }

        // Find recently done exercises (last 2 workouts)
        let recentWorkoutExercises = Set(
            pastWorkouts.prefix(2).flatMap { $0.exercises.map(\.exerciseID) }
        )

        var generatedExercises: [RecommendedExercise] = []
        var recoveryNotes: [String] = []

        // Sort focus regions in a logical training order:
        // Large muscles first (Legs -> Back -> Chest -> Shoulders -> Arms -> Abs)
        let regionOrder: [MuscleRegion] = [
            .quads, .hamstrings, .glutes,
            .lowerBack, .upperBack, .lats,
            .chest, .shoulders,
            .triceps, .biceps, .forearms,
            .calves, .abs, .obliques
        ]
        let orderedFocus = regionOrder.filter { focusRegions.contains($0) }

        for region in orderedFocus {
            let recovery = regionRecovery[region]
            let isRecovering = recovery?.state == .recovering

            if isRecovering {
                let percent = recovery?.readinessPercent ?? 50
                recoveryNotes.append("\(region.displayName) is still recovering (\(percent)% ready). Volume reduced by 1 set.")
            }

            // Find all matching exercises where this region is primary
            let matchingExercises = catalog.filter { ex in
                let (primary, _) = mapExerciseToRegions(exercise: ex)
                return primary == region
            }

            guard !matchingExercises.isEmpty else { continue }

            // Split into compounds and isolations
            var compounds = matchingExercises.filter { isCompound(exercise: $0) }
            var isolations = matchingExercises.filter { !isCompound(exercise: $0) }

            // Prioritize exercises not done recently
            let freshCompounds = compounds.filter { !recentWorkoutExercises.contains($0.id) }
            if !freshCompounds.isEmpty { compounds = freshCompounds }

            let freshIsolations = isolations.filter { !recentWorkoutExercises.contains($0.id) }
            if !freshIsolations.isEmpty { isolations = freshIsolations }

            // Determine how many exercises to pick based on readiness and region size
            let maxExercisesForRegion: Int
            switch readiness {
            case .wrecked:
                maxExercisesForRegion = 1
            case .tired:
                maxExercisesForRegion = (region.size == .large && focusRegions.count <= 3) ? 2 : 1
            case .okay:
                maxExercisesForRegion = (region.size == .large) ? 2 : 1
            case .great:
                maxExercisesForRegion = (region.size == .large) ? 3 : 2
            }

            var pickedForRegion: [(Exercise, Bool)] = []

            // Pick compound first
            if let firstCompound = compounds.first {
                pickedForRegion.append((firstCompound, true))
            } else if let firstIso = isolations.first {
                pickedForRegion.append((firstIso, false))
            }

            // Pick isolation if slot available
            if pickedForRegion.count < maxExercisesForRegion {
                let remainingIsos = isolations.filter { iso in !pickedForRegion.contains { $0.0.id == iso.id } }
                if let nextIso = remainingIsos.first {
                    pickedForRegion.append((nextIso, false))
                } else {
                    let remainingCompounds = compounds.filter { comp in !pickedForRegion.contains { $0.0.id == comp.id } }
                    if let nextComp = remainingCompounds.first {
                        pickedForRegion.append((nextComp, true))
                    }
                }
            }

            for (exercise, isComp) in pickedForRegion {
                // Calculate sets based on readiness and goal
                var targetSets = isComp ? goal.compoundSets : goal.isolationSets

                switch readiness {
                case .wrecked:
                    targetSets = max(2, targetSets - 1)
                case .tired:
                    if !isComp { targetSets = max(2, targetSets - 1) }
                case .okay:
                    break
                case .great:
                    targetSets += 1
                }

                // If recovering, reduce volume by 1 set (minimum 2 sets)
                if isRecovering {
                    targetSets = max(2, targetSets - 1)
                }

                let targetReps = isComp ? goal.compoundReps : goal.isolationReps

                // Last performance weight pre-fill if available
                var targetWeight: Double? = nil
                if let store {
                    if let lastSet = store.lastPerformance(for: exercise.id), let w = lastSet.weight {
                        targetWeight = w
                    }
                }

                let recEx = RecommendedExercise(
                    exercise: exercise,
                    targetRegion: region,
                    isCompound: isComp,
                    plannedSets: targetSets,
                    targetReps: targetReps,
                    targetWeightKg: targetWeight,
                    recoveryNote: isRecovering ? "\(region.displayName) recovering" : nil
                )
                generatedExercises.append(recEx)
            }
        }

        // Title generation
        let sessionTitle: String
        if focusRegions == WorkoutSplitShortcut.push.regions {
            sessionTitle = "Push Focus"
        } else if focusRegions == WorkoutSplitShortcut.pull.regions {
            sessionTitle = "Pull Focus"
        } else if focusRegions == WorkoutSplitShortcut.legs.regions {
            sessionTitle = "Legs Focus"
        } else if focusRegions == WorkoutSplitShortcut.upper.regions {
            sessionTitle = "Upper Body"
        } else if focusRegions == WorkoutSplitShortcut.lower.regions {
            sessionTitle = "Lower Body"
        } else if focusRegions == WorkoutSplitShortcut.fullBody.regions {
            sessionTitle = "Full Body Session"
        } else {
            let names = orderedFocus.prefix(2).map(\.displayName).joined(separator: " & ")
            sessionTitle = orderedFocus.count > 2 ? "\(names) + More" : "\(names) Focus"
        }

        return RecommendedSession(
            title: sessionTitle,
            focusRegions: orderedFocus,
            exercises: generatedExercises,
            recoveryNotes: recoveryNotes,
            readiness: readiness,
            goal: goal
        )
    }
}
