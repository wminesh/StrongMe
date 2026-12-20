import Foundation

// MARK: - Exercise Types

enum ExerciseKind: String, Codable, CaseIterable, Identifiable {
    case weightReps = "Weight & reps"
    case bodyweight = "Bodyweight"
    case assisted = "Assisted bodyweight"
    case duration = "Duration"
    case distanceDuration = "Distance & duration"
    case weightDuration = "Weight & duration"

    var id: String { rawValue }
}

enum ExerciseCategory: String, Codable, CaseIterable, Identifiable {
    case barbell = "Barbell"
    case dumbbell = "Dumbbell"
    case cable = "Cable"
    case machine = "Machine"
    case bodyweight = "Bodyweight"
    case kettlebell = "Kettlebell"
    case weightedBodyweight = "Weighted Bodyweight"
    case assistedBodyweight = "Assisted Bodyweight"
    case cardio = "Cardio"
    case duration = "Duration"
    case other = "Other"

    var id: String { rawValue }
}

enum MuscleGroup: String, Codable, CaseIterable, Identifiable {
    case abs = "Abs"
    case back = "Back"
    case biceps = "Biceps"
    case calves = "Calves"
    case chest = "Chest"
    case forearms = "Forearms"
    case glutes = "Glutes"
    case hamstrings = "Hamstrings"
    case quads = "Quads"
    case shoulders = "Shoulders"
    case triceps = "Triceps"
    case cardio = "Cardio"
    case fullBody = "Full Body"
    case other = "Other"

    var id: String { rawValue }
}

struct Exercise: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var aliases: [String] = []
    var muscleGroup: String
    var secondaryMuscles: [String] = []
    var equipment: String
    var category: String? = nil
    var kind: ExerciseKind
    var instructions: [String] = []
    var imageAsset: String? = nil
    var isCustom: Bool = false
    var archived: Bool = false

    init(
        id: String = UUID().uuidString,
        name: String,
        aliases: [String] = [],
        muscleGroup: String,
        secondaryMuscles: [String] = [],
        equipment: String,
        category: String? = nil,
        kind: ExerciseKind,
        instructions: [String] = [],
        imageAsset: String? = nil,
        isCustom: Bool = false,
        archived: Bool = false
    ) {
        self.id = id
        self.name = name
        self.aliases = aliases
        self.muscleGroup = muscleGroup
        self.secondaryMuscles = secondaryMuscles
        self.equipment = equipment
        self.category = category ?? equipment
        self.kind = kind
        self.instructions = instructions
        self.imageAsset = imageAsset
        self.isCustom = isCustom
        self.archived = archived
    }

    // Backwards-compatible init for UUID
    init(
        id: UUID,
        name: String,
        aliases: [String] = [],
        muscleGroup: String,
        secondaryMuscles: [String] = [],
        equipment: String,
        category: String? = nil,
        kind: ExerciseKind,
        instructions: [String] = [],
        imageAsset: String? = nil,
        isCustom: Bool = false,
        archived: Bool = false
    ) {
        self.init(
            id: id.uuidString,
            name: name,
            aliases: aliases,
            muscleGroup: muscleGroup,
            secondaryMuscles: secondaryMuscles,
            equipment: equipment,
            category: category,
            kind: kind,
            instructions: instructions,
            imageAsset: imageAsset,
            isCustom: isCustom,
            archived: archived
        )
    }

    enum CodingKeys: String, CodingKey {
        case id, name, aliases, muscleGroup, secondaryMuscles, equipment, category, kind, instructions, imageAsset, isCustom, archived
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if let str = try? container.decode(String.self, forKey: .id) {
            id = str
        } else if let uuid = try? container.decode(UUID.self, forKey: .id) {
            id = uuid.uuidString
        } else {
            id = UUID().uuidString
        }
        name = try container.decode(String.self, forKey: .name)
        aliases = try container.decodeIfPresent([String].self, forKey: .aliases) ?? []
        muscleGroup = try container.decode(String.self, forKey: .muscleGroup)
        secondaryMuscles = try container.decodeIfPresent([String].self, forKey: .secondaryMuscles) ?? []
        equipment = try container.decode(String.self, forKey: .equipment)
        category = try container.decodeIfPresent(String.self, forKey: .category) ?? equipment
        kind = try container.decode(ExerciseKind.self, forKey: .kind)
        instructions = try container.decodeIfPresent([String].self, forKey: .instructions) ?? []
        imageAsset = try container.decodeIfPresent(String.self, forKey: .imageAsset)
        isCustom = try container.decodeIfPresent(Bool.self, forKey: .isCustom) ?? false
        archived = try container.decodeIfPresent(Bool.self, forKey: .archived) ?? false
    }
}

enum WeightUnit: String, Codable, CaseIterable, Identifiable {
    case kilograms = "kg"
    case pounds = "lb"

    var id: String { rawValue }
    var multiplier: Double { self == .kilograms ? 1.0 : 2.20462 }
}

// MARK: - Workout & Set Models

