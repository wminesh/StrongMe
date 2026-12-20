import SwiftUI

// MARK: - Body Gender Model (MuscleWiki Reference)

enum BodyGender: String, CaseIterable, Identifiable {
    case male = "Male"
    case female = "Female"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .male: return "figure.stand"
        case .female: return "figure.stand.dress"
        }
    }
}

// MARK: - Equipment Filter (MuscleWiki Reference)

enum EquipmentFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case barbell = "Barbell"
    case dumbbell = "Dumbbell"
    case cable = "Cable"
    case machine = "Machine"
    case bodyweight = "Bodyweight"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .all: return "square.grid.2x2"
        case .barbell: return "figure.strengthtraining.traditional"
        case .dumbbell: return "dumbbell.fill"
        case .cable: return "cable.connector"
        case .machine: return "gearshape.2.fill"
        case .bodyweight: return "figure.walk"
        }
    }
}

// MARK: - Muscle Anatomical Regions (MuscleWiki 14+ regions)

enum MuscleRegion: String, CaseIterable, Identifiable, Codable, Hashable {
    case chest = "Chest"
    case shoulders = "Shoulders"
    case biceps = "Biceps"
    case triceps = "Triceps"
    case forearms = "Forearms"
    case abs = "Abs"
    case obliques = "Obliques"
    case upperBack = "Upper Back & Traps"
    case lats = "Lats"
    case lowerBack = "Lower Back"
    case glutes = "Glutes"
    case quads = "Quads"
    case hamstrings = "Hamstrings"
    case calves = "Calves"

    var id: String { rawValue }
    var displayName: String { rawValue }

    enum MuscleSize {
        case large, medium, small
    }

    var size: MuscleSize {
        switch self {
        case .quads, .hamstrings, .glutes, .chest, .lats, .upperBack, .lowerBack:
            return .large
        case .shoulders, .biceps, .triceps:
            return .medium
        case .abs, .obliques, .calves, .forearms:
            return .small
        }
    }

    /// Full recovery baseline hours from standard moderate training load
    var baselineRecoveryHours: Double {
        switch size {
        case .large:
            return 72.0 // 3 days
        case .medium:
            return 48.0 // 2 days
        case .small:
            return 36.0 // 1.5 days
        }
    }

    /// Primary view side on the body map
    var primarySide: BodyMapSide {
        switch self {
        case .chest, .biceps, .forearms, .abs, .obliques, .quads:
            return .front
        case .upperBack, .lats, .lowerBack, .triceps, .glutes, .hamstrings:
            return .back
        case .shoulders, .calves:
            return .front // Visible on both front and back
        }
    }
}

// MARK: - Body Map Side

enum BodyMapSide: String, CaseIterable, Identifiable {
    case front = "Front"
    case back = "Back"

    var id: String { rawValue }
}

// MARK: - Recovery State

enum RecoveryState: String, CaseIterable, Identifiable, Codable, Hashable {
    case recovering = "Recovering"
    case almostReady = "Almost Ready"
    case ready = "Ready"
    case neglected = "Neglected"

    var id: String { rawValue }
    var displayName: String { rawValue }

    var color: Color {
        switch self {
        case .recovering:
            return Color(red: 0.96, green: 0.28, blue: 0.28) // Bright Coral Red
        case .almostReady:
            return Color(red: 0.98, green: 0.72, blue: 0.16) // Record Amber / Gold
        case .ready:
            return Color(red: 0.05, green: 0.85, blue: 0.40) // Signal Green
        case .neglected:
            return Color(red: 0.32, green: 0.65, blue: 0.92) // Muted Cool Slate / Cyan
        }
    }

    var icon: String {
        switch self {
        case .recovering:
            return "flame.fill"
        case .almostReady:
            return "clock.badge.checkmark"
        case .ready:
            return "checkmark.circle.fill"
        case .neglected:
            return "arrow.triangle.2.circlepath"
        }
    }

    var shortDescription: String {
        switch self {
        case .recovering:
            return "Needs rest"
        case .almostReady:
            return "Minor fatigue"
        case .ready:
            return "Primed to train"
        case .neglected:
            return "Needs stimulus"
        }
    }
}

// MARK: - Region Recovery Details

struct RegionRecovery: Identifiable, Hashable {
    let region: MuscleRegion
    let state: RecoveryState
    let readinessPercent: Int // 0 to 100
    let hoursSinceLastTrained: Double?
    let lastTrainedDate: Date?
    let accumulatedLoad: Double

    var id: String { region.id }

    var accessibilityLabel: String {
        let trainedText: String
        if let hours = hoursSinceLastTrained {
            if hours < 24 {
                trainedText = "\(Int(hours)) hours ago"
            } else {
                trainedText = "\(Int(hours / 24)) days ago"
            }
        } else {
            trainedText = "not logged recently"
        }
        return "\(region.displayName): \(state.displayName), \(readinessPercent)% ready. Last trained \(trainedText)."
    }
}

// MARK: - Readiness Level