struct LoggedSet: Identifiable, Codable, Hashable {
    let id: UUID
    var position: Int
    var weight: Double? // Stored in kilograms internally
    var reps: Int?
    var distance: Double?
    var duration: Int?
    var rpe: Double?
    var completed: Bool
    var isUserEdited: Bool

    init(
        id: UUID = UUID(),
        position: Int,
        kind: ExerciseKind,
        weight: Double? = nil,
        reps: Int? = nil,
        distance: Double? = nil,
        duration: Int? = nil,
        rpe: Double? = nil,
        completed: Bool = false,
        isUserEdited: Bool = false
    ) {
        self.id = id
        self.position = position
        if let weight {
            self.weight = weight
        } else {
            self.weight = (kind == .weightReps || kind == .weightDuration) ? 0.0 : nil
        }
        if let reps {
            self.reps = reps
        } else {
            self.reps = (kind == .weightReps || kind == .bodyweight || kind == .assisted) ? 0 : nil
        }
        if let distance {
            self.distance = distance
        } else {
            self.distance = kind == .distanceDuration ? 0.0 : nil
        }
        if let duration {
            self.duration = duration
        } else {
            self.duration = (kind == .duration || kind == .distanceDuration || kind == .weightDuration) ? 0 : nil
        }
        self.rpe = rpe
        self.completed = completed
        self.isUserEdited = isUserEdited
    }

    enum CodingKeys: String, CodingKey {
        case id, position, weight, reps, distance, duration, rpe, completed, isUserEdited
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        position = try container.decode(Int.self, forKey: .position)
        weight = try container.decodeIfPresent(Double.self, forKey: .weight)
        reps = try container.decodeIfPresent(Int.self, forKey: .reps)
        distance = try container.decodeIfPresent(Double.self, forKey: .distance)
        duration = try container.decodeIfPresent(Int.self, forKey: .duration)
        rpe = try container.decodeIfPresent(Double.self, forKey: .rpe)
        completed = try container.decodeIfPresent(Bool.self, forKey: .completed) ?? false
        isUserEdited = try container.decodeIfPresent(Bool.self, forKey: .isUserEdited) ?? false
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(position, forKey: .position)
        try container.encodeIfPresent(weight, forKey: .weight)
        try container.encodeIfPresent(reps, forKey: .reps)
        try container.encodeIfPresent(distance, forKey: .distance)
        try container.encodeIfPresent(duration, forKey: .duration)
        try container.encodeIfPresent(rpe, forKey: .rpe)
        try container.encode(completed, forKey: .completed)
        try container.encode(isUserEdited, forKey: .isUserEdited)
    }
}

struct WorkoutExercise: Identifiable, Codable, Hashable {
    let id: UUID
    var exerciseID: String
    var position: Int
    var orderIndex: Int
    var supersetGroupID: UUID?
    var plannedSets: Int = 3
    var sets: [LoggedSet]
    var cardUnit: WeightUnit? // nil means fallback to store default

    // Backwards-compatible alias for existing code referencing supersetGroup
    var supersetGroup: UUID? {
        get { supersetGroupID }
        set { supersetGroupID = newValue }
    }

    init(
        id: UUID = UUID(),
        exerciseID: String,
        position: Int,
        orderIndex: Int? = nil,
        supersetGroupID: UUID? = nil,
        plannedSets: Int = 3,
        sets: [LoggedSet] = [],
        cardUnit: WeightUnit? = nil
    ) {
        self.id = id
        self.exerciseID = exerciseID
        self.position = position
        self.orderIndex = orderIndex ?? position
        self.supersetGroupID = supersetGroupID
        self.plannedSets = plannedSets
        self.sets = sets
        self.cardUnit = cardUnit
    }

    // Backwards-compatible init with supersetGroup parameter
    init(
        id: UUID = UUID(),
        exerciseID: String,
        position: Int,
        orderIndex: Int? = nil,
        supersetGroup: UUID?,
        plannedSets: Int = 3,
        sets: [LoggedSet] = [],
        cardUnit: WeightUnit? = nil
    ) {
        self.init(id: id, exerciseID: exerciseID, position: position, orderIndex: orderIndex, supersetGroupID: supersetGroup, plannedSets: plannedSets, sets: sets, cardUnit: cardUnit)
    }

    // Backwards-compatible init for UUID exerciseID
    init(
        id: UUID = UUID(),
        exerciseUUID: UUID,
        position: Int,
        orderIndex: Int? = nil,
        supersetGroupID: UUID? = nil,
        plannedSets: Int = 3,
        sets: [LoggedSet] = [],
        cardUnit: WeightUnit? = nil
    ) {
        self.init(id: id, exerciseID: exerciseUUID.uuidString, position: position, orderIndex: orderIndex, supersetGroupID: supersetGroupID, plannedSets: plannedSets, sets: sets, cardUnit: cardUnit)
    }

    enum CodingKeys: String, CodingKey {
        case id, exerciseID, position, orderIndex, supersetGroupID, supersetGroup, plannedSets, sets, cardUnit
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        if let str = try? container.decode(String.self, forKey: .exerciseID) {
            exerciseID = str
        } else if let uuid = try? container.decode(UUID.self, forKey: .exerciseID) {
            exerciseID = uuid.uuidString
        } else {
            exerciseID = ""
        }
        let decodedPosition = try container.decode(Int.self, forKey: .position)
        position = decodedPosition
        orderIndex = try container.decodeIfPresent(Int.self, forKey: .orderIndex) ?? decodedPosition
        supersetGroupID = try container.decodeIfPresent(UUID.self, forKey: .supersetGroupID) ?? container.decodeIfPresent(UUID.self, forKey: .supersetGroup)
        plannedSets = try container.decodeIfPresent(Int.self, forKey: .plannedSets) ?? 3
        sets = try container.decodeIfPresent([LoggedSet].self, forKey: .sets) ?? []
        cardUnit = try container.decodeIfPresent(WeightUnit.self, forKey: .cardUnit)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(exerciseID, forKey: .exerciseID)
        try container.encode(position, forKey: .position)
        try container.encode(orderIndex, forKey: .orderIndex)
        try container.encodeIfPresent(supersetGroupID, forKey: .supersetGroupID)
        try container.encode(plannedSets, forKey: .plannedSets)
        try container.encode(sets, forKey: .sets)
        try container.encodeIfPresent(cardUnit, forKey: .cardUnit)
    }
}

// MARK: - WorkoutExercise Model-Layer Set Inheritance & Propagation

extension WorkoutExercise {
    @discardableResult
    mutating func addSet(kind: ExerciseKind = .weightReps) -> LoggedSet {
        let position = sets.count
        var newSet = LoggedSet(position: position, kind: kind)
        newSet.isUserEdited = false
        if let first = sets.first {
            newSet.weight = first.weight
            newSet.reps = first.reps
            if first.distance != nil { newSet.distance = first.distance }
            if first.duration != nil { newSet.duration = first.duration }
        }
        sets.append(newSet)
        plannedSets = max(plannedSets, sets.count)
        return newSet
    }

    mutating func updateSet(id: UUID, mutate: (inout LoggedSet) -> Void) {
        guard let index = sets.firstIndex(where: { $0.id == id }) else { return }
        updateSet(at: index, mutate: mutate)
    }

    mutating func updateSet(at index: Int, mutate: (inout LoggedSet) -> Void) {
        guard sets.indices.contains(index) else { return }
        mutate(&sets[index])
        sets[index].isUserEdited = true

        if index == 0 {
            propagateFirstSetValues()
        }
    }

    mutating func propagateFirstSetValues() {
        guard let first = sets.first else { return }
        for i in 1..<sets.count {
            guard !sets[i].isUserEdited else { continue }
            sets[i].weight = first.weight
            sets[i].reps = first.reps
            if first.distance != nil { sets[i].distance = first.distance }
            if first.duration != nil { sets[i].duration = first.duration }
        }
    }

    mutating func removeSet(id: UUID) {
        sets.removeAll { $0.id == id }
        for (idx, _) in sets.enumerated() {
            sets[idx].position = idx
        }
        plannedSets = max(1, sets.count)
    }
}

struct Workout: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var startedAt: Date
    var endedAt: Date?
    var exercises: [WorkoutExercise]

    init(
        id: UUID = UUID(),
        name: String = "",
        startedAt: Date = .now,
        endedAt: Date? = nil,
        exercises: [WorkoutExercise] = []
    ) {
        self.id = id
        self.name = name
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.exercises = exercises
    }

    var isComplete: Bool { endedAt != nil }
    var completedSets: Int { exercises.flatMap(\.sets).filter(\.completed).count }
    var totalSets: Int { exercises.flatMap(\.sets).count }

    func isExerciseConnectedToNext(exerciseID: UUID) -> Bool {
        guard let index = exercises.firstIndex(where: { $0.id == exerciseID }),
              index + 1 < exercises.count else { return false }
        let currentGroup = exercises[index].supersetGroup
        let nextGroup = exercises[index + 1].supersetGroup
        return currentGroup != nil && currentGroup == nextGroup
    }

    func isExerciseConnectedToPrev(exerciseID: UUID) -> Bool {
        guard let index = exercises.firstIndex(where: { $0.id == exerciseID }),
              index > 0 else { return false }
        let currentGroup = exercises[index].supersetGroup
        let prevGroup = exercises[index - 1].supersetGroup
        return currentGroup != nil && currentGroup == prevGroup
    }
}

struct WorkoutTemplate: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var notes: String?
    var exercises: [WorkoutExercise]
    var createdAt: Date
    var lastUsedAt: Date?

    init(
        id: UUID = UUID(),
        name: String,
        notes: String? = nil,
        exercises: [WorkoutExercise] = [],
        createdAt: Date = .now,
        lastUsedAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.notes = notes
        self.exercises = exercises
        self.createdAt = createdAt
        self.lastUsedAt = lastUsedAt
    }
}

// MARK: - UI & Mode Enums

enum AppThemeMode: String, Codable, CaseIterable, Identifiable {
    case dark = "Dark"
    case light = "Light"
    case system = "System"
    var id: String { rawValue }
}

enum ActiveWorkoutViewMode: String, Codable, CaseIterable, Identifiable {
    case deck = "Deck"
    case list = "List"
    var id: String { rawValue }
}