enum ReadinessLevel: String, CaseIterable, Identifiable {
    case wrecked = "Wrecked"
    case tired = "Tired"
    case okay = "Okay"
    case great = "Great"

    var id: String { rawValue }

    var score: Int {
        switch self {
        case .wrecked: return 1
        case .tired: return 2
        case .okay: return 3
        case .great: return 4
        }
    }

    var subtitle: String {
        switch self {
        case .wrecked:
            return "Minimal volume & light load"
        case .tired:
            return "Slightly reduced volume"
        case .okay:
            return "Standard programmed volume"
        case .great:
            return "High volume & peak intensity"
        }
    }

    var icon: String {
        switch self {
        case .wrecked: return "battery.25"
        case .tired: return "battery.50"
        case .okay: return "battery.75"
        case .great: return "battery.100.bolt"
        }
    }

    var targetRpe: Double {
        switch self {
        case .wrecked: return 6.5
        case .tired: return 7.5
        case .okay: return 8.0
        case .great: return 9.0
        }
    }
}

// MARK: - Workout Split Shortcuts

enum WorkoutSplitShortcut: String, CaseIterable, Identifiable {
    case push = "Push"
    case pull = "Pull"
    case legs = "Legs"
    case upper = "Upper"
    case lower = "Lower"
    case fullBody = "Full body"

    var id: String { rawValue }

    var regions: Set<MuscleRegion> {
        switch self {
        case .push:
            return [.chest, .shoulders, .triceps]
        case .pull:
            return [.upperBack, .lats, .biceps, .forearms]
        case .legs:
            return [.quads, .hamstrings, .glutes, .calves]
        case .upper:
            return [.chest, .upperBack, .lats, .shoulders, .biceps, .triceps]
        case .lower:
            return [.quads, .hamstrings, .glutes, .calves]
        case .fullBody:
            return [.chest, .lats, .shoulders, .quads, .hamstrings, .abs, .obliques]
        }
    }
}

// MARK: - Training Goal

enum TrainingGoal: String, CaseIterable, Identifiable {
    case hypertrophy = "Hypertrophy"
    case strength = "Strength"
    case endurance = "Endurance"

    var id: String { rawValue }

    var compoundReps: Int {
        switch self {
        case .hypertrophy: return 10
        case .strength: return 5
        case .endurance: return 15
        }
    }

    var isolationReps: Int {
        switch self {
        case .hypertrophy: return 12
        case .strength: return 8
        case .endurance: return 18
        }
    }

    var compoundSets: Int {
        switch self {
        case .hypertrophy: return 3
        case .strength: return 4
        case .endurance: return 3
        }
    }

    var isolationSets: Int {
        switch self {
        case .hypertrophy: return 3
        case .strength: return 3
        case .endurance: return 2
        }
    }

    var defaultRestSeconds: Int {
        switch self {
        case .hypertrophy: return 90
        case .strength: return 150
        case .endurance: return 60
        }
    }
}

// MARK: - Recommended Exercise

struct RecommendedExercise: Identifiable, Hashable {
    let id: UUID
    var exercise: Exercise
    var targetRegion: MuscleRegion
    var isCompound: Bool
    var plannedSets: Int
    var targetReps: Int
    var targetWeightKg: Double?
    var recoveryNote: String?

    init(
        id: UUID = UUID(),
        exercise: Exercise,
        targetRegion: MuscleRegion,
        isCompound: Bool,
        plannedSets: Int,
        targetReps: Int,
        targetWeightKg: Double? = nil,
        recoveryNote: String? = nil
    ) {
        self.id = id
        self.exercise = exercise
        self.targetRegion = targetRegion
        self.isCompound = isCompound
        self.plannedSets = plannedSets
        self.targetReps = targetReps
        self.targetWeightKg = targetWeightKg
        self.recoveryNote = recoveryNote
    }
}

// MARK: - Recommended Session

struct RecommendedSession: Identifiable {
    let id: UUID
    var title: String
    var focusRegions: [MuscleRegion]
    var exercises: [RecommendedExercise]
    var recoveryNotes: [String]
    var fatigueWarning: String?
    var readiness: ReadinessLevel
    var goal: TrainingGoal

    var totalEstimatedSets: Int {
        exercises.reduce(0) { $0 + $1.plannedSets }
    }

    init(
        id: UUID = UUID(),
        title: String,
        focusRegions: [MuscleRegion],
        exercises: [RecommendedExercise],
        recoveryNotes: [String] = [],
        fatigueWarning: String? = nil,
        readiness: ReadinessLevel = .okay,
        goal: TrainingGoal = .hypertrophy
    ) {
        self.id = id
        self.title = title
        self.focusRegions = focusRegions
        self.exercises = exercises
        self.recoveryNotes = recoveryNotes
        self.fatigueWarning = fatigueWarning
        self.readiness = readiness
        self.goal = goal
    }
}

// MARK: - Systemic Fatigue Analysis

struct FatigueAnalysis {
    var consecutiveTrainingDays: Int
    var setsInLast72Hours: Int
    var isHighFatigue: Bool
    var alertMessage: String?
    var suggestRestOrCardio: Bool
}
